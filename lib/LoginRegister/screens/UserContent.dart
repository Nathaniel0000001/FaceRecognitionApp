import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ViewAllUserScreen extends StatefulWidget {
  final String userEmail;

  const ViewAllUserScreen({super.key, required this.userEmail});
  static String id = 'view_alluser_screen';

  @override
  _ViewAllUserScreenState createState() => _ViewAllUserScreenState();
}

class _ViewAllUserScreenState extends State<ViewAllUserScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = true; // Track if data is being fetched
  Set<int> _selectedRows = {}; // Holds the selected row indexes
  List<Map<String, String>> _timeEntries =
      []; // Holds the time entries for the DataTable
  List<DocumentSnapshot> _timeEntriesSnapshots =
      []; // To hold Firestore snapshots for deletion

  // Fetching the data from Firestore
  Future<void> _fetchData(String userEmail) async {
    final timeFormatter = DateFormat.jm(); // Formatter for "10:40 PM"
    List<Map<String, String>> timeEntries = [];
    List<DocumentSnapshot> timeEntriesSnapshots = [];

    // Fetch Timein data from Firestore
    final timeinQuery = await _firestore
        .collection('Timein')
        .where('name', isEqualTo: userEmail)
        .orderBy('time', descending: true)
        .get();

    // Process Timein data
    for (var doc in timeinQuery.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final time = _parseTime(data['time']);
      final dateKey = time.split('T')[0]; // Extract date in yyyy-MM-dd

      timeEntries.add({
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
    if (_selectedRows.isEmpty) return; // Don't proceed if no rows are selected

    final selectedEntries = _selectedRows.toList();
    selectedEntries.sort((a, b) => b.compareTo(
        a)); // Sort in descending order to avoid index issues while deleting

    for (var index in selectedEntries) {
      if (index < 0 || index >= _timeEntries.length)
        continue; // Prevent invalid index access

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

  @override
  void initState() {
    super.initState();
    _fetchData(widget.userEmail); // Fetch data on screen load
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 44, 44, 44),
        appBar: AppBar(
          title: Text(widget.userEmail,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              )),
          centerTitle: true,
          backgroundColor: const Color.fromARGB(255, 0, 0, 0),
          foregroundColor: Colors.blue,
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
              )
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
                  )
                : SingleChildScrollView(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          DataTable(
                            columns: const [
                              DataColumn(
                                label: Text(
                                  'Date',
                                  style: TextStyle(
                                    color: Colors.lightBlueAccent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Time',
                                  style: TextStyle(
                                    color: Colors.lightBlueAccent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ],
                            rows: _timeEntries.map((entry) {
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
                                    Text(
                                      date,
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      timein,
                                      style: TextStyle(color: Colors.white),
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
