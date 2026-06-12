import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;
import 'package:firebase_core/firebase_core.dart';
import 'package:cloudinary_public/cloudinary_public.dart';

/// Service để upload ảnh lên Firebase Storage
class ImageUploadService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Cấu hình Cloudinary
  // Lấy từ hình ảnh bạn cung cấp: djde6itca
  final String _cloudName = 'djde6itca';
  // Bạn cần tạo Upload Preset (chế độ Unsigned) trong Cloudinary Settings
  final String _uploadPreset = 'ml_default'; 

  /// Upload ảnh lên Cloudinary
  /// Trả về URL của ảnh đã upload
  Future<String> uploadToCloudinary(File imageFile, {String? folder}) async {
    try {
      final cloudinary = CloudinaryPublic(_cloudName, _uploadPreset, cache: false);
      
      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: folder,
          resourceType: CloudinaryResourceType.Image,
        ),
      );

      return response.secureUrl;
    } catch (e) {
      print('⚠️ Lỗi upload lên Cloudinary: $e');
      // Nếu lỗi thì thử dùng Firebase Storage như phương án dự phòng
      return await uploadImage(imageFile, folder ?? 'uploads');
    }
  }

  /// Upload ảnh lên Firebase Storage
  /// Trả về URL của ảnh đã upload
  Future<String> uploadImage(File imageFile, String folder) async {
    try {
      // Kiểm tra file tồn tại
      if (!await imageFile.exists()) {
        throw Exception('File không tồn tại');
      }

      // Kiểm tra kích thước file
      final fileSize = await imageFile.length();
      if (fileSize > 5 * 1024 * 1024) {
        throw Exception('File quá lớn (tối đa 5MB)');
      }

      // Tạo tên file unique với timestamp
      final String fileName = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(imageFile.path)}';
      
      // Tạo reference đến vị trí lưu trữ
      final Reference storageRef = _storage.ref().child('$folder/$fileName');
      
      // Metadata cho file
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {
          'uploadedBy': 'mobile_app',
          'uploadedAt': DateTime.now().toIso8601String(),
        },
      );
      
      // Upload file với metadata
      final UploadTask uploadTask = storageRef.putFile(imageFile, metadata);
      
      // Lắng nghe progress (có thể dùng để hiển thị progress bar)
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
        // ignore: avoid_print
        print('Upload progress: ${progress.toStringAsFixed(2)}%');
      });
      
      // Đợi upload hoàn thành
      final TaskSnapshot snapshot = await uploadTask;
      
      // Lấy download URL
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      // Thay vì quăng lỗi làm app dừng lại, chúng ta trả về một ảnh mặc định
      print('⚠️ Lỗi upload ảnh: $e. Sử dụng ảnh mặc định.');
      return 'assets/images/apk_dinhhoa.jpg'; 
    }
  }

  /// Upload ảnh cho destination
  Future<String> uploadDestinationImage(File imageFile) async {
    return await uploadImage(imageFile, 'destinations');
  }

  /// Xóa ảnh từ Firebase Storage
  Future<void> deleteImage(String imageUrl) async {
    try {
      // Lấy reference từ URL
      final Reference ref = _storage.refFromURL(imageUrl);
      
      // Xóa file
      await ref.delete();
    } catch (e) {
      throw Exception('Lỗi khi xóa ảnh: $e');
    }
  }

  /// Compress và resize ảnh trước khi upload (optional)
  /// Có thể dùng package image để compress
  Future<File> compressImage(File imageFile) async {
    // TODO: Implement image compression nếu cần
    // Có thể dùng package flutter_image_compress
    return imageFile;
  }
}
