import 'package:facetendy/LoginRegister/screens/AdminPanel.dart';
import 'package:facetendy/LoginRegister/screens/UserContent.dart';
import 'package:facetendy/LoginRegister/screens/WeeklyTable.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class Attendanceselector extends StatefulWidget {
  final String userEmail;

  const Attendanceselector({super.key, required this.userEmail});

  static String id = 'attendance_screen';

  @override
  _AttendanceselectorState createState() => _AttendanceselectorState();
}

class _AttendanceselectorState extends State<Attendanceselector> {
  final _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? user;
  String? username;
  String? userEmail;
  String? userTime;
  String? userTime2;
  int _timeinCount = 0;
  bool _isLoading = true;
  @override
  void initState() {
    super.initState();
    fetchTimeinData();
    _loadData();
  }

  Future<int> _fetchTimeinCount(String userEmail) async {
    try {
      // Query the Timein collection for the given user email
      final timeinQuery = await _firestore
          .collection('Timein')
          .where('name', isEqualTo: widget.userEmail)
          .get();

      // Return the count of the documents for the user
      return timeinQuery.docs.length;
    } catch (e) {
      print("Error fetching Timein count: $e");
      return 0; // Return 0 in case of an error
    }
  }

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
        .where('name', isEqualTo: widget.userEmail)
        .orderBy('time', descending: true) // Order by time descending
        .get();

    // Filter and group by date for the last 7 days
    final Map<String, DateTime> latestTimeins = {};

    for (var doc in timeinQuery.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final time = _parseTime(data['time']);
      final dateKey = time.split('T')[0]; // Extract date in yyyy-MM-dd

      if (_isDateWithinLast7Days(
          dateKey, sevenDaysAgoString, currentDateString)) {
        final parsedTime = DateTime.parse(time);
        // Keep the latest Timein for each date
        if (latestTimeins[dateKey] == null ||
            parsedTime.isAfter(latestTimeins[dateKey]!)) {
          latestTimeins[dateKey] = parsedTime;
        }
      }
    }

    // Format the results
    latestTimeins.forEach((dateKey, latestTime) {
      groupedData[dateKey] = {
        'timein': timeFormatter.format(latestTime), // Format the latest timein
      };
    });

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

  Future<void> _fetchUserDataFromCollection(
      String collectionName, Function(String) updateState) async {
    final String cleanUserEmail = widget.userEmail;

    setState(() {
      userEmail = cleanUserEmail;
    });

    try {
      // Fetch the latest document for the user, ordered by 'time' field
      final QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection(collectionName)
          .where('name', isEqualTo: cleanUserEmail) // Filter by userEmail
          .orderBy('time',
              descending: true) // Sort by 'time' in descending order
          .limit(1) // Only get the most recent document
          .get();

      if (snapshot.docs.isNotEmpty) {
        // Fetch the first document (the most recent)
        final doc = snapshot.docs.first;
        final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        final DateTime? timestamp = _parseTimestamp(data['time']);

        if (timestamp != null) {
          // Format the timestamp as a readable string
          final formattedTime = _formatTimestamp(timestamp);
          updateState(formattedTime); // Update UI with the latest time
        }
      } else {
        // If no document found for the user
        updateState('No records found');
      }
    } catch (e) {
      print("Error fetching data: $e");
      updateState('Error fetching data');
    }
  }

  DateTime? _parseTimestamp(dynamic timestamp) {
    if (timestamp is String) {
      try {
        return DateTime.parse(timestamp);
      } catch (_) {
        return null;
      }
    } else if (timestamp is Timestamp) {
      return timestamp.toDate(); // Convert Firestore Timestamp to DateTime
    }
    return null;
  }

  String _formatTimestamp(DateTime timestamp) {
    final DateFormat formatter = DateFormat('MMM dd, yyyy, hh:mm a');
    return formatter
        .format(timestamp); // Format the DateTime to a readable string
  }

  void fetchTimeinData() {
    _fetchUserDataFromCollection('Timein', (time) {
      setState(() {
        userTime = time; // Update UI with the fetched time
      });
    });
  }

