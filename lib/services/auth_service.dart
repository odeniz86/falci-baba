import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../config/app_config.dart';
import 'profile_service.dart';

class AuthService {
  AuthService({ProfileService? profileService})
      : _profile = profileService ?? ProfileService();

  final ProfileService _profile;
  // Web client ID (google-services.json client_type=3) — Android'de idToken için gerekli.
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId:
        '809267190343-oj1scag8kocr2i34treei3ikrl9ij5dp.apps.googleusercontent.com',
  );

  Stream<User?> get authStateChanges {
    if (AppConfig.useMock) return Stream<User?>.value(null);
    return FirebaseAuth.instance.authStateChanges();
  }

  User? get currentUser {
    if (AppConfig.useMock) return null;
    return FirebaseAuth.instance.currentUser;
  }

  bool get isLoggedIn {
    if (AppConfig.useMock) return true;
    return FirebaseAuth.instance.currentUser != null;
  }

  /// Storage / Functions için oturum şart — anonim yok.
  Future<void> ensureSignedIn() async {
    if (AppConfig.useMock) return;
    if (FirebaseAuth.instance.currentUser != null) return;
    throw StateError('Giriş gerekli');
  }

  Future<UserCredential?> signInWithEmail(String email, String password) async {
    if (AppConfig.useMock) {
      await _profile.setGuest(false);
      await _profile.setOnboardingDone();
      return null;
    }
    final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _profile.setGuest(false);
    await _profile.setOnboardingDone();
    return cred;
  }

  Future<UserCredential?> registerWithEmail(
    String email,
    String password, {
    String? displayName,
  }) async {
    final name = displayName?.trim() ?? '';
    if (AppConfig.useMock) {
      await _profile.setGuest(false);
      await _profile.setOnboardingDone();
      if (name.isNotEmpty) {
        await _profile.ensureNameProfile(name);
      }
      return null;
    }
    final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    if (name.isNotEmpty) {
      await cred.user?.updateDisplayName(name);
      await cred.user?.reload();
      await _profile.ensureNameProfile(name);
    }
    await _profile.setGuest(false);
    await _profile.setOnboardingDone();
    return cred;
  }

  Future<UserCredential?> signInWithGoogle() async {
    if (AppConfig.useMock) {
      await _profile.setGuest(false);
      await _profile.setOnboardingDone();
      return null;
    }
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final cred = await FirebaseAuth.instance.signInWithCredential(credential);
      final googleName = googleUser.displayName?.trim();
      if (googleName != null && googleName.isNotEmpty) {
        if (cred.user?.displayName == null ||
            cred.user!.displayName!.trim().isEmpty) {
          await cred.user?.updateDisplayName(googleName);
        }
        await _profile.ensureNameProfile(googleName);
      } else {
        final authName = cred.user?.displayName?.trim();
        if (authName != null && authName.isNotEmpty) {
          await _profile.ensureNameProfile(authName);
        }
      }
      await _profile.setGuest(false);
      await _profile.setOnboardingDone();
      return cred;
    } catch (e, st) {
      debugPrint('Google sign-in hata: $e\n$st');
      rethrow;
    }
  }

  /// Auth displayName varsa ve lokal profil boşsa senkronlar.
  Future<String?> syncDisplayNameToProfile() async {
    if (AppConfig.useMock) return null;
    final name = currentUser?.displayName?.trim();
    if (name == null || name.isEmpty) return null;
    await _profile.ensureNameProfile(name);
    return name;
  }

  Future<void> signOut() async {
    await _profile.setGuest(false);
    if (AppConfig.useMock) return;
    await _googleSignIn.signOut();
    await FirebaseAuth.instance.signOut();
  }

  /// Sunucudaki fal + görselleri siler, sonra Auth hesabını siler.
  Future<void> deleteAccountAndData() async {
    if (AppConfig.useMock) {
      await _profile.clearAllLocal();
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Giriş yok');

    final callable = FirebaseFunctions.instanceFor(region: 'us-central1')
        .httpsCallable(
      'deleteMyData',
      options: HttpsCallableOptions(timeout: const Duration(seconds: 120)),
    );
    await callable.call();

    await _profile.clearAllLocal();
    await _googleSignIn.signOut();
    await user.delete();
  }
}
