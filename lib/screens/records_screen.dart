import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';

class RecordsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> students;
  const RecordsScreen({super.key, required this.students});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  DateTime selectedDate = DateTime.now();

  String get dateKey => selectedDate.toIso8601String().split("T")[0];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Attendance Records",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          /// 📅 CALENDAR (ADDED)
          TableCalendar(
            focusedDay: selectedDate,
            firstDay: DateTime(2024),
            lastDay: DateTime(2030),
            headerStyle: const HeaderStyle(formatButtonVisible: false),
            selectedDayPredicate: (day) =>
            day.year == selectedDate.year &&
                day.month == selectedDate.month &&
                day.day == selectedDate.day,
            onDaySelected: (selected, _) {
              setState(() => selectedDate = selected);
            },
          ),

          /// 📋 RECORDS LIST
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: widget.students.length,
              itemBuilder: (context, index) {
                final student = widget.students[index];
                final attendance =
                student["attendanceByDate"] as Map<String, dynamic>;

                final statusForDay = attendance[dateKey];

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    title: Text(
                      student["name"],
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Remaining absences: ${student["absences"]}",
                        ),
                        const SizedBox(height: 6),

                        /// 🔹 STATUS FOR SELECTED DATE
                        if (statusForDay != null)
                          Chip(
                            label: Text(
                              "$dateKey: ${statusForDay ? 'Present' : 'Absent'}",
                            ),
                            backgroundColor: statusForDay
                                ? Colors.green[200]
                                : Colors.red[200],
                          )
                        else
                          Chip(
                            label: Text("$dateKey: No record"),
                            backgroundColor: Colors.grey[300],
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
