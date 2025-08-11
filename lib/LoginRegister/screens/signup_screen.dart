import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:facetendy/LoginRegister/components/components.dart';
import 'package:facetendy/LoginRegister/screens/home_screen.dart';
import 'package:facetendy/LoginRegister/screens/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:facetendy/LoginRegister/constants.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  static String id = 'signup_screen';

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Make the fields nullable
  String? _email;
  String? _password;
  String? _confirmPass;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.popAndPushNamed(context, HomeScreen.id);
        return true;
      },
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 255, 90, 90),
        body: LoadingOverlay(
          isLoading: _saving,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    vertical: 20.0, horizontal: 15.0),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 255, 255,
                      255), // Light grey background for the container
                  borderRadius: BorderRadius.circular(12.0), // Rounded corners
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3), // Shadow position
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const TopScreenImage(screenImageName: 'sign.jpg'),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const ScreenTitle(title: 'Sign Up'),
                            CustomTextField(
                              textField: TextField(
                                onChanged: (value) {
                                  _email = value; // Assigning value to _email
                                },
                                style: const TextStyle(
                                  fontSize: 20,
                                ),
                                decoration: kTextInputDecoration.copyWith(
                                  hintText: 'Email',
                                ),
                              ),
                            ),
                            CustomTextField(
                              textField: TextField(
                                obscureText: true,
                                onChanged: (value) {
                                  _password =
                                      value; // Assigning value to _password
                                },
                                style: const TextStyle(
                                  fontSize: 20,
                                ),
                                decoration: kTextInputDecoration.copyWith(
                                  hintText: 'Password',
                                ),
                              ),
                            ),
                            CustomTextField(
                              textField: TextField(
                                obscureText: true,
                                onChanged: (value) {
                                  _confirmPass =
                                      value; // Assigning value to _confirmPass
                                },
                                style: const TextStyle(
                                  fontSize: 20,
                                ),
                                decoration: kTextInputDecoration.copyWith(
                                  hintText: 'Confirm Password',
                                ),
                              ),
                            ),
                            CustomBottomScreen(
                              textButton: 'SignUp',
                              heroTag: 'signup_btn',
                              question: 'Have an account?',
                              buttonPressed: () async {
                                FocusManager.instance.primaryFocus?.unfocus();
                                setState(() {
                                  _saving = true;
                                });

                                // Explicitly check if fields are null or empty
                                if (_email == null ||
                                    _email!.isEmpty ||
                                    _password == null ||
                                    _password!.isEmpty ||
                                    _confirmPass == null ||
                                    _confirmPass!.isEmpty) {
                                  setState(() {
                                    _saving = false;
                                  });
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Text('Error'),
                                        content: Text('Field cannot be empty'),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            child: Text('OK'),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                  return; // Exit early if any field is empty
                                }

                                // Check if passwords match
                                if (_confirmPass != _password) {
                                  setState(() {
                                    _saving = false;
                                  });
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Text('Error'),
                                        content: Text('Passwords do not match'),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            child: Text('OK'),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                  return; // Exit early if passwords do not match
                                }

                                // Check if password is long enough
                                if (_password!.length < 6) {
                                  setState(() {
                                    _saving = false;
                                  });
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Text('Error'),
                                        content: Text(
                                            'Password must be at least 6 characters long'),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            child: Text('OK'),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                  return; // Exit early if password is too short
                                }

                                // Proceed with sign-up logic
                                try {
                                  UserCredential userCredential = await _auth
                                      .createUserWithEmailAndPassword(
                                          email: _email!, password: _password!);

                                  // Save user data to Firestore
                                  await _firestore.collection('users').add({
                                    'email': _email,
                                    'created_at': FieldValue.serverTimestamp(),
                                  });

                                  if (context.mounted) {
                                    setState(() {
                                      _saving = false;
                                    });

                                    signUpAlert(
                                      context: context,
                                      title: 'Good Job!',
                                      desc:
                                          'Sign-up successful. You can now log in.',
                                      btnText: 'Login Now',
                                      onPressed: () {
                                        Navigator.popAndPushNamed(
                                            context, SignUpScreen.id);
                                        Navigator.pushNamed(
                                            context, LoginScreen.id);
                                      },
                                    ).show();
                                  }
                                } on FirebaseAuthException catch (e) {
                                  setState(() {
                                    _saving = false;
                                  });

                                  if (e.code == 'email-already-in-use') {
                                    showDialog(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return AlertDialog(
                                          title: Text('Error'),
                                          content: Text(
                                              'The email address is already in use by another account. Please use a different email address.'),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                              child: Text('OK'),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  } else if (e.code == 'invalid-email') {
                                    showDialog(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return AlertDialog(
                                          title: Text('Error'),
                                          content: Text(
                                              'Email format is invalid. Please enter a valid email address.'),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                              child: Text('OK'),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  } else {
                                    showDialog(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return AlertDialog(
                                          title: Text('Error'),
                                          content: Text(
                                              'An Error occurred while signing up. Please try again later.'),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                              child: Text('OK'),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  }
                                }
                              },
                              questionPressed: () async {
                                Navigator.pushNamed(context, LoginScreen.id);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
