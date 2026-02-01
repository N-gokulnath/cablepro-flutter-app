/// Firebase Authentication Service
/// Handles Google Sign-In, email/password auth, and password reset
/// Uses local Drift database for user profile storage instead of Firestore
library;

import 'package:drift/drift.dart' as drift;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart' as app;
import '../../core/constants/app_constants.dart';
import '../datasources/local/database.dart' as local_db; // Prefixed to avoid User conflict
import '../providers/database_provider.dart';

/// Firebase Auth instance provider
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

/// Google Sign In instance with Drive scope
final googleSignInProvider = Provider<GoogleSignIn>((ref) {
  return GoogleSignIn(
    scopes: [
      'email',
      'profile',
      drive.DriveApi.driveAppdataScope, // Added for Backup
    ],
  );
});

/// Firebase Auth Service provider
final firebaseAuthServiceProvider = Provider<FirebaseAuthService>((ref) {
  return FirebaseAuthService(
    auth: ref.watch(firebaseAuthProvider),
    db: ref.watch(databaseProvider),
    googleSignIn: ref.watch(googleSignInProvider),
  );
});

/// Firebase Authentication Service
class FirebaseAuthService {
  final FirebaseAuth auth;
  final local_db.AppDatabase db;
  final GoogleSignIn googleSignIn;

  FirebaseAuthService({
    required this.auth,
    required this.db,
    required this.googleSignIn,
  });

  /// Get current Firebase user
  User? get currentUser => auth.currentUser;

  /// Auth state changes stream
  Stream<User?> get authStateChanges => auth.authStateChanges();

  /// Sign in with Google
  Future<app.AuthResponse> signInWithGoogle() async {
    try {
      // Trigger the Google Sign-In flow
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      
      if (googleUser == null) {
        throw AppAuthException(
          code: 'sign-in-cancelled',
          message: 'Google sign-in was cancelled',
        );
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential = await auth.signInWithCredential(credential);
      
      // Get or create user in Local DB
      final appUser = await getOrCreateUser(userCredential.user!);
      
      // Get ID token for app auth
      final idToken = await userCredential.user!.getIdToken();

      return app.AuthResponse(
        user: appUser,
        accessToken: idToken ?? '',
      );
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      throw AppAuthException(
        code: 'google-sign-in-failed',
        message: e.toString(),
      );
    }
  }

  /// Sign in with email and password
  Future<app.AuthResponse> signInWithEmail(String email, String password) async {
    try {
      final userCredential = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Get user from Local DB
      final appUser = await getOrCreateUser(userCredential.user!);
      
      // Get ID token
      final idToken = await userCredential.user!.getIdToken();

      return app.AuthResponse(
        user: appUser,
        accessToken: idToken ?? '',
      );
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      throw AppAuthException(
        code: 'sign-in-failed',
        message: e.toString(),
      );
    }
  }

  /// Create new account with email and password
  Future<app.AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    String? phone,
    UserRole role = UserRole.operator,
  }) async {
    try {
      final userCredential = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Update display name
      await userCredential.user!.updateDisplayName(name);

      // Create user in Local DB
      final newUser = await _saveUserToDb(
        uid: userCredential.user!.uid,
        email: email,
        name: name,
        phone: phone,
        role: role,
      );

      // Get ID token
      final idToken = await userCredential.user!.getIdToken();

      return app.AuthResponse(
        user: newUser,
        accessToken: idToken ?? '',
      );
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      throw AppAuthException(
        code: 'sign-up-failed',
        message: e.toString(),
      );
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      throw AppAuthException(
        code: 'reset-failed',
        message: e.toString(),
      );
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await Future.wait([
      auth.signOut(),
      googleSignIn.signOut(),
    ]);
  }

  /// Get or create user in Local DB
  Future<app.User> getOrCreateUser(User firebaseUser) async {
    // Check by Firebase UID first
    var dbUser = await db.getUserByFirebaseUid(firebaseUser.uid);
    
    // If not found, check by Email (for pre-existing users or email login)
    if (dbUser == null && firebaseUser.email != null) {
      dbUser = await db.getUserByEmail(firebaseUser.email!);
      
      // If found by email but missing UID, update it
      if (dbUser != null && (dbUser.firebaseUid == null || dbUser.firebaseUid != firebaseUser.uid)) {
        await db.updateUser(dbUser.copyWith(firebaseUid: drift.Value(firebaseUser.uid)));
        dbUser = await db.getUserByFirebaseUid(firebaseUser.uid);
      }
    }

    if (dbUser != null) {
      return _mapDbUserToAppUser(dbUser);
    } else {
      // Create new user
      return await _saveUserToDb(
        uid: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        name: firebaseUser.displayName ?? 'User',
        photoUrl: firebaseUser.photoURL,
        role: UserRole.operator,
      );
    }
  }

  /// Save user to Local DB
  Future<app.User> _saveUserToDb({
    required String uid,
    required String email,
    required String name,
    String? phone,
    String? photoUrl,
    UserRole role = UserRole.operator,
  }) async {
    final companion = local_db.UsersCompanion(
      firebaseUid: drift.Value(uid),
      username: drift.Value(email.split('@').first),
      email: drift.Value(email),
      name: drift.Value(name),
      phone: drift.Value(phone),
      photoUrl: drift.Value(photoUrl),
      role: drift.Value(role.name),
      isActive: const drift.Value(true),
      createdAt: drift.Value(DateTime.now()),
      lastLoginAt: drift.Value(DateTime.now()),
    );

    final id = await db.insertUser(companion);
    final newUser = await db.getUserById(id);
    
    if (newUser == null) throw Exception('Failed to create user');
    return _mapDbUserToAppUser(newUser);
  }

  /// Map Drift User to App User
  app.User _mapDbUserToAppUser(dynamic dbUser) {
    // dbUser is the Drift generated User class
    // We can cast it if we knew the type, but implicit dynamic is okay
    return app.User(
      id: dbUser.id,
      username: dbUser.username,
      email: dbUser.email ?? '',
      name: dbUser.name,
      phone: dbUser.phone,
      photoUrl: dbUser.photoUrl,
      role: UserRole.values.firstWhere(
        (r) => r.name == dbUser.role,
        orElse: () => UserRole.operator,
      ),
      isActive: dbUser.isActive,
      createdAt: dbUser.createdAt,
      lastLoginAt: dbUser.lastLoginAt,
    );
  }

  /// Get friendly error message
  static String getErrorMessage(FirebaseAuthException e) {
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
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'sign-in-cancelled':
        return 'Sign-in was cancelled.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return e.message ?? 'An error occurred. Please try again.';
    }
  }
}

/// Custom Auth Exception indicating app-level errors (not just Firebase)
class AppAuthException implements Exception {
  final String code;
  final String message;

  AppAuthException({required this.code, required this.message});

  @override
  String toString() => message;
}
