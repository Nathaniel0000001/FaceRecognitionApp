import 'package:flutter/material.dart';

// Alert function to show basic alerts with a title, description, and an action button.
void showAlert({
  required BuildContext context,
  required String title,
  required String desc,
  required VoidCallback onPressed,
}) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(title),
        content: Text(desc),
        actions: <Widget>[
          TextButton(
            onPressed: onPressed,
            child: const Text('OK'),
          ),
        ],
      );
    },
  );
}

// Alert for sign-up process, with customizable button text and action
void signUpAlert({
  required BuildContext context,
  required String title,
  required String desc,
  required String btnText,
  required VoidCallback onPressed,
}) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(title),
        content: Text(desc),
        actions: <Widget>[
          TextButton(
            onPressed: onPressed,
            child: Text(btnText),
          ),
        ],
      );
    },
  );
}

// Custom Alert with more detailed styling (optional)
void customAlert({
  required BuildContext context,
  required String title,
  required String desc,
  required String buttonText,
  required Color backgroundColor,
  required VoidCallback onPressed,
}) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: backgroundColor,
        title: Text(
          title,
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          desc,
          style: const TextStyle(color: Colors.white),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: onPressed,
            child: Text(
              buttonText,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      );
    },
  );
}
