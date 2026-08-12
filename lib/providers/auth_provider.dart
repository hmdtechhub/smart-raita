import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/app_user.dart';
import '../services/storage_service.dart';

enum AuthStatus { unknown, signedOut, signedIn }

/// Authentication is Firebase-first. Local storage remains only as an
/// offline/demo fallback until `flutterfire configure` is completed.
class AuthProvider extends ChangeNotifier {
  AuthProvider({StorageService? storage}) : _storage = storage ?? StorageService();

  final StorageService _storage;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

  AuthStatus status = AuthStatus.unknown;
  AppUser? currentUser;
  String? errorMessage;
  String? infoMessage;
  bool isBusy = false;
  bool needsProfileCompletion = false;

  bool get firebaseReady => Firebase.apps.isNotEmpty;

  Future<void> restoreSession() async {
    if (firebaseReady) {
      try {
        final fbUser = fb.FirebaseAuth.instance.currentUser;
        if (fbUser != null) {
          currentUser = await _loadOrCreateFirestoreProfile(fbUser);
          needsProfileCompletion = currentUser!.state.isEmpty || currentUser!.district.isEmpty;
          status = AuthStatus.signedIn;
        } else {
          await _storage.clearSession();
          status = AuthStatus.signedOut;
        }
        notifyListeners();
        return;
      } catch (_) {
        status = AuthStatus.signedOut;
        notifyListeners();
        return;
      }
    }

    final email = await _storage.readSession();
    if (email == null) {
      status = AuthStatus.signedOut;
    } else {
      final users = await _storage.readUsers();
      final raw = users[email];
      if (raw != null) {
        currentUser = AppUser.fromJson((raw as Map).cast<String, dynamic>());
        status = AuthStatus.signedIn;
      } else {
        status = AuthStatus.signedOut;
      }
    }
    notifyListeners();
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String state = '',
    String district = '',
  }) async {
    isBusy = true;
    errorMessage = null;
    notifyListeners();

    final normalizedEmail = email.trim().toLowerCase();
    try {
      if (firebaseReady) {
        final credential = await fb.FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );
        await credential.user?.updateDisplayName(name.trim());
        final user = AppUser(
          email: normalizedEmail,
          name: name.trim(),
          phone: phone.trim(),
          state: state.trim(),
          district: district.trim(),
          uid: credential.user?.uid ?? '',
        );
        await _saveFirestoreProfile(user);
        currentUser = user;
        await _storage.saveSession(normalizedEmail);
        status = AuthStatus.signedIn;
      } else {
        // Offline/demo fallback only. Passwords are never stored when Firebase is active.
        final users = await _storage.readUsers();
        if (users.containsKey(normalizedEmail)) {
          throw AuthProviderException('An account already exists for this email.');
        }
        final user = AppUser(
          email: normalizedEmail,
          name: name.trim(),
          phone: phone.trim(),
          state: state.trim(),
          district: district.trim(),
          password: password,
        );
        users[normalizedEmail] = user.toJson();
        await _storage.saveUsers(users);
        await _storage.saveSession(normalizedEmail);
        currentUser = user;
        status = AuthStatus.signedIn;
      }
      isBusy = false;
      notifyListeners();
      return true;
    } on fb.FirebaseAuthException catch (e) {
      errorMessage = _firebaseMessage(e);
    } on AuthProviderException catch (e) {
      errorMessage = e.message;
    } catch (e) {
      errorMessage = 'Could not create the account. ${e.toString()}';
    }
    isBusy = false;
    notifyListeners();
    return false;
  }

  Future<bool> login({required String email, required String password}) async {
    isBusy = true;
    errorMessage = null;
    notifyListeners();

    final normalizedEmail = email.trim().toLowerCase();
    try {
      if (firebaseReady) {
        final credential = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );
        final fbUser = credential.user;
        if (fbUser == null) throw AuthProviderException('Could not read the signed-in account.');
        currentUser = await _loadOrCreateFirestoreProfile(fbUser);
      } else {
        final users = await _storage.readUsers();
        final raw = users[normalizedEmail];
        if (raw == null) throw AuthProviderException('No account found for this email. Please sign up first.');
        final user = AppUser.fromJson((raw as Map).cast<String, dynamic>());
        if (user.password != password) throw AuthProviderException('Incorrect password. Please try again.');
        currentUser = user;
      }

      await _storage.saveSession(normalizedEmail);
      needsProfileCompletion = currentUser!.state.isEmpty || currentUser!.district.isEmpty;
      status = AuthStatus.signedIn;
      isBusy = false;
      notifyListeners();
      return true;
    } on fb.FirebaseAuthException catch (e) {
      errorMessage = _firebaseMessage(e);
    } on AuthProviderException catch (e) {
      errorMessage = e.message;
    } catch (e) {
      errorMessage = 'Login failed. ${e.toString()}';
    }
    isBusy = false;
    notifyListeners();
    return false;
  }

  Future<bool> signInWithGoogle() async {
    isBusy = true;
    errorMessage = null;
    notifyListeners();

    if (!firebaseReady) {
      errorMessage = 'Firebase is not configured. Run `flutterfire configure` first.';
      isBusy = false;
      notifyListeners();
      return false;
    }

    try {
      fb.UserCredential userCredential;
      if (kIsWeb) {
        // Firebase Auth popup is the supported browser flow and avoids
        // requiring a separate GoogleSignIn client-id script in index.html.
        userCredential = await fb.FirebaseAuth.instance.signInWithPopup(
          fb.GoogleAuthProvider(),
        );
      } else {
        final googleAccount = await _googleSignIn.signIn();
        if (googleAccount == null) {
          isBusy = false;
          notifyListeners();
          return false;
        }
        final googleAuth = await googleAccount.authentication;
        final credential = fb.GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        userCredential = await fb.FirebaseAuth.instance.signInWithCredential(credential);
      }

      final fbUser = userCredential.user;
      if (fbUser == null || fbUser.email == null) {
        throw AuthProviderException('Google sign-in did not return an account email.');
      }

      currentUser = await _loadOrCreateFirestoreProfile(fbUser);
      needsProfileCompletion = currentUser!.state.isEmpty || currentUser!.district.isEmpty;
      await _storage.saveSession(currentUser!.email);
      status = AuthStatus.signedIn;
      isBusy = false;
      notifyListeners();
      return true;
    } on fb.FirebaseAuthException catch (e) {
      errorMessage = _firebaseMessage(e);
    } catch (e) {
      errorMessage = 'Google Sign-In failed. Check the Firebase Google provider and platform configuration.';
    }
    isBusy = false;
    notifyListeners();
    return false;
  }

  Future<void> completeProfile({required String state, required String district}) async {
    needsProfileCompletion = false;
    await updateProfile(state: state, district: district);
  }

  void dismissProfilePrompt() {
    needsProfileCompletion = false;
    notifyListeners();
  }

  Future<String> sendPasswordReset(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      return 'Enter a valid email address first.';
    }

    if (!firebaseReady) {
      return 'Firebase is not configured. Run `flutterfire configure` to enable live reset emails.';
    }

    try {
      await fb.FirebaseAuth.instance.sendPasswordResetEmail(email: normalizedEmail);
      return 'A password reset link has been sent to $normalizedEmail.';
    } on fb.FirebaseAuthException catch (e) {
      return _firebaseMessage(e);
    }
  }

  Future<void> updateProfile({
    String? name,
    String? phone,
    String? state,
    String? district,
  }) async {
    if (currentUser == null) return;
    final updated = currentUser!.copyWith(
      name: name,
      phone: phone,
      state: state,
      district: district,
    );

    if (firebaseReady) {
      await _saveFirestoreProfile(updated);
      await fb.FirebaseAuth.instance.currentUser?.updateDisplayName(updated.name);
    }

    final users = await _storage.readUsers();
    users[updated.email] = updated.toJson();
    await _storage.saveUsers(users);
    currentUser = updated;
    needsProfileCompletion = updated.state.isEmpty || updated.district.isEmpty;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      if (firebaseReady) {
        await fb.FirebaseAuth.instance.signOut();
      }
      await _googleSignIn.signOut();
    } catch (_) {}
    await _storage.clearSession();
    currentUser = null;
    needsProfileCompletion = false;
    status = AuthStatus.signedOut;
    notifyListeners();
  }

  Future<AppUser> _loadOrCreateFirestoreProfile(fb.User fbUser) async {
    final ref = FirebaseFirestore.instance.collection('users').doc(fbUser.uid);
    final snapshot = await ref.get();
    if (snapshot.exists && snapshot.data() != null) {
      return AppUser.fromJson({
        ...snapshot.data()!,
        'uid': fbUser.uid,
        'email': fbUser.email ?? '',
        'name': (snapshot.data()!['name'] as String?)?.isNotEmpty == true
            ? snapshot.data()!['name']
            : (fbUser.displayName ?? ''),
      });
    }

    final user = AppUser(
      uid: fbUser.uid,
      email: fbUser.email ?? '',
      name: fbUser.displayName ?? (fbUser.email?.split('@').first ?? 'Farmer'),
      phone: fbUser.phoneNumber ?? '',
    );
    await _saveFirestoreProfile(user);
    return user;
  }

  Future<void> _saveFirestoreProfile(AppUser user) async {
    if (!firebaseReady) return;
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      ...user.toJson(),
      'updatedAt': FieldValue.serverTimestamp(),
      'provider': (fb.FirebaseAuth.instance.currentUser?.providerData.isNotEmpty == true ? fb.FirebaseAuth.instance.currentUser!.providerData.first.providerId : 'password'),
      'smartRaitaBadge': 'Verified Smart Raita • Smart Raita Agri Ltd.',
    }, SetOptions(merge: true));
  }

  String _firebaseMessage(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'This email is already registered. Try logging in.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'weak-password':
        return 'Choose a stronger password (at least 6 characters).';
      case 'user-not-found':
      case 'invalid-credential':
        return 'No matching account was found or the password is incorrect.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled in Firebase Authentication.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait and try again.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }
}

class AuthProviderException implements Exception {
  final String message;
  AuthProviderException(this.message);
}
