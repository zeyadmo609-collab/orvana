import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:orvana/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class AuthProvider extends ChangeNotifier {
  static const String _currentUserKey = 'current_user';

  static const String adminEmail = 'admin@orvana.com';
  static const String adminPassword = 'Admin@123';

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _isGoogleInitialized = false;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _loadAuthData();
  }

  Future<void> _ensureGoogleInitialized() async {
    if (!_isGoogleInitialized) {
      await _googleSignIn.initialize();
      _isGoogleInitialized = true;
    }
  }

  Future<void> _loadAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    final currentUserJson = prefs.getString(_currentUserKey);
    if (currentUserJson != null) {
      final decoded = jsonDecode(currentUserJson);
      _currentUser = UserModel.fromJson(Map<String, dynamic>.from(decoded));
      notifyListeners();
    }
  }

  Future<void> _saveCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    if (_currentUser != null) {
      await prefs.setString(
        _currentUserKey,
        jsonEncode(_currentUser!.toJson()),
      );
    } else {
      await prefs.remove(_currentUserKey);
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
      case 'wrong-password':
        return 'كلمة المرور غير صحيحة';
      case 'email-already-in-use':
        return 'هذا البريد الإلكتروني مسجل بالفعل';
      case 'weak-password':
        return 'كلمة المرور ضعيفة، يجب أن تكون 6 أحرف على الأقل';
      case 'invalid-email':
        return 'صيغة البريد الإلكتروني غير صحيحة';
      case 'network-request-failed':
        return 'تأكد من اتصالك بالإنترنت وحاول مرة أخرى';
      case 'popup-closed-by-user':
        return 'تم إغلاق نافذة تسجيل الدخول قبل إتمام العملية';
      default:
        return e.message ?? 'حدث خطأ أثناء المصادقة، حاول مرة أخرى';
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final cleanEmail = email.trim().toLowerCase();

    // دخول الأدمن
    if (cleanEmail == adminEmail) {
      if (password == adminPassword) {
        _currentUser = const UserModel(
          id: 'admin_1',
          name: 'مدير أورفانا',
          email: adminEmail,
          phone: '01000000000',
          role: 'admin',
        );
        await _saveCurrentUser();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'كلمة مرور الأدمن غير صحيحة';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    }

    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        _currentUser = UserModel(
          id: user.uid,
          name: user.displayName ?? cleanEmail.split('@').first,
          email: user.email ?? cleanEmail,
          phone: user.phoneNumber ?? '',
          role: 'customer',
        );
        await _saveCurrentUser();
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapFirebaseError(e);
    } catch (_) {
      _errorMessage = 'حدث خطأ غير متوقع، حاول مرة أخرى';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register(
      String name,
      String email,
      String phone,
      String password,
      ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final cleanEmail = email.trim().toLowerCase();

    if (cleanEmail == adminEmail) {
      _errorMessage = 'هذا البريد الإلكتروني محجوز للإدارة';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        await user.updateDisplayName(name.trim());
        _currentUser = UserModel(
          id: user.uid,
          name: name.trim(),
          email: cleanEmail,
          phone: phone.trim(),
          role: 'customer',
        );
        await _saveCurrentUser();
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapFirebaseError(e);
    } catch (_) {
      _errorMessage = 'حدث خطأ غير متوقع، حاول مرة أخرى';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      UserCredential userCredential;

      if (kIsWeb) {
        // تسجيل الدخول عبر Google على الويب (Chrome)
        final googleProvider = GoogleAuthProvider();
        googleProvider.setCustomParameters({'prompt': 'select_account'});
        userCredential = await _firebaseAuth.signInWithPopup(googleProvider);
      } else {
        // تسجيل الدخول عبر Google على الأندرويد و iOS
        await _ensureGoogleInitialized();
        final GoogleSignInAccount googleUser =
        await _googleSignIn.authenticate();
        final GoogleSignInAuthentication googleAuth = googleUser.authentication;

        final OAuthCredential credential = GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
        );

        userCredential =
        await _firebaseAuth.signInWithCredential(credential);
      }

      final user = userCredential.user;
      if (user != null) {
        _currentUser = UserModel(
          id: user.uid,
          name: user.displayName ?? 'مستخدم أورفانا',
          email: user.email ?? '',
          phone: user.phoneNumber ?? '',
          role: 'customer',
        );
        await _saveCurrentUser();
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) {
        _errorMessage =
        'فشل تسجيل الدخول عبر Google، تأكد من إعدادات Firebase و SHA-1';
      }
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapFirebaseError(e);
    } catch (e) {
      _errorMessage = 'فشل تسجيل الدخول عبر Google: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
  }

  String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<bool> signInWithApple() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rawNonce = _generateNonce();
      final nonce = _sha256ofString(rawNonce);

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      final OAuthCredential credential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
        accessToken: appleCredential.authorizationCode,
      );

      final userCredential =
      await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user != null) {
        final fullName = [
          appleCredential.givenName ?? '',
          appleCredential.familyName ?? '',
        ].where((e) => e.isNotEmpty).join(' ');

        if (fullName.isNotEmpty &&
            (user.displayName == null || user.displayName!.isEmpty)) {
          await user.updateDisplayName(fullName);
        }

        _currentUser = UserModel(
          id: user.uid,
          name: user.displayName?.isNotEmpty == true
              ? user.displayName!
              : (fullName.isNotEmpty ? fullName : 'مستخدم أورفانا'),
          email: user.email ?? appleCredential.email ?? '',
          phone: user.phoneNumber ?? '',
          role: 'customer',
        );
        await _saveCurrentUser();
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code != AuthorizationErrorCode.canceled) {
        _errorMessage = 'فشل تسجيل الدخول عبر Apple';
      }
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapFirebaseError(e);
    } catch (_) {
      _errorMessage = 'تسجيل الدخول عبر Apple غير متاح على هذا الجهاز حالياً';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
      if (!kIsWeb && _isGoogleInitialized) {
        await _googleSignIn.signOut();
      }
    } catch (_) {}

    _currentUser = null;
    _errorMessage = null;
    await _saveCurrentUser();
    notifyListeners();
  }
}