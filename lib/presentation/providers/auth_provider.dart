/// Authentication state provider with Firebase support
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../data/models/user_model.dart';
import '../../data/services/firebase_auth_service.dart';
import '../../core/constants/app_constants.dart';

/// Secure storage instance
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
});

/// Authentication state
class AuthState {
  final User? user;
  final String? accessToken;
  final bool isLoading;
  final String? error;
  final bool isInitialized;

  const AuthState({
    this.user,
    this.accessToken,
    this.isLoading = false,
    this.error,
    this.isInitialized = false,
  });

  bool get isLoggedIn => user != null && accessToken != null;
  bool get isAdmin => user?.role == UserRole.admin;

  AuthState copyWith({
    User? user,
    String? accessToken,
    bool? isLoading,
    String? error,
    bool? isInitialized,
  }) {
    return AuthState(
      user: user ?? this.user,
      accessToken: accessToken ?? this.accessToken,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }

  /// Initial state
  factory AuthState.initial() => const AuthState();

  /// Loading state
  factory AuthState.loading() => const AuthState(isLoading: true);

  /// Authenticated state
  factory AuthState.authenticated(User user, String token) => AuthState(
    user: user,
    accessToken: token,
    isInitialized: true,
  );

  /// Error state
  factory AuthState.error(String message) => AuthState(
    error: message,
    isInitialized: true,
  );
}

/// Auth state notifier with Firebase support
class AuthNotifier extends StateNotifier<AuthState> {
  final FlutterSecureStorage _storage;
  final FirebaseAuthService _authService;

  AuthNotifier(this._storage, this._authService) : super(AuthState.initial()) {
    _initializeAuth();
  }

  /// Storage keys
  static const _keyToken = 'access_token';
  static const _keyUserId = 'user_id';
  static const _keyUsername = 'username';
  static const _keyUserRole = 'user_role';
  static const _keyUserName = 'user_name';
  static const _keyUserEmail = 'user_email';
  static const _keyRememberMe = 'remember_me';

  /// Initialize auth state from Firebase
  Future<void> _initializeAuth() async {
    try {
      // Check if user is already signed in with Firebase
      final firebaseUser = _authService.currentUser;
      
      if (firebaseUser != null) {
        // Get user data from Local DB via AuthService
        final appUser = await _authService.getOrCreateUser(firebaseUser);
        final idToken = await firebaseUser.getIdToken();
        
        state = AuthState.authenticated(appUser, idToken ?? '');
      } else {
        // Try loading from secure storage (remember me)
        await _loadSavedCredentials();
      }
    } catch (e) {
      state = AuthState(isInitialized: true);
    }
  }

  /// Load saved credentials on app start
  Future<void> _loadSavedCredentials() async {
    try {
      final rememberMe = await _storage.read(key: _keyRememberMe);
      if (rememberMe != 'true') {
        state = AuthState(isInitialized: true);
        return;
      }

      final token = await _storage.read(key: _keyToken);
      final userId = await _storage.read(key: _keyUserId);
      final username = await _storage.read(key: _keyUsername);
      final role = await _storage.read(key: _keyUserRole);
      final name = await _storage.read(key: _keyUserName);
      final email = await _storage.read(key: _keyUserEmail);

      if (token != null && userId != null && username != null) {
        final user = User(
          id: int.parse(userId),
          username: username,
          email: email ?? '',
          role: UserRole.values.firstWhere(
            (r) => r.name == role,
            orElse: () => UserRole.operator,
          ),
          name: name ?? username,
        );
        state = AuthState.authenticated(user, token);
      } else {
        state = AuthState(isInitialized: true);
      }
    } catch (e) {
      state = AuthState(isInitialized: true);
    }
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    state = AuthState.loading();

    try {
      final response = await _authService.signInWithGoogle();
      await _saveCredentials(response.user, response.accessToken, true);
      state = AuthState.authenticated(response.user, response.accessToken);
      return true;
    } on AppAuthException catch (e) {
      state = AuthState.error(e.message);
      return false;
    } catch (e) {
      state = AuthState.error('Sign in failed: ${e.toString()}');
      return false;
    }
  }

