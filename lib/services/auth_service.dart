import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthService {
  FirebaseAuth? get _auth {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseAuth.instance;
      }
    } catch (_) {}
    return null; // Firebase is not initialized, likely missing google-services.json
  }

  Stream<User?> get authStateChanges => _auth?.authStateChanges() ?? const Stream.empty();

  User? get currentUser => _auth?.currentUser;

  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Mocked Google Sign-In for UI prototype.
      // Genuine GoogleSignIn requires Firebase console SHA-1 keys and specific package setup.
      await Future.delayed(const Duration(seconds: 1));
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<UserCredential?> signInWithEmailPassword(String email, String password) async {
    if (_auth == null) {
      await Future.delayed(const Duration(seconds: 1));
      return null; // Mock bypass
    }
    try {
      return await _auth!.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      return null;
    }
  }

  Future<UserCredential?> signUpWithEmailPassword(String email, String password) async {
    if (_auth == null) {
      await Future.delayed(const Duration(seconds: 1));
      return null; // Mock bypass
    }
    try {
      return await _auth!.createUserWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      return null;
    }
  }

  Future<void> signOut() async {
    await _auth?.signOut();
  }
}
