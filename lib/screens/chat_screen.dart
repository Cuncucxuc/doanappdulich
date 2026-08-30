import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF81C784).withValues(alpha: 0.4), width: 2.5),
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.auto_awesome,
        color: Color(0xFF0F5A3C),
        size: 20,
      ),
    );
  }

  Widget _buildBotAvatar() {
    return Container(
      width: 38,
      height: 38,
      decoration: const BoxDecoration(
        color: Color(0xFF0F5A3C),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.auto_awesome,
        color: Colors.white,
        size: 18,
      ),
    );
  }

  Widget _buildSuggestionChips() {
    final suggestions = [
      {
        'text': 'Gợi ý điểm đến đẹp',
        'subtext': 'Khám phá những địa điểm nổi bật',
        'icon': Icons.location_on_rounded,
        'watermark': Icons.eco_rounded,
        'color': const Color(0xFF1E824C),
        'bg': const Color(0xFFE8F5EE),
      },
      {
        'text': 'Món ăn đặc sản',
        'subtext': 'Thưởng thức ẩm thực địa phương',
        'icon': Icons.restaurant_rounded,
        'watermark': Icons.local_dining_rounded,
        'color': const Color(0xFFEF6C00),
        'bg': const Color(0xFFFFF3E0),
      },
      {
        'text': 'Kinh nghiệm du lịch',
        'subtext': 'Mẹo hay và lưu ý khi đi du lịch',
        'icon': Icons.card_travel_rounded,
        'watermark': Icons.flight_takeoff_rounded,
        'color': const Color(0xFF1565C0),
        'bg': const Color(0xFFE3F2FD),
      },
    ];

    return SizedBox(
      height: 125,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: suggestions.length,
        itemBuilder: (context, index) {
          final chip = suggestions[index];
          final color = chip['color'] as Color;
          final bg = chip['bg'] as Color;
          final icon = chip['icon'] as IconData;
          final watermark = chip['watermark'] as IconData;

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: () => _sendMessage(chip['text'] as String),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 175,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFEEF2F6),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Watermark icon in the background
                    Positioned(
                      top: -10,
                      right: -10,
                      child: Icon(
                        watermark,
                        size: 52,
                        color: color.withValues(alpha: 0.06),
                      ),
                    ),
                    
                    // Main contents
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Circular icon on top-left
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: bg,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            icon,
                            color: color,
                            size: 16,
                          ),
                        ),
                        const Spacer(),
                        
                        // Texts at bottom description
                        Text(
                          chip['text'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF1E293B),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          chip['subtext'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                    
                    // Arrow chevron bottom-right
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Icon(
                        Icons.chevron_right_rounded,
                        color: color,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ).animate().fadeIn(delay: (index * 120).ms).slideX(begin: 0.15, end: 0, curve: Curves.easeOutQuad);
        },
      ),
    );
  }

  Widget _buildInputRow() {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 10,
        bottom: 16 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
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
            const SizedBox(width: 10),
            
            // Text Input Field in the middle
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9), // Subtle grey backdrop
                  borderRadius: BorderRadius.circular(26),
                ),
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'Hỏi về du lịch...',
                    hintStyle: TextStyle(color: Colors.black38, fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  ),
                  maxLines: 4,
                  minLines: 1,
                  style: const TextStyle(fontSize: 14.5),
                  onSubmitted: _sendMessage,
                  textInputAction: TextInputAction.send,
                ),
              ),
            ),
            const SizedBox(width: 10),
            
            // Send Button on the right
            GestureDetector(
              onTap: _isLoading ? null : () => _sendMessage(_controller.text),
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Color(0xFF0F5A3C),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<TextSpan> _parseSpans(String text, TextStyle baseStyle, Color linkColor) {
    final RegExp markdownLinkRegExp = RegExp(r'\[([^\]]+)\]\((https?://[^\s)]+)\)');
    final RegExp boldRegExp = RegExp(r'\*\*([^*]+)\*\*');
        
    final List<TextSpan> spans = [];
    int start = 0;
    
    void parseBoldText(String segmentText, TextStyle style) {
      int segmentStart = 0;
      for (final Match boldMatch in boldRegExp.allMatches(segmentText)) {
        if (boldMatch.start > segmentStart) {
          spans.add(TextSpan(
            text: segmentText.substring(segmentStart, boldMatch.start),
            style: style,
          ));
        }
        spans.add(TextSpan(
          text: boldMatch.group(1),
          style: style.copyWith(fontWeight: FontWeight.bold),
        ));
        segmentStart = boldMatch.end;
      }
      if (segmentStart < segmentText.length) {
        spans.add(TextSpan(
          text: segmentText.substring(segmentStart),
          style: style,
        ));
      }
    }

    for (final Match linkMatch in markdownLinkRegExp.allMatches(text)) {
      if (linkMatch.start > start) {
        final String beforeText = text.substring(start, linkMatch.start);
        parseBoldText(beforeText, baseStyle);
      }
      
      final String linkText = (linkMatch.group(1) ?? '').replaceAll('**', '');
      final String urlString = linkMatch.group(2) ?? '';
      
      spans.add(TextSpan(
        text: linkText,
        style: baseStyle.copyWith(
          color: linkColor,
          fontWeight: FontWeight.bold,
          decoration: TextDecoration.underline,
        ),
        recognizer: TapGestureRecognizer()
          ..onTap = () async {
            try {
              final String encodedUrl = Uri.encodeFull(urlString.trim());
              final Uri uri = Uri.parse(encodedUrl);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            } catch (e) {
              debugPrint('Error launching URL: $e');
            }
          },
      ));
      
      start = linkMatch.end;
    }
    
    if (start < text.length) {
      parseBoldText(text.substring(start), baseStyle);
    }
    
    return spans;
  }

  Widget _buildParsedMessageText(String text, TextStyle baseStyle, Color linkColor) {
    final List<TextSpan> spans = _parseSpans(text, baseStyle, linkColor);
    
    if (spans.isEmpty) {
      return Text(text, style: baseStyle);
    }
    
    return RichText(
      text: TextSpan(children: spans),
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
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E824C), Color(0xFF0F5A3C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(22),
                topRight: Radius.circular(22),
                bottomLeft: Radius.circular(22),
                bottomRight: Radius.circular(4),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F5A3C).withValues(alpha: 0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildParsedMessageText(
                  message.text,
                  const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    height: 1.4,
                  ),
                  const Color(0xFFE8F5EE),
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
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFFEEF2F6),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Sparkles indicator row
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.auto_awesome, 
                          color: Color(0xFF1E824C), 
                          size: 12,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Trợ lý AI',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1E824C),
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildParsedMessageText(
                      message.text,
                      const TextStyle(
                        color: Color(0xFF1E293B),
                        fontSize: 15,
                        height: 1.45,
                      ),
                      const Color(0xFF1E824C),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      formattedTime,
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () {
                if (isPlaying) {
                  _stopTts();
                } else {
                  _speakTts(message.text);
                }
              },
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isPlaying ? const Color(0xFFE8F5EE) : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isPlaying ? const Color(0xFF1E824C).withValues(alpha: 0.3) : const Color(0xFFE2E8F0),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  isPlaying ? Icons.volume_up_rounded : Icons.volume_mute_rounded,
                  color: isPlaying ? const Color(0xFF1E824C) : const Color(0xFF4CAF82),
                  size: 18,
                ),
              ).animate(target: isPlaying ? 1.0 : 0.0)
               .scaleXY(begin: 1.0, end: 1.15, duration: 400.ms, curve: Curves.easeInOut),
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(22),
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _dot(0),
                  const SizedBox(width: 5),
                  _dot(1),
                  const SizedBox(width: 5),
                  _dot(2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(int index) {
    return Container(
      width: 7,
      height: 7,
      decoration: const BoxDecoration(
        color: Color(0xFF1E824C),
        shape: BoxShape.circle,
      ),
    )
      .animate(onPlay: (controller) => controller.repeat(reverse: true))
      .scaleXY(
        begin: 0.5, 
        end: 1.25, 
        duration: 600.ms, 
        delay: (index * 150).ms, 
        curve: Curves.easeInOut,
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            gradient: LinearGradient(
              colors: [Color(0xFF0F5A3C), Color(0xFF1E824C)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Container(
              height: 70,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  // Back button
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Sparkles Circle logo
                  _buildAppBarAvatar(),
                  const SizedBox(width: 12),
                  
                  // Title & Status
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Trợ lý du lịch AI',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.white,
                            letterSpacing: 0.1,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF81C784),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Đang hoạt động',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.85),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  

                  GestureDetector(
                    onTap: _clearChat,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
            padding: const EdgeInsets.only(bottom: 12),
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
                    ? Colors.redAccent.withValues(alpha: 0.15) 
                    : const Color(0xFFE8F5EE),
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.isListening 
                      ? Colors.redAccent.withValues(alpha: 0.3) 
                      : const Color(0xFFC8E6C9),
                  width: 1.2,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                widget.isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                color: widget.isListening ? Colors.redAccent : const Color(0xFF0F5A3C),
                size: 20,
              ),
            ),
          );
        },
      ),
    );
  }
}
