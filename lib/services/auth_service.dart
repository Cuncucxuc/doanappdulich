import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

/// Service xử lý đăng ký, đăng nhập (lưu local)
class AuthService {
  static const _keyCurrentUser = 'current_user';
  static const _keyUsers = 'registered_users';

  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_keyCurrentUser);
    if (json == null) return null;
    try {
      return UserModel.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    return await getCurrentUser() != null;
  }

  Future<void> _saveUserData(String email, String passwordHash, String displayName, {String? phoneNumber, String? avatarUrl}) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_keyUsers) ?? '{}';
    final users = Map<String, dynamic>.from(jsonDecode(usersJson) as Map);
    users[email.toLowerCase()] = {
      'passwordHash': passwordHash,
      'displayName': displayName,
      'phoneNumber': phoneNumber,
      'avatarUrl': avatarUrl,
    };
    await prefs.setString(_keyUsers, jsonEncode(users));
  }

  Future<Map<String, dynamic>?> _getUserData(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_keyUsers) ?? '{}';
    final users = Map<String, dynamic>.from(jsonDecode(usersJson) as Map);
    final data = users[email.toLowerCase()];
    
    if (data != null) {
      return Map<String, dynamic>.from(data as Map);
    }

    // Nếu không có ở local, thử lấy từ Firebase
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(email.toLowerCase()).get();
      if (doc.exists && doc.data() != null) {
        final firebaseData = doc.data()!;
        // Lưu lại local để lần sau đăng nhập nhanh hơn
        await _saveUserData(
          email.toLowerCase(), 
          firebaseData['passwordHash'] as String, 
          firebaseData['displayName'] as String,
          phoneNumber: firebaseData['phoneNumber'] as String?,
          avatarUrl: firebaseData['avatarUrl'] as String?,
        );
        return firebaseData;
      }
    } catch (e) {
      print('Lỗi khi lấy user từ Firebase: $e');
    }

    return null;
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Đăng ký tài khoản mới
  Future<String?> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final emailLower = email.trim().toLowerCase();
    if (emailLower.isEmpty || password.isEmpty || displayName.trim().isEmpty) {
      return 'Vui lòng điền đầy đủ thông tin';
    }
    if (password.length < 6) {
      return 'Mật khẩu phải có ít nhất 6 ký tự';
    }
    if (!_isValidEmail(emailLower)) {
      return 'Email không hợp lệ';
    }

    final existing = await _getUserData(emailLower);
    if (existing != null) {
      return 'Email đã được đăng ký';
    }

    final passwordHash = _hashPassword(password);

    // 1. Lưu vào local trước (để có thể đăng nhập ngay cả khi offline)
    await _saveUserData(emailLower, passwordHash, displayName.trim());

    // 2. Thử lưu lên Firebase Firestore (không bắt buộc)
    try {
      await FirebaseFirestore.instance.collection('users').doc(emailLower).set({
        'email': emailLower,
        'displayName': displayName.trim(),
        'passwordHash': passwordHash,
        'createdAt': FieldValue.serverTimestamp(),
      }).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print('⚠️ Timeout khi lưu user lên Firebase (nhưng vẫn đăng ký thành công local)');
        },
      );
      print('✅ Đã lưu user lên Firebase');
    } catch (e) {
      // Nếu không lưu được lên Firebase (do mất mạng, lỗi rules...) 
      // vẫn cho phép đăng ký (vì đã lưu local)
      print('⚠️ Không thể lưu user lên Firebase: $e');
      print('✅ Nhưng đã lưu local, vẫn có thể đăng nhập');
    }

    // 3. Lưu current user để tự động đăng nhập
    final user = UserModel(
      email: emailLower, 
      displayName: displayName.trim(),
    );
    await _saveCurrentUser(user);
    
    return null; // Đăng ký thành công
  }

  /// Đăng nhập
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final emailLower = email.trim().toLowerCase();
    if (emailLower.isEmpty || password.isEmpty) {
      return 'Vui lòng nhập email và mật khẩu';
    }

    print('🔍 Đang tìm user: $emailLower');
    
    final userData = await _getUserData(emailLower);
    if (userData == null) {
      print('❌ Không tìm thấy user: $emailLower');
      return 'Email chưa được đăng ký. Vui lòng đăng ký trước.';
    }

    print('✅ Tìm thấy user: $emailLower');
    
    final storedHash = userData['passwordHash'] as String?;
    final inputHash = _hashPassword(password);
    
    print('🔐 Stored hash: ${storedHash?.substring(0, 10)}...');
    print('🔐 Input hash: ${inputHash.substring(0, 10)}...');
    
    if (storedHash != inputHash) {
      print('❌ Mật khẩu không khớp');
      return 'Mật khẩu không đúng';
    }

    print('✅ Đăng nhập thành công');
    
    final user = UserModel(
      email: emailLower,
      displayName: userData['displayName'] as String,
      phoneNumber: userData['phoneNumber'] as String?,
      avatarUrl: userData['avatarUrl'] as String?,
      address: userData['address'] as String?,
    );
    await _saveCurrentUser(user);
    return null;
  }

  Future<void> _saveCurrentUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCurrentUser, jsonEncode(user.toJson()));
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCurrentUser);
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  /// Debug: Xem danh sách users đã đăng ký
  Future<List<String>> getRegisteredEmails() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_keyUsers) ?? '{}';
    final users = Map<String, dynamic>.from(jsonDecode(usersJson) as Map);
    return users.keys.toList();
  }

  /// Debug: Xóa tất cả users (chỉ dùng để test)
  Future<void> clearAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUsers);
    await prefs.remove(_keyCurrentUser);
  }

  /// Cập nhật ảnh đại diện
  Future<String?> updateAvatarUrl(String email, String avatarUrl) async {
    final emailLower = email.toLowerCase();
    try {
      // 1. Cập nhật local
      final prefs = await SharedPreferences.getInstance();
      final jsonUser = prefs.getString(_keyCurrentUser);
      if (jsonUser != null) {
        final userData = Map<String, dynamic>.from(jsonDecode(jsonUser) as Map);
        userData['avatarUrl'] = avatarUrl;
        await prefs.setString(_keyCurrentUser, jsonEncode(userData));
      }

      final usersJson = prefs.getString(_keyUsers) ?? '{}';
      final users = Map<String, dynamic>.from(jsonDecode(usersJson) as Map);
      if (users.containsKey(emailLower)) {
        final data = Map<String, dynamic>.from(users[emailLower] as Map);
        data['avatarUrl'] = avatarUrl;
        users[emailLower] = data;
        await prefs.setString(_keyUsers, jsonEncode(users));
      }

      // 2. Cập nhật Firebase
      await FirebaseFirestore.instance.collection('users').doc(emailLower).update({
        'avatarUrl': avatarUrl,
      });
      
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  /// Cập nhật thông tin cá nhân
  Future<String?> updateProfile({
    required String email,
    required String displayName,
    String? phoneNumber,
    String? address,
  }) async {
    final emailLower = email.toLowerCase();
    try {
      final prefs = await SharedPreferences.getInstance();

      // 1. Cập nhật current user
      final jsonUser = prefs.getString(_keyCurrentUser);
      if (jsonUser != null) {
        final userData = Map<String, dynamic>.from(jsonDecode(jsonUser) as Map);
        userData['displayName'] = displayName;
        userData['phoneNumber'] = phoneNumber;
        userData['address'] = address;
        await prefs.setString(_keyCurrentUser, jsonEncode(userData));
      }

      // 2. Cập nhật registered users
      final usersJson = prefs.getString(_keyUsers) ?? '{}';
      final users = Map<String, dynamic>.from(jsonDecode(usersJson) as Map);
      if (users.containsKey(emailLower)) {
        final data = Map<String, dynamic>.from(users[emailLower] as Map);
        data['displayName'] = displayName;
        data['phoneNumber'] = phoneNumber;
        data['address'] = address;
        users[emailLower] = data;
        await prefs.setString(_keyUsers, jsonEncode(users));
      }

      // 3. Cập nhật Firebase
      await FirebaseFirestore.instance.collection('users').doc(emailLower).update({
        'displayName': displayName,
        'phoneNumber': phoneNumber,
        'address': address,
      }).timeout(const Duration(seconds: 10));

      return null;
    } catch (e) {
      print('Lỗi cập nhật profile: $e');
      return null; // Vẫn thành công local
    }
  }

  /// Kiểm tra email đã tồn tại hay chưa
  Future<bool> checkEmailExists(String email) async {
    final data = await _getUserData(email);
    return data != null;
  }

  /// Đặt lại mật khẩu
  Future<String?> resetPassword(String email, String newPassword) async {
    final emailLower = email.trim().toLowerCase();
    final passwordHash = _hashPassword(newPassword);
    
    try {
      // 1. Cập nhật local
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_keyUsers) ?? '{}';
      final users = Map<String, dynamic>.from(jsonDecode(usersJson) as Map);
      
      if (users.containsKey(emailLower)) {
        final data = Map<String, dynamic>.from(users[emailLower] as Map);
        data['passwordHash'] = passwordHash;
        users[emailLower] = data;
        await prefs.setString(_keyUsers, jsonEncode(users));
      }

      // 2. Cập nhật Firebase
      await FirebaseFirestore.instance.collection('users').doc(emailLower).update({
        'passwordHash': passwordHash,
      });
      
      return null;
    } catch (e) {
      return 'Lỗi khi đặt lại mật khẩu: $e';
    }
  }
}
