import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  bool _isLoading = true;
  bool _isAuthChecked = false;

  UserModel? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  bool get isAuthChecked => _isAuthChecked;

  AuthProvider() {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    _isLoading = true;
    notifyListeners();
    _user = await _authService.getCurrentUser();
    _isLoading = false;
    _isAuthChecked = true;
    notifyListeners();
  }

  Future<String?> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final error = await _authService.register(
      email: email,
      password: password,
      displayName: displayName,
    );
    if (error == null) {
      _user = await _authService.getCurrentUser();
      notifyListeners();
    }
    return error;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final error = await _authService.login(
      email: email,
      password: password,
    );
    if (error == null) {
      _user = await _authService.getCurrentUser();
      notifyListeners();
    }
    return error;
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  Future<String?> updateAvatar(String avatarUrl) async {
    if (_user == null) return 'Chưa đăng nhập';
    final error = await _authService.updateAvatarUrl(_user!.email, avatarUrl);
    if (error == null) {
      _user = await _authService.getCurrentUser();
      notifyListeners();
    }
    return error;
  }

  Future<String?> updateProfile({
    required String displayName,
    String? phoneNumber,
    String? address,
  }) async {
    if (_user == null) return 'Chưa đăng nhập';
    final error = await _authService.updateProfile(
      email: _user!.email,
      displayName: displayName,
      phoneNumber: phoneNumber,
      address: address,
    );
    _user = await _authService.getCurrentUser();
    notifyListeners();
    return error;
  }

  Future<bool> checkEmailExists(String email) async {
    return await _authService.checkEmailExists(email);
  }

  Future<String?> resetPassword(String email, String newPassword) async {
    return await _authService.resetPassword(email, newPassword);
  }
}
