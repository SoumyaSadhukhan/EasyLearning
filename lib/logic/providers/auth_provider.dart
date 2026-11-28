import 'package:flutter/foundation.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

/// Provider handling offline authentication, session state, and login validation.
class AuthProvider extends ChangeNotifier {
  final AuthRepository authRepository;

  AuthModel? _auth;
  AuthModel? get auth => _auth;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _auth?.isLoggedIn ?? false;
  String get username => _auth?.username ?? 'student';

  AuthProvider({required this.authRepository});

  /// Loads current session state from local storage.
  Future<void> loadSession() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _auth = await authRepository.getAuth();
    } catch (e) {
      _errorMessage = 'Could not load local session: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Attempts to log in with username and password.
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await authRepository.login(username, password);
      if (success) {
        _auth = await authRepository.getAuth();
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Invalid username or password. Please try again!';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Login error: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Logs out of the local session.
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await authRepository.logout();
      _auth = await authRepository.getAuth();
    } catch (e) {
      _errorMessage = 'Logout error: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Changes the global password.
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await authRepository.changePassword(currentPassword, newPassword);
      if (success) {
        _auth = await authRepository.getAuth();
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Current password was incorrect.';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Password update error: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
