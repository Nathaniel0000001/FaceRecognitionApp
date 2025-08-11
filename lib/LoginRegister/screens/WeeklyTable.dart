import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WeeklyTable extends StatelessWidget {
  final Map<String, Map<String, String>> groupedData;

  const WeeklyTable({Key? key, required this.groupedData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dateColumns = _getAllDatesForLast7Days();

    // Ensure all the dates for the last 7 days are in groupedData
    for (final date in dateColumns) {
      if (!groupedData.containsKey(date)) {
        groupedData[date] = {
          'timein': '-',
          'timeout': '-'
        }; // Add missing dates with placeholders
      }
    }

    // Sort the date columns in ascending order
    dateColumns.sort((a, b) => a.compareTo(b));

    // Format date labels to show the day of the week (e.g., "Mon", "Tue")
    final formattedDateColumns = dateColumns.map((date) {
      final dateTime = DateFormat('yyyy-MM-dd').parse(date);
      return DateFormat('E')
          .format(dateTime); // Get the abbreviated day of the week
    }).toList();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal, // Allow horizontal scrolling
      child: SingleChildScrollView(
        // Allow vertical scrolling for the entire table
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            DataTable(
              columnSpacing: 8.0, // Reduce column spacing
              headingRowHeight: 30.0, // Reduce heading row height
              dataRowHeight: 35.0, // Reduce data row height
              horizontalMargin: 10.0, // Reduce horizontal margin
              columns: [
                DataColumn(
                    label: Text('',
                        style: TextStyle(
                            fontSize: 15,
                            color: const Color.fromARGB(255, 255, 255, 255)))),
                // Date columns with day labels
                ...formattedDateColumns.map((day) => DataColumn(
                    label: Text(day,
                        style: TextStyle(
                            fontSize: 15,
                            color: const Color.fromARGB(255, 255, 255, 255)))))
              ],
              rows: [
                // Timein Row
                DataRow(cells: [
                  DataCell(Text('',
                      style: TextStyle(
                          fontSize: 15,
                          color: const Color.fromARGB(255, 255, 255, 255)))),
                  ...dateColumns.map((date) {
                    final timein = groupedData[date]!['timein'] ?? '-';
                    return DataCell(Text(timein,
                        style: TextStyle(
                            fontSize: 13,
                            color: const Color.fromARGB(255, 62, 178, 255))));
                  }).toList(),
                ]),
                // Timeout Row
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper function to get all the dates for the last 7 days
  List<String> _getAllDatesForLast7Days() {
    final currentDate = DateTime.now();
    final sevenDaysAgo = currentDate.subtract(Duration(days: 4));

    final dateColumns = List.generate(5, (index) {
      final date = sevenDaysAgo.add(Duration(days: index));
      return DateFormat('yyyy-MM-dd').format(date);
    });

    return dateColumns;
  }
}