  /// Sign in with email and password
  Future<bool> signInWithEmail(String email, String password, {bool rememberMe = false}) async {
    state = AuthState.loading();

    try {
      final response = await _authService.signInWithEmail(email, password);
      await _saveCredentials(response.user, response.accessToken, rememberMe);
      state = AuthState.authenticated(response.user, response.accessToken);
      return true;
    } on AppAuthException catch (e) {
      state = AuthState.error(e.message);
      return false;
    } on fb.FirebaseAuthException catch (e) {
      state = AuthState.error(_getFirebaseErrorMessage(e));
      return false;
    } catch (e) {
      state = AuthState.error('Sign in failed: ${e.toString()}');
      return false;
    }
  }

  /// Sign up with email and password
  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    String? phone,
    UserRole role = UserRole.operator,
  }) async {
    state = AuthState.loading();

    try {
      final response = await _authService.signUpWithEmail(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );
      await _saveCredentials(response.user, response.accessToken, true);
      state = AuthState.authenticated(response.user, response.accessToken);
      return true;
    } on AppAuthException catch (e) {
      state = AuthState.error(e.message);
      return false;
    } on fb.FirebaseAuthException catch (e) {
      state = AuthState.error(_getFirebaseErrorMessage(e));
      return false;
    } catch (e) {
      state = AuthState.error('Sign up failed: ${e.toString()}');
      return false;
    }
  }

  /// Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      await _authService.sendPasswordResetEmail(email);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Legacy login for demo mode (fallback when Firebase is not configured)
  Future<bool> loginDemo(LoginCredentials credentials) async {
    state = AuthState.loading();

    try {
      await Future.delayed(const Duration(seconds: 1));

      User? user;
      String token = 'demo_token_${DateTime.now().millisecondsSinceEpoch}';

      if (credentials.username == 'admin' && credentials.password == 'admin123') {
        user = const User(
          id: 1,
          username: 'admin',
          email: 'admin@cablepro.com',
          role: UserRole.admin,
          name: 'Admin User',
        );
      } else if (credentials.username == 'operator' && credentials.password == 'operator123') {
        user = const User(
          id: 2,
          username: 'operator',
          email: 'operator@cablepro.com',
          role: UserRole.operator,
          name: 'Demo Operator',
        );
      } else {
        state = AuthState.error('Invalid username or password');
        return false;
      }

      if (credentials.rememberMe) {
        await _saveCredentials(user, token, true);
      }

      state = AuthState.authenticated(user, token);
      return true;
    } catch (e) {
      state = AuthState.error('Login failed: ${e.toString()}');
      return false;
    }
  }

  /// Save credentials to secure storage
  Future<void> _saveCredentials(User user, String token, bool rememberMe) async {
    if (rememberMe) {
      await _storage.write(key: _keyToken, value: token);
      await _storage.write(key: _keyUserId, value: user.id.toString());
      await _storage.write(key: _keyUsername, value: user.username);
      await _storage.write(key: _keyUserRole, value: user.role.name);
      await _storage.write(key: _keyUserName, value: user.name);
      await _storage.write(key: _keyUserEmail, value: user.email);
      await _storage.write(key: _keyRememberMe, value: 'true');
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      await _authService.signOut();
    } catch (_) {}
    await _storage.deleteAll();
    state = AuthState(isInitialized: true);
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Get friendly Firebase error message
  String _getFirebaseErrorMessage(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return e.message ?? 'An error occurred. Please try again.';
    }
  }
}

/// Auth state provider
final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final storage = ref.watch(secureStorageProvider);
  final authService = ref.watch(firebaseAuthServiceProvider);
  return AuthNotifier(storage, authService);
});

/// Current user provider (convenience)
final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authStateProvider).user;
});

/// Is admin provider (convenience)
final isAdminProvider = Provider<bool>((ref) {
  return ref.watch(authStateProvider).isAdmin;
});
