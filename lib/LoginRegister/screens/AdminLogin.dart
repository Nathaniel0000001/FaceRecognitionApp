import 'package:facetendy/LoginRegister/screens/AdminPanel.dart';
import 'package:flutter/material.dart';
import 'package:facetendy/LoginRegister/components/components.dart';
import 'package:facetendy/LoginRegister/constants.dart';
import 'package:facetendy/LoginRegister/screens/welcome.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:facetendy/LoginRegister/screens/home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  static String id = 'admin';

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _auth = FirebaseAuth.instance;
  late String _email;
  late String _password;
  bool _saving = false;

  final String allowedEmail = "admin@gmail.com";

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return WillPopScope(
      onWillPop: () async {
        Navigator.popAndPushNamed(context, HomeScreen.id);
        return false;
      },
      child: Scaffold(
        body: LoadingOverlay(
          isLoading: _saving,
          child: SafeArea(
            child: Stack(
              children: [
                // Background image
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/bg.jpg', // Background image path remains
                    fit: BoxFit.cover,
                  ),
                ),
                // Foreground content
                Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 80.0, horizontal: 15.0),
                  child: Container(
                    padding: const EdgeInsets.all(15.0),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 240, 240, 240)
                          .withOpacity(0.4), // Outer container color
                      borderRadius: BorderRadius.circular(15.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.6),
                          spreadRadius: 3,
                          blurRadius: 7,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 20.0, horizontal: 15.0),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 255, 255, 255)
                            .withOpacity(0.9),
                        borderRadius: BorderRadius.circular(12.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.5),
                            spreadRadius: 2,
                            blurRadius: 5,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment
                            .center, // Center content vertically
                        children: [
                          const ScreenTitle(
                            title: 'Login',
                          ),
                          const SizedBox(height: 20),
                          CustomTextField(
                            textField: TextField(
                              onChanged: (value) {
                                _email = value;
                              },
                              style: const TextStyle(fontSize: 18),
                              decoration: kTextInputDecoration.copyWith(
                                  hintText: 'email: admin@gmail.com'),
                            ),
                          ),
                          const SizedBox(height: 10),
                          CustomTextField(
                            textField: TextField(
                              obscureText: true,
                              onChanged: (value) {
                                _password = value;
                              },
                              style: const TextStyle(fontSize: 20),
                              decoration: kTextInputDecoration.copyWith(
                                  hintText: 'pass: 123456'),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20.0),
                            child: ElevatedButton(
                              onPressed: () async {
                                FocusManager.instance.primaryFocus?.unfocus();
                                setState(() {
                                  _saving = true;
                                });
                                try {
                                  await _auth.signInWithEmailAndPassword(
                                      email: _email, password: _password);
                                  if (FirebaseAuth
                                          .instance.currentUser?.email ==
                                      allowedEmail) {
                                    if (context.mounted) {
                                      setState(() {
                                        _saving = false;
                                        Navigator.popAndPushNamed(
                                            context, AdminScreen.id);
                                      });
                                      Navigator.pushNamed(
                                          context, WelcomeScreen.id);
                                    }
                                  } else {
                                    setState(() {
                                      _saving = false;
                                    });
                                    showDialog(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return AlertDialog(
                                          title: const Text('Access Denied'),
                                          content: const Text(
                                              'You do not have permission to access this screen.'),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                              child: const Text('OK'),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  }
                                } catch (e) {
                                  Navigator.pop(context);
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: const Text('Error'),
                                        content: const Text(
                                            'Incorrect email or password. Please try again.'),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            child: const Text('OK'),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                minimumSize: Size(screenWidth - 30, 50),
                                backgroundColor:
                                    const Color.fromARGB(255, 12, 160, 245),
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30.0),
                                ),
                              ),
                              child: const Text(
                                'Login',
                                style: TextStyle(
                                    fontSize: 18,
                                    color: Color.fromARGB(255, 255, 255, 255)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
