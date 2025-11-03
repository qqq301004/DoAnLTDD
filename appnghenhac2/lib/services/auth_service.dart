import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Service quản lý xác thực người dùng với Firebase Authentication.
/// Có hỗ trợ tính năng "ghi nhớ đăng nhập" bằng SharedPreferences.
/// ⚠️ Lưu mật khẩu cục bộ chỉ dùng cho mục đích học tập/demo.
class AuthService extends ChangeNotifier {
  static const _kSavedEmailKey = 'auth_saved_email';
  static const _kSavedPasswordKey = 'auth_saved_password';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;
  String? lastErrorMessage;

  /// Constructor: khởi tạo và lắng nghe thay đổi trạng thái người dùng.
  AuthService() {
    _user = _auth.currentUser;
    _auth.authStateChanges().listen((u) {
      _user = u;
      notifyListeners();
    });
  }

  /// Lấy thông tin người dùng hiện tại.
  User? get currentUser => _auth.currentUser;
  bool get isAuthenticated => _user != null;

  /// Các thông tin cơ bản của người dùng.
  String? get currentUserEmail => _user?.email;
  String? get currentUserDisplayName => _user?.displayName;
  String? get currentUserPhotoUrl => _user?.photoURL;

  /// Lưu thông tin đăng nhập (Remember me).
  Future<void> saveCredentials(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSavedEmailKey, email);
    await prefs.setString(_kSavedPasswordKey, password);
  }

  /// Tải lại thông tin đăng nhập đã lưu.
  Future<Map<String, String>?> loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_kSavedEmailKey);
    final password = prefs.getString(_kSavedPasswordKey);
    if (email == null || password == null) return null;
    return {'email': email, 'password': password};
  }

  /// Xóa thông tin đăng nhập đã lưu.
  Future<void> clearSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSavedEmailKey);
    await prefs.remove(_kSavedPasswordKey);
  }

  /// Đăng ký tài khoản mới với Firebase Auth.
  Future<bool> register(String email, String password, String displayName) async {
    try {
      lastErrorMessage = null;
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(displayName);
      await cred.user?.reload();
      _user = _auth.currentUser;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      lastErrorMessage = e.message ?? 'Đăng ký thất bại';
      if (kDebugMode) print('Register error: ${e.code} ${e.message}');
      return false;
    } catch (e) {
      lastErrorMessage = e.toString();
      if (kDebugMode) print('Register error: $e');
      return false;
    }
  }

  /// Đăng nhập bằng email/password.
  Future<bool> login(String email, String password) async {
    try {
      lastErrorMessage = null;
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      _user = _auth.currentUser;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      lastErrorMessage = e.message ?? 'Đăng nhập thất bại';
      if (kDebugMode) print('Login error: ${e.code} ${e.message}');
      return false;
    } catch (e) {
      lastErrorMessage = e.toString();
      if (kDebugMode) print('Login error: $e');
      return false;
    }
  }

  /// Đăng xuất.
  Future<void> logout() async {
    await _auth.signOut();
    _user = null;
    notifyListeners();
  }

  /// Cập nhật tên hiển thị người dùng.
  Future<bool> updateDisplayName(String name) async {
    try {
      await _user?.updateDisplayName(name);
      await _user?.reload();
      _user = _auth.currentUser;
      notifyListeners();
      return true;
    } catch (e) {
      lastErrorMessage = e.toString();
      return false;
    }
  }

  /// Cập nhật ảnh đại diện người dùng (photoURL).
  Future<bool> updateProfilePhoto(String imageUrl) async {
    try {
      await _user?.updatePhotoURL(imageUrl);
      await _user?.reload();
      _user = _auth.currentUser;
      notifyListeners();
      return true;
    } catch (e) {
      lastErrorMessage = e.toString();
      return false;
    }
  }

  /// Upload ảnh từ thư viện lên Firebase Storage và cập nhật ảnh đại diện.
  Future<bool> uploadProfilePhotoFile(File file) async {
    try {
      if (_user == null) {
        lastErrorMessage = "Chưa đăng nhập";
        return false;
      }

      final uid = _user!.uid;
      final storage = FirebaseStorage.instance;
      final ref = storage.ref().child('profile_photos').child('$uid.jpg');

      // Upload file lên Firebase Storage
      await ref.putFile(file);

      // Lấy URL tải về
      final photoUrl = await ref.getDownloadURL();

      // Cập nhật ảnh đại diện trên Firebase Authentication
      await _user!.updatePhotoURL(photoUrl);
      await _user!.reload();
      _user = _auth.currentUser;

      notifyListeners();
      return true;
    } catch (e) {
      lastErrorMessage = e.toString();
      if (kDebugMode) print("Upload photo error: $e");
      return false;
    }
  }

  /// Đặt lại mật khẩu qua email.
  Future<bool> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return true;
    } on FirebaseAuthException catch (e) {
      lastErrorMessage = e.message ?? 'Không thể gửi email đặt lại mật khẩu';
      return false;
    } catch (e) {
      lastErrorMessage = e.toString();
      return false;
    }
  }
}
