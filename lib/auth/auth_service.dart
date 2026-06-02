import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static FirebaseAuth auth = FirebaseAuth.instance;

  static Future<UserCredential?> registerNewUser({
    required String name,
    required String email,
    required String pass,
  }) async {
    try {
      UserCredential userCredential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: pass,
      );
      await userCredential.user!.updateDisplayName(name);
      // await userCredential.user!.updatePhoneNumber(name);
      await userCredential.user!.reload();
      return userCredential;
    } on FirebaseAuthException catch (e) {
      log(e.toString());
      print(e);
    }
  }

  static Future<UserCredential?> login({
    required String email,
    required String password,
  }) async {
    try {
      return await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      log(e.toString());
      print(e);
    }
  }
}
