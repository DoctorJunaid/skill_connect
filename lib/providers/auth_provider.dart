import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService.instance;
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isEmailVerified = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  bool get isEmailVerified => _isEmailVerified;

  AuthProvider() {
    _initializeAuth();
    _listenToAuthChanges();
  }

  void _initializeAuth() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final user = _supabaseService.currentUser;
      if (user != null) {
        await _loadUserProfile();
        _checkEmailVerified();
      }
    } catch (e) {
      debugPrint('Error initializing auth: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _listenToAuthChanges() {
    Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
      final event = data.event;
      final session = data.session;
      
      try {
        if (event == AuthChangeEvent.signedIn || event == AuthChangeEvent.tokenRefreshed) {
          if (session?.user != null) {
            await _loadUserProfile();
            _checkEmailVerified();
          }
        } else if (event == AuthChangeEvent.signedOut) {
          _currentUser = null;
          _isEmailVerified = false;
          notifyListeners();
        }
      } catch (e) {
        debugPrint('Error handling auth state change: $e');
        _errorMessage = 'Authentication error occurred';
        notifyListeners();
      }
    });
  }

  Future<void> _checkEmailVerified() async {
    final user = _supabaseService.currentUser;
    if (user != null) {
      _isEmailVerified = user.emailConfirmedAt != null;
      notifyListeners();
    }
  }

  Future<void> reloadUser() async {
    await _loadUserProfile();
    _checkEmailVerified();
  }

  Future<void> sendEmailVerification() async {
      _isLoading = true;
      notifyListeners();
    try {
      await Supabase.instance.client.auth.resend(
        type: OtpType.signup,
        email: _supabaseService.currentUser?.email ?? '',
      );
    } catch (error) {
      _errorMessage = "Failed to resend verification email. Please try again.";
      debugPrint('Error resending verification email: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(email);
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error during resetPassword: $e'); // Add this line
    } finally {
      _isLoading = false;
      notifyListeners();
    }    
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    bool success = false;
    try {
      final response = await _supabaseService.signUp(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
      );
      if (response.user != null) {
        await _loadUserProfile();
        _checkEmailVerified();
        success = true;
      }
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error during signUp: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return success;
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    bool success = false;
    try {
      final response = await _supabaseService.signIn(
        email: email,
        password: password,
      );
      if (response.user != null) {
        await _loadUserProfile();
        _checkEmailVerified();
        success = true;
      }
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error during signIn: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return success;
  }

  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    bool success = false;
    try {
      final successResult = await _supabaseService.signInWithGoogle();
      if (successResult) {
        await _loadUserProfile();
        _checkEmailVerified();
        success = true;
      }
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error during signInWithGoogle: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return success;
  }

  Future<bool> signInWithFacebook() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    bool success = false;
    try {
      final successResult = await _supabaseService.signInWithFacebook();
      if (successResult) {
        await _loadUserProfile();
        _checkEmailVerified();
        success = true;
      }
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error during signInWithFacebook: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return success;
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _supabaseService.signOut();
      _currentUser = null;
      _isEmailVerified = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error during signOut: $e'); // Add this line
    } finally {
      _isLoading = false;      notifyListeners();
    }
  }

  Future<void> _loadUserProfile() async {
    try {
      final profile = await _supabaseService.getUserProfile();
      if (profile != null) {
        _currentUser = UserModel.fromJson(profile);
      }
    } catch (e) {
      _currentUser = null; //set current user to null if profile fails to load
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateProfile(Map<String, dynamic> updates) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _supabaseService.updateUserProfile(updates);
      await _loadUserProfile();
        if (updates.containsKey('email')) {
              await sendEmailVerification();
          }
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}