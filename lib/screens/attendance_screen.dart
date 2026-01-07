import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login_screen.dart';
import 'records_screen.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime selectedDate = DateTime.now();

  List<Map<String, dynamic>> students = [];

  @override
  void initState() {
    super.initState();
    fetchStudents();
  }

  Future<void> fetchStudents() async {
    final snapshot =
    await FirebaseFirestore.instance.collection('students').get();

    setState(() {
      students = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          "id": doc.id,
          "name": data["name"],
          "absences": data["absences"],
          "attendanceByDate":
          Map<String, dynamic>.from(data["attendanceByDate"] ?? {}),
        };
      }).toList();
    });
  }

  bool isClassDay(DateTime date) {
    return date.weekday == DateTime.tuesday ||
        date.weekday == DateTime.thursday;
  }

  String get dateKey => selectedDate.toIso8601String().split("T")[0];

  bool getAttendance(Map<String, dynamic> student) {
    return student["attendanceByDate"][dateKey] ?? false;
  }

  void setAttendance(Map<String, dynamic> student, bool value) {
    student["attendanceByDate"][dateKey] = value;
  }

  /// ✅ ONLY CORRECT SAVE LOGIC
  Future<void> saveAttendance() async {
    if (!isClassDay(selectedDate)) return;

    final firestore = FirebaseFirestore.instance;

    for (var s in students) {
      final docRef = firestore.collection('students').doc(s["id"]);
      final bool present = getAttendance(s);

      if (!present) {
        // ABSENT → decrement in Firestore directly
        await docRef.update({
          "attendanceByDate.$dateKey": false,
          "absences": FieldValue.increment(-1),
        });
      } else {
        // PRESENT → only save attendance
        await docRef.update({
          "attendanceByDate.$dateKey": true,
        });
      }
    }

    await fetchStudents(); // reload correct values

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Attendance saved successfully")),
    );
  }

  void _forceLogout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        backgroundColor: Colors.blue[900],
        title: Text("Attendance", style: GoogleFonts.poppins()),
        leading: IconButton(
          icon: const Icon(Icons.logout),
          onPressed: _forceLogout,
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: TableCalendar(
              focusedDay: selectedDate,
              firstDay: DateTime(2024),
              lastDay: DateTime(2030),
              headerStyle: const HeaderStyle(formatButtonVisible: false),
              selectedDayPredicate: (day) =>
              day.year == selectedDate.year &&
                  day.month == selectedDate.month &&
                  day.day == selectedDate.day,
              onDaySelected: (selected, _) {
                setState(() {
                  selectedDate = selected;
                });
              },
            ),
          ),

          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, i) {
                final s = students[i];
                return Card(
                  margin:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(
                      s["name"],
                      style:
                      GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      "Remaining absences: ${s["absences"]}",
                      style: TextStyle(
                        color:
                        s["absences"] == 0 ? Colors.red : Colors.black,
                      ),
                    ),
                    trailing: Switch(
                      value: getAttendance(s),
                      onChanged: isClassDay(selectedDate)
                          ? (v) =>
                          setState(() => setAttendance(s, v))
                          : null,
                    ),
                  ),
                );
              },
              childCount: students.length,
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ElevatedButton(
                    onPressed:
                    isClassDay(selectedDate) ? saveAttendance : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[900],
                      padding:
                      const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text("SAVE ATTENDANCE"),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () async {
                      await fetchStudents();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              RecordsScreen(students: students),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueGrey,
                      padding:
                      const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text("VIEW RECORDS"),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
