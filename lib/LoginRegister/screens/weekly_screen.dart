import 'package:facetendy/LoginRegister/screens/WeeklyTable.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
// Import the WeeklyTable component

class WeeklyScreen extends StatefulWidget {
  const WeeklyScreen({super.key});
  static String id = 'weekly_screen';

  @override
  _WeeklyScreenState createState() => _WeeklyScreenState();
}

class _WeeklyScreenState extends State<WeeklyScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, Map<String, String>>> _fetchData(String userEmail) async {
    final Map<String, Map<String, String>> groupedData = {};
    final timeFormatter = DateFormat.jm(); // Formatter for "10:40 PM"

    // Get current date and the date 7 days ago
    final currentDate = DateTime.now();
    final sevenDaysAgo = currentDate.subtract(Duration(days: 7));

    // Convert the current date and 7 days ago to yyyy-MM-dd format for comparison
    final currentDateString = DateFormat('yyyy-MM-dd').format(currentDate);
    final sevenDaysAgoString = DateFormat('yyyy-MM-dd').format(sevenDaysAgo);

    // Fetch Timein data
    final timeinQuery = await _firestore
        .collection('Timein')
        .where('name', isEqualTo: userEmail)
        .orderBy('time', descending: true)
        .get();

    // Fetch Timeout data
    final timeoutQuery = await _firestore
        .collection('Timeout')
        .where('name', isEqualTo: userEmail)
        .orderBy('time', descending: true)
        .get();

    // Group Timein data by date and filter for the last 7 days
    for (var doc in timeinQuery.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final time = _parseTime(data['time']);
      final dateKey = time.split('T')[0]; // Extract date in yyyy-MM-dd

      if (_isDateWithinLast7Days(
          dateKey, sevenDaysAgoString, currentDateString)) {
        groupedData[dateKey] ??= {'timein': '-', 'timeout': '-'};
        groupedData[dateKey]!['timein'] =
            timeFormatter.format(DateTime.parse(time)); // Format time
      }
    }

    // Group Timeout data by date and filter for the last 7 days
    for (var doc in timeoutQuery.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final time = _parseTime(data['time']);
      final dateKey = time.split('T')[0]; // Extract date in yyyy-MM-dd

      if (_isDateWithinLast7Days(
          dateKey, sevenDaysAgoString, currentDateString)) {
        groupedData[dateKey] ??= {'timein': '-', 'timeout': '-'};
        groupedData[dateKey]!['timeout'] =
            timeFormatter.format(DateTime.parse(time)); // Format time
      }
    }

    return groupedData;
  }

  // Helper function to check if the date is within the last 7 days
  bool _isDateWithinLast7Days(
      String dateKey, String sevenDaysAgo, String currentDate) {
    return dateKey.compareTo(sevenDaysAgo) >= 0 &&
        dateKey.compareTo(currentDate) <= 0;
  }

  String _parseTime(dynamic timeField) {
    if (timeField is Timestamp) {
      return timeField.toDate().toIso8601String();
    } else if (timeField is String) {
      try {
        return DateTime.parse(timeField).toIso8601String();
      } catch (_) {
        return '-';
      }
    }
    return '-';
  }

  Future<bool> _onWillPop() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Are you sure?'),
            content: Text('Do you want to leave this screen?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('No'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text('Yes'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Weekly Timein and Timeout Data'),
        ),
        body: FutureBuilder<User?>(
          future: Future.value(_auth.currentUser),
          builder: (context, authSnapshot) {
            if (authSnapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }

            if (!authSnapshot.hasData || authSnapshot.data == null) {
              return Center(
                child: Text('No user is logged in. Please log in first.'),
              );
            }

            final userEmail = authSnapshot.data!.email;

            return FutureBuilder<Map<String, Map<String, String>>>(
              future: _fetchData(userEmail!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }

                final groupedData = snapshot.data!;
                if (groupedData.isEmpty) {
                  return Center(
                    child: Text('No records found for Timein or Timeout.'),
                  );
                }

                // Pass the grouped data to the WeeklyTable widget
                return WeeklyTable(groupedData: groupedData);
              },
            );
          },
        ),
      ),
    );
  }
}
