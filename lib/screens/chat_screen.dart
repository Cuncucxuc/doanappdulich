import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../services/ai_service.dart';
import '../services/chat_history_service.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../services/tts_service.dart';

class ChatScreen extends StatefulWidget {
  final String? initialQuestion;

  const ChatScreen({super.key, this.initialQuestion});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final AIService _aiService = AIService();
  final ChatHistoryService _historyService = ChatHistoryService();
  final List<ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  // Voice features state
  final SpeechToText _speechToText = SpeechToText();
  final TtsService _ttsService = TtsService();
  bool _speechEnabled = false;
  bool _isListening = false;
  String _currentlyPlayingText = '';

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _initTts();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final history = await _historyService.loadMessages();
    if (history.isNotEmpty) {
      setState(() {
        _messages.addAll(history);
      });
      _scrollToBottom();
    } else {
      // Chỉ thêm tin nhắn chào khi chưa có lịch sử
      setState(() {
        _messages.add(
          ChatMessage(
            text: 'Xin chào! 👋\nTôi là trợ lý du lịch AI. Bạn muốn biết gì về du lịch Thái Nguyên?\nTôi có thể gợi ý điểm đến, mẹo du lịch, ẩm thực và văn hóa.',
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
      });
    }

    if (widget.initialQuestion != null && widget.initialQuestion!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sendMessage(widget.initialQuestion!);
      });
    }
  }

  void _saveHistory() {
    _historyService.saveMessages(_messages);
  }

  void _clearChat() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Xóa lịch sử chat'),
        content: const Text('Bạn có chắc muốn xóa toàn bộ lịch sử trò chuyện?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _historyService.clearHistory();
      setState(() {
        _messages.clear();
        _messages.add(
          ChatMessage(
            text: 'Xin chào! 👋\nTôi là trợ lý du lịch AI. Bạn muốn biết gì về du lịch Thái Nguyên?',
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
      });
    }
  }

  void _initSpeech() async {
    try {
      final enabled = await _speechToText.initialize(
        onError: (val) => debugPrint('Speech Error: $val'),
        onStatus: (val) {
          debugPrint('Speech Status: $val');
          if (val == 'done' || val == 'notListening') {
            setState(() {
              _isListening = false;
            });
          }
        },
      );
      setState(() {
        _speechEnabled = enabled;
      });
    } catch (e) {
      debugPrint('Speech init error: $e');
    }
  }

  void _initTts() async {
    await _ttsService.init();

    _ttsService.flutterTts.setCompletionHandler(() {
      if (mounted) {
        setState(() {
          _currentlyPlayingText = '';
        });
      }
    });

    _ttsService.flutterTts.setCancelHandler(() {
      if (mounted) {
        setState(() {
          _currentlyPlayingText = '';
        });
      }
    });

    _ttsService.flutterTts.setErrorHandler((message) {
      if (mounted) {
        setState(() {
          _currentlyPlayingText = '';
        });
      }
    });
  }

  void _startListening() async {
    if (!_speechEnabled) {
      _initSpeech();
      return;
    }
    
    await _speechToText.listen(
      onResult: _onSpeechResult,
      localeId: "vi_VN",
    );
    setState(() {
      _isListening = true;
    });
  }

  void _stopListening() async {
    await _speechToText.stop();
    setState(() {
      _isListening = false;
    });
  }

  void _onSpeechResult(dynamic result) {
    setState(() {
      _controller.text = result.recognizedWords;
    });
  }

  Future<void> _speakTts(String text) async {
    if (text.isEmpty) return;
    await _ttsService.stop();
    if (mounted) {
      setState(() {
        _currentlyPlayingText = text;
      });
    }
    await _ttsService.speak(text);
  }

  Future<void> _stopTts() async {
    await _ttsService.stop();
    if (mounted) {
      setState(() {
        _currentlyPlayingText = '';
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _speechToText.stop();
    _ttsService.stop();
    super.dispose();
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty || _isLoading) return;

    setState(() {
      _messages.add(ChatMessage(text: text.trim(), isUser: true, timestamp: DateTime.now()));
      _isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    final response = await _aiService.sendMessage(text.trim());

    if (mounted) {
      setState(() {
        _messages.add(ChatMessage(text: response, isUser: false, timestamp: DateTime.now()));
        _isLoading = false;
      });
      _scrollToBottom();
      _saveHistory(); // Lưu lịch sử sau mỗi tin nhắn
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _buildAppBarAvatar() {
    return Container(
      width: 42,
      height: 42,
      decoration: const BoxDecoration(
        color: Colors.white24,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Container(
        width: 34,
        height: 34,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.smart_toy_rounded,
          color: Color(0xFF4CAF82),
          size: 20,
        ),
      ),
    );
  }

  Widget _buildBotAvatar() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Icon(
        Icons.smart_toy_rounded,
        color: Color(0xFF4CAF82),
        size: 18,
      ),
    );
  }

  Widget _buildSuggestionChips() {
    final suggestions = [
      {
        'text': 'Gợi ý điểm đến đẹp',
        'icon': Icons.location_on,
        'color': const Color(0xFF2E7D32),
      },
      {
        'text': 'Món ăn đặc sản',
        'icon': Icons.restaurant,
        'color': const Color(0xFFEF6C00),
      },
      {
        'text': 'Kinh nghiệm du lịch',
        'icon': Icons.menu_book,
        'color': const Color(0xFF1565C0),
      },
    ];

    return SizedBox(
      height: 42,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: suggestions.length,
        itemBuilder: (context, index) {
          final chip = suggestions[index];
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: InkWell(
              onTap: () {
                _sendMessage(chip['text'] as String);
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      chip['icon'] as IconData,
                      color: chip['color'] as Color,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      chip['text'] as String,
                      style: const TextStyle(
                        color: Color(0xFF1E293B),
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputRow() {
    return Container(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 8,
        bottom: 12 + MediaQuery.of(context).padding.bottom,
      ),
      color: Colors.transparent,
      child: SafeArea(
        child: Row(
          children: [
            // Microphone Button on the left
            _MicPulseButton(
              isListening: _isListening,
              onTap: () {
                if (_isListening) {
                  _stopListening();
                } else {
                  _startListening();
                }
              },
            ),
            const SizedBox(width: 8),
            
            // Text Input Field in the middle
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'Hỏi về du lịch...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  maxLines: 4,
                  minLines: 1,
                  onSubmitted: _sendMessage,
                  textInputAction: TextInputAction.send,
                ),
              ),
            ),
            const SizedBox(width: 8),
            
            // Send Button on the right
            GestureDetector(
              onTap: _isLoading ? null : () => _sendMessage(_controller.text),
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Color(0xFF4CAF82),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final bool isUser = message.isUser;
    final String formattedTime = TimeOfDay.fromDateTime(message.timestamp).format(context);

    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.72,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF4CAF82),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(4),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formattedTime,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      final bool isPlaying = _currentlyPlayingText == message.text;
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBotAvatar(),
            const SizedBox(width: 8),
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message.text,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 14.5,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formattedTime,
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                if (isPlaying) {
                  _stopTts();
                } else {
                  _speakTts(message.text);
                }
              },
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  isPlaying ? Icons.volume_up_rounded : Icons.volume_mute_rounded,
                  color: isPlaying ? const Color(0xFF4CAF82) : Colors.grey[600],
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBotAvatar(),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _dot(),
                  const SizedBox(width: 6),
                  _dot(),
                  const SizedBox(width: 6),
                  _dot(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot() {
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: Color(0xFF4CAF82),
        shape: BoxShape.circle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F6),
      appBar: AppBar(
        title: Row(
          children: [
            _buildAppBarAvatar(),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Trợ lý du lịch AI',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Hỏi đáp, gợi ý điểm đến',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<bool>(
            icon: Icon(
              _ttsService.isFemale ? Icons.face_3 : Icons.face,
              color: Colors.white,
            ),
            tooltip: 'Chọn giọng nói',
            onSelected: (bool isFemale) async {
              await _ttsService.setGender(isFemale);
              setState(() {});
              if (_currentlyPlayingText.isNotEmpty) {
                _speakTts(_currentlyPlayingText);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: true,
                child: Row(
                  children: [
                    Icon(Icons.face_3, color: Color(0xFF4CAF82)),
                    SizedBox(width: 8),
                    Text('Giọng Nữ (Mặc định)'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: false,
                child: Row(
                  children: [
                    Icon(Icons.face, color: Color(0xFF4CAF82)),
                    SizedBox(width: 8),
                    Text('Giọng Nam'),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
            tooltip: 'Xóa lịch sử chat',
            onPressed: _clearChat,
          ),
          const SizedBox(width: 8),
        ],
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            gradient: LinearGradient(
              colors: [Color(0xFF4CAF82), Color(0xFF388E5E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  return _buildTypingIndicator();
                }
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildSuggestionChips(),
          ),
          _buildInputRow(),
        ],
      ),
    );
  }
}

class _MicPulseButton extends StatefulWidget {
  final bool isListening;
  final VoidCallback onTap;

  const _MicPulseButton({required this.isListening, required this.onTap});

  @override
  State<_MicPulseButton> createState() => _MicPulseButtonState();
}

class _MicPulseButtonState extends State<_MicPulseButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.isListening) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _MicPulseButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isListening && !oldWidget.isListening) {
      _controller.repeat(reverse: true);
    } else if (!widget.isListening && oldWidget.isListening) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: widget.isListening ? _scaleAnimation.value : 1.0,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: widget.isListening 
                    ? Colors.red.withValues(alpha: 0.15) 
                    : const Color(0xFFE0F2F1),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                widget.isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                color: widget.isListening ? Colors.red : const Color(0xFF4CAF82),
                size: 22,
              ),
            ),
          );
        },
      ),
    );
  }
}
