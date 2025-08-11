import 'package:facetendy/Face_Recognition/RecognitionScreenCam.dart';
import 'package:facetendy/LoginRegister/screens/AboutUsScreen.dart';
import 'package:facetendy/LoginRegister/screens/AdminLogin.dart';
import 'package:facetendy/LoginRegister/screens/AdminPanel.dart';
import 'package:facetendy/LoginRegister/screens/AttendanceSelector.dart';
import 'package:facetendy/LoginRegister/screens/ViewAllScreen.dart';
import 'package:facetendy/LoginRegister/screens/weekly_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:facetendy/LoginRegister/screens/home_screen.dart';
import 'package:facetendy/LoginRegister/screens/login_screen.dart';
import 'package:facetendy/LoginRegister/screens/signup_screen.dart';
import 'package:facetendy/LoginRegister/screens/welcome.dart';
import 'package:facetendy/Face_Recognition/RecognitionScreen.dart';
import 'package:facetendy/Face_Recognition/RegistrationScreen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
          textTheme: const TextTheme(
        bodyMedium: TextStyle(
          fontFamily: 'Ubuntu',
        ),
      )),
      initialRoute: HomeScreen.id,
      routes: {
        HomeScreen.id: (context) => HomeScreen(),
        AboutUsScreen.id: (context) => AboutUsScreen(),
        AdminScreen.id: (context) => AdminScreen(),
        AdminPanel.id: (context) => AdminPanel(),
        LoginScreen.id: (context) => LoginScreen(),
        SignUpScreen.id: (context) => SignUpScreen(),
        RecognitionScreen.id: (context) => RecognitionScreen(),
        RecognitionScreenCam.id: (context) => RecognitionScreenCam(),
        RegistrationScreen.id: (context) => RegistrationScreen(),
        ViewAllScreen.id: (context) => ViewAllScreen(),
        WeeklyScreen.id: (context) => WeeklyScreen(),
        WelcomeScreen.id: (context) => WelcomeScreen(),
      },
    );
  }
}
