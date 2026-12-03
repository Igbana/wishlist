import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
//  keytool -list -v -alias androiddebugkey -keystore C:\Users\Igbana\.android\debug.keystore

class AuthServices {
  User? get currentUser => FirebaseAuth.instance.currentUser;

  Future<User?> userSgnedIn() async {
    return FirebaseAuth.instance.currentUser;
  }

  Future<User?> register(String email, String password) async {
    final credential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email, password: password);
    final user = credential.user;
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid);
    final doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set({
        'email': user.email,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await docRef.update({'lastLogin': FieldValue.serverTimestamp()});
    }
    return user;
  }

  Future<User?> signInWithGoogle() async {
    await GoogleSignIn.instance.initialize();
    final googleUser = await GoogleSignIn.instance.authenticate();
    final googleAuth = googleUser.authentication;
    final credential = await FirebaseAuth.instance.signInWithCredential(
      GoogleAuthProvider.credential(idToken: googleAuth.idToken),
    );
    final user = credential.user;
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid);
    final doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set({
        'email': user.email,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await docRef.update({'lastLogin': FieldValue.serverTimestamp()});
    }
    return user;
  }

  Future<User?> signIn(String email, String password) async {
    final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid);
    final doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set({
        'email': user.email,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await docRef.update({'lastLogin': FieldValue.serverTimestamp()});
    }
    return user;
  }

  Future<void> resetPassword(String email) async {
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await GoogleSignIn.instance.signOut();
    await FirebaseAuth.instance.signOut();
  }
}
