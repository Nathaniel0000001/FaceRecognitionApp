import 'package:facetendy/Face_Recognition/HomeScreen111.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:facetendy/LoginRegister/components/components.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  static String id = 'welcome_screen';

  @override
  _WelcomeScreenState createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? user;
  String? username;
  String? userEmail;
  String? userTime;
  String? userTime2;
  int totalRegisteredFaces = 0; // Variable to store the total count

  @override
  void initState() {
    super.initState();
    fetchTimeinData();
    fetchTimeoutData();
    fetchRegisteredFacesCount();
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

  Future<void> fetchRegisteredFacesCount() async {
    try {
      final querySnapshot =
          await _firestore.collection('Registered_Faces').get();
      print('Query snapshot size: ${querySnapshot.size}'); // Log to debug
      setState(() {
        totalRegisteredFaces = querySnapshot.size;
      });
    } catch (e) {
      print("Error fetching registered faces count: $e");
    }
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
    // Get the current user
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null)
      return; // Ensure user and email are not null

    // Safe access to email
    final String cleanUserEmail = user.email!.trim().toLowerCase();

    setState(() {
      userEmail = cleanUserEmail;
      username = cleanUserEmail.split('@').first;
    });

    // Normalize today's date to compare
    final DateTime today = DateTime.now();
    final DateTime todayStart = DateTime(today.year, today.month, today.day);

    try {
      // Fetch documents from Firestore
      final QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection(collectionName)
          .where('name', isEqualTo: cleanUserEmail)
          .get();

      if (snapshot.docs.isNotEmpty) {
        for (final doc in snapshot.docs) {
          final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          final DateTime? timestamp = _parseTimestamp(data['time']);

          if (timestamp != null) {
            final DateTime recordDate =
                DateTime(timestamp.year, timestamp.month, timestamp.day);
            if (recordDate == todayStart) {
              final formattedTime = _formatTimestamp(timestamp);
              updateState(formattedTime); // Update UI
              return;
            }
          }
        }
      }

      // If no valid data is found
      updateState('not yet');
    } catch (e) {
      print("Error fetching data: $e");
      updateState('Invalid timestamp format');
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
      return timestamp.toDate();
    }
    return null;
  }

  String _formatTimestamp(DateTime timestamp) {
    final DateFormat formatter = DateFormat('MMM dd, yyyy, hh:mm a');
    return formatter.format(timestamp);
  }

  void fetchTimeinData() {
    _fetchUserDataFromCollection('Timein', (time) {
      setState(() {
        userTime = time;
      });
    });
  }

  void fetchTimeoutData() {
    _fetchUserDataFromCollection('Timeout', (time) {
      setState(() {
        userTime2 = time;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: WillPopScope(
        onWillPop: () async {
          // Show confirmation dialog before logging out
          bool? shouldLogout = await showDialog<bool>(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text('Are you sure you want to log out?'),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(false); // User cancels
                    },
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(true); // User confirms logout
                    },
                    child: const Text('Logout'),
                  ),
                ],
              );
            },
          );

          // If the user confirmed logout, sign out and navigate to home screen
          if (shouldLogout == true) {
            FirebaseAuth.instance.signOut();
            Navigator.pushReplacementNamed(context, HomeScreen.id);
          }

          // Returning false prevents the default pop action (e.g., exiting the screen)
          return false;
        },
        child: Stack(children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg.jpg', // Replace with your image path
              fit: BoxFit.cover, // Ensures the image covers the entire screen
            ),
          ),

          Center(
            child: Container(
              width: screenWidth * 0.93,
              height: screenHeight *
                  0.9, // Adjust height as a percentage of screen height
              margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8),
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                color:
                    const Color.fromARGB(255, 255, 255, 255).withOpacity(0.2),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.6),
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
                      color: const Color.fromARGB(255, 255, 255,
                          255), // Background color for the container
                      borderRadius:
                          BorderRadius.circular(15), // Rounded corners
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey
                              .withOpacity(0.1), // Light shadow for some depth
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
                                  username != null
                                      ? username![0].toUpperCase()
                                      : '?',
                                  style: TextStyle(
                                    fontSize: screenWidth *
                                        0.1, // Dynamically adjust font size
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              SizedBox(width: screenWidth * 0.05),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 15),
                                  Text(
                                    'Welcome User!',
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
                                      fontSize: screenWidth * 0.03,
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
                            borderRadius:
                                BorderRadius.circular(12), // Rounded corners
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment
                                .center, // Center the entire row
                            crossAxisAlignment: CrossAxisAlignment
                                .center, // Align all columns vertically
                            children: [
                              const SizedBox(width: 1.5),

                              // Column for "Take Attendance" label and buttons (Register, Camera, Image)
                              Column(
                                children: [
                                  Text(
                                    'Take Attendance',
                                    style: TextStyle(
                                      fontSize: screenWidth *
                                          0.04, // Adjust font size based on screen width
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(
                                      height:
                                          10), // Space between label and buttons

                                  // Row for the three buttons: Register, Camera, Image
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Column(
                                        children: [
                                          ElevatedButton(
                                            onPressed: () {
                                              Navigator.pushReplacementNamed(
                                                  context, 'reg_screen');
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  const Color.fromARGB(
                                                      255, 87, 154, 255),
                                              padding: const EdgeInsets.all(15),
                                              shape: const CircleBorder(),
                                            ),
                                            child: const Icon(
                                              Icons.person_add,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            'Register',
                                            style: TextStyle(
                                              fontSize: screenWidth * 0.03,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                          width:
                                              1), // Space between the buttons
                                      Column(
                                        children: [
                                          ElevatedButton(
                                            onPressed: () {
                                              Navigator.pushReplacementNamed(
                                                  context, 'recognize_facecam');
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  const Color.fromARGB(
                                                      255, 87, 154, 255),
                                              padding: const EdgeInsets.all(15),
                                              shape: const CircleBorder(),
                                            ),
                                            child: const Icon(
                                              Icons.camera,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            'Camera',
                                            style: TextStyle(
                                              fontSize: screenWidth * 0.03,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                          width:
                                              1), // Space between the buttons
                                      Column(
                                        children: [
                                          ElevatedButton(
                                            onPressed: () {
                                              Navigator.pushReplacementNamed(
                                                  context, 'recognize_face');
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  const Color.fromARGB(
                                                      255, 87, 154, 255),
                                              padding: const EdgeInsets.all(15),
                                              shape: const CircleBorder(),
                                            ),
                                            child: const Icon(
                                              Icons.image,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            'Image',
                                            style: TextStyle(
                                              fontSize: screenWidth * 0.03,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              const SizedBox(width: 1),

                              // Column for Logout button
                              Column(
                                children: [
                                  Text(
                                    '',
                                    style: TextStyle(
                                      fontSize: screenWidth *
                                          0.058, // Adjust font size based on screen width
                                      color: Colors.white,
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      // Show confirmation dialog before logging out
                                      showDialog(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return AlertDialog(
                                            title: const Text(
                                                'Are you sure you want to log out?'),
                                            actions: [
                                              TextButton(
                                                onPressed: () {
                                                  // If the user cancels, just close the dialog
                                                  Navigator.of(context).pop();
                                                },
                                                child: const Text('Cancel'),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  // If the user confirms, log out and navigate to home screen
                                                  FirebaseAuth.instance
                                                      .signOut();
                                                  Navigator
                                                      .pushReplacementNamed(
                                                          context,
                                                          'home_screen');
                                                },
                                                child: const Text('Logout'),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color.fromARGB(
                                          255, 255, 87, 87),
                                      padding: const EdgeInsets.all(15),
                                      shape: const CircleBorder(),
                                    ),
                                    child: const Icon(
                                      Icons.logout,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    'Logout',
                                    style: TextStyle(
                                      fontSize: screenWidth *
                                          0.03, // Adjust font size based on screen width
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 1.5),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 10),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 0, 0, 0),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          spreadRadius: 5,
                          blurRadius: 7,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Total Registered",
                          style: TextStyle(
                            fontSize: screenWidth * 0.05,
                            fontWeight: FontWeight.bold,
                            color: const Color.fromARGB(255, 255, 255, 255),
                          ),
                        ),
                        Row(
                          children: [
                            Icon(
                              Icons.line_axis,
                              color: const Color.fromARGB(255, 65, 195, 255),
                            ),
                            Text(
                              "$totalRegisteredFaces",
                              style: TextStyle(
                                fontSize: screenWidth * 0.06,
                                fontWeight: FontWeight.bold,
                                color: const Color.fromARGB(255, 65, 195, 255),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(
                        vertical: 5), // Adjust margins as needed
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 255, 255,
                          255), // Background color for the outer container
                      borderRadius:
                          BorderRadius.circular(15), // Rounded corners
                    ),
                    child: Column(
                      children: [
                        // Title in the first container
                        Padding(
                          padding: const EdgeInsets.only(top: 12.0),
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize
                                  .min, // Ensures the Row takes minimal width
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.all_inbox,
                                  color: Colors.black,
                                ),
                                const SizedBox(
                                    width:
                                        8), // Add some spacing between the icon and text
                                Text(
                                  "View Attendance Log",
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.05,
                                    fontWeight: FontWeight.bold,
                                    color: const Color.fromARGB(255, 0, 0, 0),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Second container with tappable cards
                        Container(
                          margin: const EdgeInsets.only(top: 10.0),
                          padding: const EdgeInsets.all(12.0),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 3, 3,
                                3), // Background color for the inner container
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // The tappable cards
                              TappableCard(screenWidth: screenWidth),
                              const SizedBox(height: 10), // Space between cards
                              TappableCard2(screenWidth: screenWidth),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
