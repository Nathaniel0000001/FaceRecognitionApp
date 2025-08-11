import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ViewAllScreen extends StatefulWidget {
  const ViewAllScreen({super.key});
  static String id = 'view_alluser_screen';

  @override
  _ViewAllScreenState createState() => _ViewAllScreenState();
}

class _ViewAllScreenState extends State<ViewAllScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = true; // Track if data is being fetched
  Set<int> _selectedRows = {};
  List<Map<String, String>> _timeEntries =
      []; // Holds the time entries for the DataTable
  List<DocumentSnapshot> _timeEntriesSnapshots =
      []; // To hold Firestore snapshots for deletion

  Future<void> _fetchData() async {
    final timeFormatter = DateFormat.jm(); // Formatter for "10:40 PM"
    List<Map<String, String>> timeEntries = [];
    List<DocumentSnapshot> timeEntriesSnapshots = [];

    // Fetch all Timein data
    final timeinQuery = await _firestore
        .collection('Timein')
        .orderBy('time', descending: true)
        .get();

    // Process Timein data
    for (var doc in timeinQuery.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final time = _parseTime(data['time']);
      final dateKey = time.split('T')[0]; // Extract date in yyyy-MM-dd
      final userName =
          data['name'] ?? 'Unknown'; // Assuming 'name' is a field in the data

      timeEntries.add({
        'name': userName,
        'date': dateKey,
        'time': timeFormatter.format(DateTime.parse(time)),
      });

      timeEntriesSnapshots.add(doc); // Store the snapshot for deletion
    }

    setState(() {
      _timeEntries = timeEntries; // Update state with fetched entries
      _timeEntriesSnapshots =
          timeEntriesSnapshots; // Update with snapshots for deletion
      _isLoading = false; // Data has been loaded
    });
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
          // Confirm on back press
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

  // Delete selected rows
  void _deleteSelectedRows() {
    if (_selectedRows.isEmpty) return;

    final selectedEntries = _selectedRows.toList();
    selectedEntries.sort((a, b) => b.compareTo(a)); // Sort descending

    for (var index in selectedEntries) {
      if (index < 0 || index >= _timeEntries.length) continue;

      final docSnapshot = _timeEntriesSnapshots[index];
      final docId = docSnapshot.id; // Get document ID for deletion

      print("Attempting to delete document with ID: $docId");

      // Delete from Firestore
      _deleteFromFirestore(docId);

      // Remove from local data
      setState(() {
        _timeEntries.removeAt(index);
        _timeEntriesSnapshots.removeAt(index);
      });
    }

    setState(() {
      _selectedRows.clear(); // Clear the selected rows after deletion
    });
  }

  // Delete a specific entry from Firestore by its document ID
  Future<void> _deleteFromFirestore(String docId) async {
    try {
      print("Deleting document: $docId");
      await _firestore.collection('Timein').doc(docId).delete();
      print("Document with ID: $docId deleted successfully.");
    } catch (e) {
      print('Error deleting record: $e');
    }
  }

  // Show dialog with the full name when tapped
  void _showFullNameDialog(String name) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Full Name'),
          content: Text(name),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _fetchData(); // Fetch data on screen load
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 44, 44, 44),
        appBar: AppBar(
          title: Text('All Attendance log',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              )),
          centerTitle: true,
          foregroundColor: Colors.blue,
          backgroundColor: const Color.fromARGB(255, 0, 0, 0),
          actions: [
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: _selectedRows.isNotEmpty ? _deleteSelectedRows : null,
            ),
          ],
        ),
        body: _isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Loading logs...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ) // Show loading indicator when fetching data
            : _timeEntries.isEmpty
                ? Center(
                    child: Text(
                      'No logs available',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ) // Show placeholder message if no entries
                : SingleChildScrollView(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          DataTable(
                            columns: [
                              DataColumn(
                                label: Container(
                                  child: Text(
                                    'Name',
                                    style: TextStyle(
                                      color: Colors.lightBlueAccent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                              DataColumn(
                                label: Container(
                                  width: 70, // Adjust width for 'Date'
                                  child: Text(
                                    'Date',
                                    style: TextStyle(
                                      color: Colors.lightBlueAccent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                              DataColumn(
                                label: Container(
                                  width: 70, // Adjust width for 'Time In'
                                  child: Text(
                                    'Time In',
                                    style: TextStyle(
                                      color: Colors.lightBlueAccent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            rows: _timeEntries.map((entry) {
                              final name = entry['name']!;
                              final date = entry['date']!;
                              final timein = entry['time']!;

                              final index = _timeEntries.indexOf(entry);

                              return DataRow(
                                selected: _selectedRows.contains(index),
                                onSelectChanged: (selected) {
                                  setState(() {
                                    if (selected!) {
                                      _selectedRows.add(index);
                                    } else {
                                      _selectedRows.remove(index);
                                    }
                                  });
                                },
                                cells: [
                                  DataCell(
                                    GestureDetector(
                                      onTap: () => _showFullNameDialog(name),
                                      child: Text(
                                        name,
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Container(
                                      width: 80,
                                      child: Text(
                                        date,
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Container(
                                      width: 60,
                                      child: Text(
                                        timein,
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                            border: TableBorder(
                              horizontalInside: BorderSide(
                                color: const Color.fromARGB(255, 255, 244, 244),
                                width: 1.0,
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
