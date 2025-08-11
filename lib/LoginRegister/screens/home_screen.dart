import 'package:facetendy/LoginRegister/screens/AboutUsScreen.dart';
import 'package:facetendy/LoginRegister/screens/AdminLogin.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Import for SystemNavigator.pop()
import 'package:facetendy/LoginRegister/components/components.dart';
import 'package:facetendy/LoginRegister/screens/login_screen.dart';
import 'package:facetendy/LoginRegister/screens/signup_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  static String id = 'home_screen';

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Exit the app when the back button is pressed
        SystemNavigator.pop();
        return false; // Prevent default back button behavior
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const TopScreenImage(screenImageName: 'applogo.png'),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(
                        right: 15.0, left: 15, bottom: 15),
                    child: Column(
                      children: [
                        const ScreenTitle(title: 'Facetendy'),
                        const SizedBox(
                          height: 5,
                        ),
                        Center(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                textAlign: TextAlign.center,
                                "Take Attendance Using Phone",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      const Color.fromARGB(255, 141, 141, 141),
                                ),
                              ),
                              Text(
                                textAlign: TextAlign.center,
                                "With Face Detection",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      const Color.fromARGB(255, 141, 141, 141),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Hero(
                          tag: 'login_btn',
                          child: CustomButton(
                            buttonText: 'Login',
                            onPressed: () {
                              Navigator.pushNamed(context, AdminScreen.id);
                            },
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Hero(
                          tag: 'about_btn',
                          child: CustomButton(
                            buttonText: 'About Us',
                            onPressed: () {
                              Navigator.pushNamed(context, AboutUsScreen.id);
                            },
                          ),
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
    );
  }
}
