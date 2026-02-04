import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// A ValueNotifier to globally expose the AuthServices instance.
ValueNotifier<AuthServices> authServices = ValueNotifier(AuthServices());

// AuthServices handles all Firebase Authentication related operations.
class AuthServices {
  // Instance of FirebaseAuth to interact with the service.
  final FirebaseAuth auth = FirebaseAuth.instance;
  
  // Getter for the currently logged-in user.
  User? get currentUser => auth.currentUser;
  
  // Stream to listen for authentication state changes (e.g., login, logout).
  Stream<User?> get authStateChanges => auth.authStateChanges();

  // Signs in a user with their email and password.
  Future<UserCredential> signin({
    required String email,
    required String pass,
  }) async {
    return await auth.signInWithEmailAndPassword(email: email, password: pass);
  }

  // Registers a new user with their email and password.
  Future<UserCredential> signup({
    required String email,
    required String pass,
  }) async {
    return await auth.createUserWithEmailAndPassword(
      email: email,
      password: pass,
    );
  }

  // Signs out the current user.
  Future<void> signout() async {
    await auth.signOut();
  }

  // Sends a password reset email to the specified address.
  Future<void> forogtPass({required String email}) async {
    await auth.sendPasswordResetEmail(email: email);
  }

  // Updates the display name of the currently authenticated user.
  Future<void> updateUsername({required String newusername}) async {
    await currentUser!.updateDisplayName(newusername);
  }

  // Deletes the user's account after re-authenticating them for security.
  Future<void> deleteAccount({
    required String email,
    required String pass,
  }) async {
    // Re-authentication is required before sensitive operations like account deletion.
    AuthCredential credential = EmailAuthProvider.credential(
      email: email,
      password: pass,
    );
    await currentUser!.reauthenticateWithCredential(credential);
    await currentUser!.delete();
    await auth.signOut();
  }

  // Updates the user's password after re-authenticating them.
  Future<void> resetPassword({
    required String email,
    required String pass,
    required String newpass,
  }) async {
    AuthCredential credential = EmailAuthProvider.credential(
      email: email,
      password: pass,
    );
    await currentUser!.reauthenticateWithCredential(credential);
    await currentUser!.updatePassword(newpass);
  }
}
