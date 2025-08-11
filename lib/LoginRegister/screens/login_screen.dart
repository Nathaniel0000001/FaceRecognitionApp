import 'package:flutter/material.dart';
import 'package:facetendy/LoginRegister/components/components.dart';
import 'package:facetendy/LoginRegister/constants.dart';
import 'package:facetendy/LoginRegister/screens/welcome.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:facetendy/LoginRegister/screens/home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  static String id = 'login_screen';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = FirebaseAuth.instance;
  late String _email;
  late String _password;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.popAndPushNamed(context, HomeScreen.id);
        return false;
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
                    borderRadius:
                        BorderRadius.circular(12.0), // Rounded corners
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
                    children: [
                      Image.asset(
                        'assets/images/log.jpg', // Assuming the image is located in assets/images/
                        height:
                            300.0, // Adjust this value to make the image larger
                        width: double
                            .infinity, // The image will stretch to full width
                      ),
                      Expanded(
                        flex: 2,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const ScreenTitle(title: 'Login'),
                            CustomTextField(
                              textField: TextField(
                                  onChanged: (value) {
                                    _email = value;
                                  },
                                  style: const TextStyle(
                                    fontSize: 20,
                                  ),
                                  decoration: kTextInputDecoration.copyWith(
                                      hintText: 'Email')),
                            ),
                            CustomTextField(
                              textField: TextField(
                                obscureText: true,
                                onChanged: (value) {
                                  _password = value;
                                },
                                style: const TextStyle(
                                  fontSize: 20,
                                ),
                                decoration: kTextInputDecoration.copyWith(
                                    hintText: 'Password'),
                              ),
                            ),
                            CustomBottomScreen(
                              textButton: 'Login',
                              heroTag: 'login_btn',
                              question: 'Forgot password?',
                              buttonPressed: () async {
                                FocusManager.instance.primaryFocus?.unfocus();
                                setState(() {
                                  _saving = true;
                                });
                                try {
                                  await _auth.signInWithEmailAndPassword(
                                      email: _email, password: _password);

                                  if (context.mounted) {
                                    setState(() {
                                      _saving = false;
                                      Navigator.popAndPushNamed(
                                          context, LoginScreen.id);
                                    });
                                    Navigator.pushNamed(
                                        context, WelcomeScreen.id);
                                  }
                                } catch (e) {
                                  Navigator.pop(context);
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Text('Error'),
                                        content: Text(
                                            'Incorrect email or password. Please try again.'),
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
                              },
                              questionPressed: () {
                                // Display the dialog to request current password
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    String email = '';
                                    String currentPassword = '';
                                    String newPassword = '';
                                    return AlertDialog(
                                      title: Text('Change Password',
                                          style: TextStyle(
                                              color: const Color.fromARGB(
                                                  255, 255, 0, 0),
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold)),
                                      backgroundColor: const Color.fromARGB(
                                          255, 255, 255, 255), // Red background
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          TextField(
                                            onChanged: (value) {
                                              email = value;
                                            },
                                            decoration: InputDecoration(
                                              hintText: 'Email',
                                              hintStyle: TextStyle(
                                                  color: const Color.fromARGB(
                                                      255, 8, 8, 8)),
                                              fillColor: Colors.white,
                                              filled: true,
                                              border: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: const Color.fromARGB(
                                                      255,
                                                      255,
                                                      50,
                                                      50), // Border color
                                                  width:
                                                      3.0, // Border thickness
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        10.0), // Border radius
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: 10),
                                          TextField(
                                            onChanged: (value) {
                                              currentPassword = value;
                                            },
                                            obscureText: true,
                                            decoration: InputDecoration(
                                              hintText: 'Current Password',
                                              hintStyle: TextStyle(
                                                  color: const Color.fromARGB(
                                                      255, 8, 8, 8)),
                                              fillColor: Colors.white,
                                              filled: true,
                                              border: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: const Color.fromARGB(
                                                      255,
                                                      255,
                                                      50,
                                                      50), // Border color
                                                  width:
                                                      3.0, // Border thickness
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        10.0), // Border radius
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: 10),
                                          TextField(
                                            onChanged: (value) {
                                              newPassword = value;
                                            },
                                            obscureText: true,
                                            decoration: InputDecoration(
                                              hintText: 'New Password',
                                              hintStyle: TextStyle(
                                                  color: const Color.fromARGB(
                                                      255, 8, 8, 8)),
                                              fillColor: Colors.white,
                                              filled: true,
                                              border: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: const Color.fromARGB(
                                                      255,
                                                      255,
                                                      50,
                                                      50), // Border color
                                                  width:
                                                      3.0, // Border thickness
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        10.0), // Border radius
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () async {
                                            try {
                                              // Sign in with the provided email and current password
                                              await _auth
                                                  .signInWithEmailAndPassword(
                                                email: email,
                                                password: currentPassword,
                                              );

                                              // If sign-in is successful, update the password
                                              User? user = FirebaseAuth
                                                  .instance.currentUser;
                                              if (user != null) {
                                                await user.updatePassword(
                                                    newPassword);
                                              }

                                              // Show success dialog
                                              Navigator.pop(context);
                                              showDialog(
                                                context: context,
                                                builder:
                                                    (BuildContext context) {
                                                  return AlertDialog(
                                                    title: Text(
                                                      'Passsword Changed',
                                                    ),
                                                    content: Text(
                                                        'Password successfully changed'),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () {
                                                          Navigator.pop(
                                                              context);
                                                        },
                                                        child: Text('OK'),
                                                      ),
                                                    ],
                                                  );
                                                },
                                              );
                                            } catch (e) {
                                              // If sign-in or update fails, show error
                                              Navigator.pop(context);
                                              showDialog(
                                                context: context,
                                                builder:
                                                    (BuildContext context) {
                                                  return AlertDialog(
                                                    title: Text('Error'),
                                                    content: Text(
                                                        'Incorrect email or password. Please try again.'),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () {
                                                          Navigator.pop(
                                                              context);
                                                        },
                                                        child: Text('OK'),
                                                      ),
                                                    ],
                                                  );
                                                },
                                              );
                                            }
                                          },
                                          child: Text(
                                            'Submit',
                                            style: TextStyle(
                                                color: Colors.red,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                          },
                                          child: Text(
                                            'Cancel',
                                            style: TextStyle(
                                                color: Colors.red,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )),
      ),
    );
  }
}
