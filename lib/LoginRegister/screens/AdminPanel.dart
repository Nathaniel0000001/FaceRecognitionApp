import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:facetendy/LoginRegister/screens/AttendanceSelector.dart';
import 'package:facetendy/LoginRegister/screens/UserContent.dart';
import 'package:facetendy/LoginRegister/screens/welcome.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  static String id = 'admin_panel';

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  final _auth = FirebaseAuth.instance;

  // Method to delete a user from Firestore
  Future<void> deleteUser(String userId) async {
    try {
      // Delete all Timein records for the user
      final timeinQuerySnapshot = await FirebaseFirestore.instance
          .collection('Timein')
          .where('name',
              isEqualTo: userId) // Assuming 'name' stores the userId or email
          .get();

      for (var doc in timeinQuerySnapshot.docs) {
        await doc.reference.delete(); // Delete each Timein record
      }

      // Delete the user document from 'Registered_Faces'
      await FirebaseFirestore.instance
          .collection('Registered_Faces')
          .doc(userId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User deleted successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error deleting user')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return WillPopScope(
      onWillPop: () async {
        // Navigate to the Welcome screen when back button is pressed
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const WelcomeScreen()),
        );
        return false; // Prevent the default back button behavior
      },
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 61, 88, 112),
        appBar: AppBar(
          title: const Text(
            'Student List',
            style: TextStyle(
              color: Color.fromARGB(255, 255, 255, 255),
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.black,
          foregroundColor: Colors.blue,
          centerTitle: true,
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('Registered_Faces')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return const Center(child: Text('Error loading users'));
            }

            // Get the list of users
            var users = snapshot.data?.docs ?? [];

            if (users.isEmpty) {
              // Show placeholder text if no users
              return const Center(
                child: Text(
                  'No users available',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
              );
            }

            return ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, index) {
                var user = users[index];
                var email = user['name'];
                var userId = user.id; // Get the user document ID

                // Create a unique animation for each item
                return FadeInOutListTile(
                  index: index,
                  email: email,
                  userId: userId,
                  screenWidth: screenWidth,
                  onDelete: () => _showDeleteConfirmationDialog(userId),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // Show confirmation dialog before deleting
  void _showDeleteConfirmationDialog(String userId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: const Text('Are you sure you want to delete this user?'),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              // Close the dialog and don't delete
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Close the dialog and proceed with deletion
              Navigator.of(context).pop();
              // Call the delete function with animation
              _deleteAndAnimate(userId);
            },
            child: const Text('Yes'),
          ),
        ],
      ),
    );
  }

  // Trigger the delete and animation process
  void _deleteAndAnimate(String userId) {
    // You may need to pass the _controller from the FadeInOutListTile to do the animation.
    // However, a different approach may be required to trigger animations on the list
    // items during deletion.
    deleteUser(userId);
  }
}

class FadeInOutListTile extends StatefulWidget {
  final int index;
  final String email;
  final String userId;
  final double screenWidth;
  final VoidCallback onDelete;

  const FadeInOutListTile({
    super.key,
    required this.index,
    required this.email,
    required this.userId,
    required this.screenWidth,
    required this.onDelete,
  });

  @override
  _FadeInOutListTileState createState() => _FadeInOutListTileState();
}

class _FadeInOutListTileState extends State<FadeInOutListTile>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeInAnimation;
  late Animation<double> _fadeOutAnimation;
  bool _isDeleted = false;

  @override
  void initState() {
    super.initState();

    // Initialize the animation controller for the fade-in and fade-out effects
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeInAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    // For fade-out animation
    _fadeOutAnimation = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    // Trigger the fade-in animation
    Future.delayed(Duration(milliseconds: 100 * widget.index), () {
      _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _deleteAndAnimate() {
    // Start fade-out animation before deleting
    _controller.reverse().then((_) {
      // Once fade-out completes, delete the user from Firestore
      widget.onDelete();

      // Set the state to indicate deletion and rebuild the widget
      setState(() {
        _isDeleted = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return _isDeleted
        ? Container() // Return an empty container when the item is deleted
        : FadeTransition(
            opacity: _fadeInAnimation,
            child: GestureDetector(
              onTap: () {
                // Navigate to the ViewAllUserScreen with the selected email
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        Attendanceselector(userEmail: widget.email),
                  ),
                );
              },
              child: Card(
                elevation: 10,
                margin: const EdgeInsets.all(10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 0, 0, 0),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    margin: const EdgeInsets.only(right: 20.0),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: widget.screenWidth * 0.1,
                          backgroundColor:
                              const Color.fromARGB(255, 255, 255, 255),
                          foregroundColor: const Color.fromARGB(255, 0, 0, 0),
                          child: Text(
                            widget.email.isNotEmpty
                                ? widget.email[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 30,
                            ),
                          ),
                        ),
                        title: Text(
                          widget.email,
                          style: const TextStyle(
                            color: Color.fromARGB(255, 255, 255, 255),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: const Text(
                          'Tap to view attendance',
                          style: TextStyle(
                            color: Color.fromARGB(255, 136, 136, 136),
                            fontSize: 14,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_rounded,
                            size: 42,
                          ),
                          color: Colors.red,
                          onPressed:
                              widget.onDelete, // Show confirmation dialog
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
  }
}
