import 'package:firebase_auth/firebase_auth.dart';

void signInAnonymously() async {
  try {
    UserCredential userCredential = await FirebaseAuth.instance.signInAnonymously();
    print("Signed in as: ${userCredential.user?.uid}");
  } catch (e) {
    print("Error signing in anonymously: $e");
  }
}