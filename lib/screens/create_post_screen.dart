import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/travel_post.dart';
import '../providers/auth_provider.dart';
import '../providers/travel_post_provider.dart';
import '../services/image_upload_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CreatePostScreen extends StatefulWidget {
  final TravelPost? post;
  const CreatePostScreen({super.key, this.post});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _contentController = TextEditingController();
  final _highlightController = TextEditingController();
  final List<String> _highlights = [];
  String _selectedCategory = 'Phổ biến';
  double _rating = 4.5;
  final List<File> _selectedImages = [];
  final ImagePicker _picker = ImagePicker();
  final ImageUploadService _uploadService = ImageUploadService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.post != null) {
      _titleController.text = widget.post!.title;
      _locationController.text = widget.post!.location ?? '';
      _contentController.text = widget.post!.content;
      _highlights.addAll(widget.post!.highlights);
      _selectedCategory = widget.post!.category;
      _rating = widget.post!.rating;
    }
  }

  final List<String> _categories = [
    'Phổ biến',
    'Lịch sử',
    'Danh thắng',
    'Văn hóa',
    'Bảo tàng',
    'Tâm linh',
    'Khảo cổ',
    'Thiên nhiên',
  ];

  Future<void> _pickImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images.map((x) => File(x.path)));
      });
    }
  }

  void _addHighlight() {
    if (_highlightController.text.trim().isNotEmpty) {
      setState(() {
        _highlights.add(_highlightController.text.trim());
        _highlightController.clear();
      });
    }
  }

  void _removeHighlight(int index) {
    setState(() {
      _highlights.removeAt(index);
    });
  }

  Future<void> _submitPost() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng thêm ít nhất một ảnh')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.user;

      if (user == null) {
        throw Exception('Bạn cần đăng nhập để đăng bài');
      }

      List<String> imageUrls = widget.post?.imageUrls ?? [];
      
      // Chỉ upload ảnh mới nếu có
      if (_selectedImages.isNotEmpty) {
        List<String> newImageUrls = [];
        for (var image in _selectedImages) {
          final url = await _uploadService.uploadToCloudinary(image, folder: 'posts');
          newImageUrls.add(url);
        }
        imageUrls = newImageUrls;
      }

      final postProvider = Provider.of<TravelPostProvider>(context, listen: false);

      if (widget.post != null) {
        // CẬP NHẬT
        final updateData = {
          'title': _titleController.text.trim(),
          'content': _contentController.text.trim(),
          'location': _locationController.text.trim(),
          'rating': _rating,
          'highlights': _highlights,
          'category': _selectedCategory,
          'imageUrls': imageUrls,
          'updatedAt': FieldValue.serverTimestamp(),
        };
        
        final postSuccess = await postProvider.updatePost(widget.post!.id, updateData);
        
        if (postSuccess && mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cập nhật bài viết thành công!'), backgroundColor: Colors.green),
          );
        }
      } else {
        // THÊM MỚI
        if (imageUrls.isEmpty) {
           imageUrls.add('assets/images/apk_dinhhoa.jpg'); 
        }

        final post = TravelPost(
          id: '',
          userEmail: user.email,
          userName: user.displayName,
          userAvatarUrl: user.avatarUrl,
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          imageUrls: imageUrls,
          location: _locationController.text.trim(),
          rating: _rating,
          highlights: _highlights,
          category: _selectedCategory,
          createdAt: DateTime.now(),
        );

        final postSuccess = await postProvider.addPost(post);

        if (postSuccess && mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đăng bài check-in thành công!'), backgroundColor: Colors.green),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.post != null ? 'Sửa Bài Viết' : 'Đăng Bài Check-in'),
        backgroundColor: const Color(0xFF388E5E),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF388E5E)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'Tên địa điểm *',
                        prefixIcon: const Icon(Icons.place, color: Colors.grey),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      validator: (v) => v?.isEmpty ?? true ? 'Vui lòng nhập tên địa điểm' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _locationController,
                      decoration: InputDecoration(
                        labelText: 'Vị trí *',
                        prefixIcon: const Icon(Icons.location_on, color: Colors.grey),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      validator: (v) => v?.isEmpty ?? true ? 'Vui lòng nhập vị trí' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _contentController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        labelText: 'Mô tả *',
                        prefixIcon: const Icon(Icons.description, color: Colors.grey),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => v?.isEmpty ?? true ? 'Vui lòng nhập mô tả' : null,
                    ),
                    const SizedBox(height: 16),
                    const Text('Hình ảnh *', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _pickImages,
                      child: Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: _selectedImages.isEmpty
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate, size: 64, color: Colors.grey[400]),
                                  const SizedBox(height: 8),
                                  const Text('Nhấn để chọn ảnh', style: TextStyle(fontSize: 16, color: Colors.grey)),
                                  const Text('Từ thư viện hoặc chụp ảnh mới', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                ],
                              )
                            : ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: _selectedImages.length,
                                itemBuilder: (context, index) {
                                  return Stack(
                                    children: [
                                      Container(
                                        margin: const EdgeInsets.all(4),
                                        width: 150,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(8),
                                          image: DecorationImage(image: FileImage(_selectedImages[index]), fit: BoxFit.cover),
                                        ),
                                      ),
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: GestureDetector(
                                          onTap: () => setState(() => _selectedImages.removeAt(index)),
                                          child: Container(
                                            decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                                            child: const Icon(Icons.close, color: Colors.white, size: 20),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Danh mục',
                        prefixIcon: const Icon(Icons.category, color: Colors.grey),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) => setState(() => _selectedCategory = v!),
                    ),
                    const SizedBox(height: 16),
                    Text('Đánh giá: ${_rating.toStringAsFixed(1)} ⭐', style: const TextStyle(fontSize: 16)),
                    Slider(
                      value: _rating,
                      min: 1,
                      max: 5,
                      divisions: 40,
                      activeColor: const Color(0xFF388E5E),
                      onChanged: (v) => setState(() => _rating = v),
                    ),
                    const SizedBox(height: 8),
                    const Text('Điểm nổi bật *', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _highlightController,
                            decoration: InputDecoration(
                              hintText: 'Thêm điểm nổi bật',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onFieldSubmitted: (_) => _addHighlight(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: _addHighlight,
                          icon: const Icon(Icons.add_circle, color: Color(0xFF388E5E), size: 40),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _highlights.asMap().entries.map((e) => Chip(
                        label: Text(e.value),
                        onDeleted: () => _removeHighlight(e.key),
                        backgroundColor: const Color(0xFF388E5E).withValues(alpha: 0.1),
                      )).toList(),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _submitPost,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF388E5E),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(widget.post != null ? 'Cập Nhật' : 'Đăng Bài Viết', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