  void _loadData() async {
    int count = await _fetchTimeinCount(widget.userEmail);
    setState(() {
      _timeinCount = count;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
        body: WillPopScope(
            onWillPop: () async {
              // Navigate to the Welcome Screen
              Navigator.pushReplacementNamed(context, AdminPanel.id);
              return false; // Prevent the default back action
            },
            child: Stack(children: [
              // Background Image
              Positioned.fill(
                child: Image.asset(
                  'assets/images/bg.jpg', // Replace with your image path
                  fit: BoxFit
                      .cover, // Ensures the image covers the entire screen
                ),
              ),

              Center(
                child: Container(
                  width: screenWidth * 0.93,
                  height: screenHeight *
                      0.9, // Adjust height as a percentage of screen height
                  margin: const EdgeInsets.symmetric(
                      horizontal: 10.0, vertical: 10.0),
                  padding: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 255, 255, 255)
                        .withOpacity(0.2),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: const Color.fromARGB(255, 180, 180, 180)
                            .withOpacity(0.6),
                        spreadRadius: 5,
                        blurRadius: 7,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),

                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Container(
                        margin: EdgeInsets.symmetric(
                            horizontal: screenWidth *
                                0.01), // Horizontal margin for responsiveness
                        decoration: BoxDecoration(
                          color: Color.fromARGB(255, 255, 255,
                              255), // Background color for the container
                          borderRadius:
                              BorderRadius.circular(15), // Rounded corners
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(
                                  0.1), // Light shadow for some depth
                              spreadRadius: 2,
                              blurRadius: 5,
                              offset: Offset(0, 3), // Shadow offset
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Welcome Row with Avatar and User Information
                            Container(
                              margin: EdgeInsets.only(
                                  top: screenWidth * 0.03,
                                  left: screenWidth * 0.03,
                                  right: screenWidth *
                                      0.03), // Adjust margin for responsiveness
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 30),
                                  CircleAvatar(
                                    radius: screenWidth *
                                        0.1, // Adjust radius based on screen size
                                    backgroundColor:
                                        const Color.fromARGB(255, 0, 0, 0),
                                    child: Text(
                                      widget.userEmail != null
                                          ? widget.userEmail![0].toUpperCase()
                                          : '?',
                                      style: TextStyle(
                                        fontSize: screenWidth *
                                            0.1, // Dynamically adjust font size
                                        fontWeight: FontWeight.bold,
                                        color: const Color.fromARGB(
                                            255, 255, 255, 255),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: screenWidth * 0.05),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 15),
                                      Text(
                                        'Attendance log',
                                        style: TextStyle(
                                          fontSize: screenWidth * 0.05,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        userEmail != null
                                            ? '$userEmail'
                                            : 'No user is logged in',
                                        style: TextStyle(
                                          fontSize: screenWidth * 0.04,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black87,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 10),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // Container for Action Buttons
                            Container(
                              margin: EdgeInsets.only(top: 10.0),
                              padding: EdgeInsets.all(screenWidth * 0.06),
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(255, 8, 8,
                                    8), // Background color for Time In section
                                borderRadius: BorderRadius.circular(
                                    12), // Rounded corners
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(width: 1.5),
                                  Column(children: [
                                    _isLoading
                                        ? CircularProgressIndicator() // Show loading indicator while fetching data
                                        : Text(
                                            'Number of Attendance: $_timeinCount',
                                            style: TextStyle(
                                                fontSize: 20,
                                                color: const Color.fromARGB(
                                                    255, 62, 178, 255)),
                                          ),
                                  ]),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Time In Label and Timestamp
                          Container(
                            padding: EdgeInsets.symmetric(
                                vertical: 12.0,
                                horizontal:
                                    0), // Add padding inside the container
                            margin: EdgeInsets.only(
                                top:
                                    20.0), // Margin for spacing between sections
                            decoration: BoxDecoration(
                              color: Color.fromARGB(255, 255, 255,
                                  255), // Light background color for Time In
                              borderRadius: BorderRadius.only(
                                // Only round top corners
                                topLeft: Radius.circular(12),
                                topRight: Radius.circular(12),
                                bottomLeft:
                                    Radius.zero, // No radius for bottom corners
                                bottomRight: Radius.zero,
                              ), //  Rounded corners
                            ),
                            child: Column(
                              children: [
                                SizedBox(
                                    height: 8), // Space between label and time
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Most Recent', // Label for Time In
                                      style: TextStyle(
                                        fontSize: screenWidth * 0.06,
                                        fontWeight: FontWeight.bold,
                                        color: const Color.fromARGB(255, 14, 14,
                                            14), // Darker color for the label
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    Icon(
                                      Icons.history, // Clock icon for Timeout
                                      color: const Color.fromARGB(255, 0, 0,
                                          0), // Icon color matching the label
                                      size: screenWidth *
                                          0.06, // Dynamic icon size
                                    ),
                                    SizedBox(
                                        width:
                                            8), // Space between icon and time
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Timeout Label and Timestamp
                          Container(
                            padding: EdgeInsets.symmetric(
                                vertical: 12.0, horizontal: 0), // Add padding
                            margin: EdgeInsets.only(
                                bottom:
                                    20.0), // Margin for spacing between sections
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(255, 0, 0,
                                  0), // Light background color for Timeout
                              borderRadius: BorderRadius.only(
                                // Only round top corners
                                topLeft: Radius.zero,
                                topRight: Radius.zero,
                                bottomLeft: Radius.circular(
                                    12), // No radius for bottom corners
                                bottomRight: Radius.circular(12),
                              ), // Same rounded corners as Time In
                            ),
                            child: Column(
                              children: [
                                SizedBox(
                                    height: 18), // Space between label and time
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons
                                          .access_time, // Clock icon for Timeout
                                      color: const Color.fromARGB(255, 255, 66,
                                          66), // Icon color matching the label
                                      size: screenWidth *
                                          0.06, // Dynamic icon size
                                    ),
                                    SizedBox(
                                        width:
                                            8), // Space between icon and time
                                    Text(
                                      userTime ??
                                          'Fetching time...', // Display the time or a placeholder
                                      style: TextStyle(
                                        fontSize: screenWidth * 0.05,
                                        fontWeight: FontWeight.w500,
                                        color: const Color.fromARGB(255, 62,
                                            178, 255), // Color for time
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                                SizedBox(height: 18),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Add space between buttons
                      Column(
                        children: [
                          Container(
                            // First Container
                            padding: const EdgeInsets.only(top: 10.0),
                            constraints: BoxConstraints(
                              minHeight: 100.0, // Minimum height
                              minWidth: screenWidth -
                                  30, // Minimum width takes full available width
                            ),
                            decoration: BoxDecoration(
                              color: Color.fromARGB(
                                  255, 255, 255, 255), // Light grey background

                              borderRadius: BorderRadius.circular(10.0),
                            ),

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment
                                  .start, // Align title to the start
                              children: [
                                const Center(
                                  child: Text(
                                    "Latest Log for last 5 Days",
                                    style: TextStyle(
                                      fontSize: 18.0,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                    height:
                                        10), // Space between title and inner container
                                Center(
                                  child: Container(
                                    // Second Container

                                    constraints: BoxConstraints(
                                      minHeight: 100.0, // Minimum height
                                      minWidth: screenWidth -
                                          30, // Minimum width takes full available width
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color.fromARGB(255, 0, 0, 0),
                                      borderRadius: BorderRadius.circular(10.0),
                                    ),
                                    child: Center(
                                      child: FutureBuilder<User?>(
                                        future: Future.value(_auth.currentUser),
                                        builder: (context, authSnapshot) {
                                          if (authSnapshot.connectionState ==
                                              ConnectionState.waiting) {
                                            return const Center(
                                                child:
                                                    CircularProgressIndicator());
                                          }

                                          if (!authSnapshot.hasData ||
                                              authSnapshot.data == null) {
                                            return const Center(
                                              child: Text(
                                                  'No user is logged in. Please log in first.'),
                                            );
                                          }

                                          final userEmail =
                                              authSnapshot.data!.email;

                                          return FutureBuilder<
                                              Map<String, Map<String, String>>>(
                                            future: _fetchData(userEmail!),
                                            builder: (context, snapshot) {
                                              if (snapshot.connectionState ==
                                                  ConnectionState.waiting) {
                                                return const Center(
                                                    child:
                                                        CircularProgressIndicator());
                                              }

                                              if (snapshot.hasError) {
                                                return Center(
                                                  child: Text(
                                                      'Error: ${snapshot.error}'),
                                                );
                                              }

                                              final groupedData =
                                                  snapshot.data!;
                                              if (groupedData.isEmpty) {
                                                return const Center(
                                                  child: Text(
                                                    'No Attendance for the last 5 days',
                                                    style: TextStyle(
                                                        color: Colors.amber),
                                                  ),
                                                );
                                              }

                                              // Pass the grouped data to the WeeklyTable widget
                                              return WeeklyTable(
                                                  groupedData: groupedData);
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ),

                                // Inner container with FutureBuilder
                              ],
                            ),
                          ),
                        ],
                      ),
                      Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical:
                                  20.0), // Add some space around the button
                          child: Column(
                            children: [
                              Card(
                                elevation: 5, // Card elevation (shadow)
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      10), // Rounded corners
                                ),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              ViewAllUserScreen(
                                                userEmail: widget.userEmail,
                                              )),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(
                                      10), // Match the Card's rounded corners
                                  child: Container(
                                    width: screenWidth - 30,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.blue, // Blue background color
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: const [
                                        Icon(
                                          Icons.calendar_month_outlined,
                                          size: 30,
                                          color:
                                              Colors.white, // White icon color
                                        ), // Icon
                                        SizedBox(
                                            width:
                                                8), // Spacing between icon and text
                                        Text(
                                          "View All Attendance",
                                          style: TextStyle(
                                            fontSize: 20,
                                            color: Colors
                                                .white, // White text color
                                          ),
                                        ), // Text
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )),
                    ],
                  ),
                ),
              ),
            ])));
  }
}
