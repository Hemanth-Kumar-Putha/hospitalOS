import 'package:flutter/material.dart';

class AdminAppointmentsPage extends StatelessWidget {
  const AdminAppointmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Appointment Control Center"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,

          child: DataTable(
            headingRowColor:
                MaterialStateProperty.all(
              const Color(0xFF1C2541),
            ),

            columns: const [

              DataColumn(
                label: Text("ID"),
              ),

              DataColumn(
                label: Text("Patient"),
              ),

              DataColumn(
                label: Text("Doctor"),
              ),

              DataColumn(
                label: Text("Time"),
              ),

              DataColumn(
                label: Text("Status"),
              ),

              DataColumn(
                label: Text("Notes"),
              ),
            ],

            rows: const [

              DataRow(
                cells: [
                  DataCell(Text("1")),
                  DataCell(Text("John Doe")),
                  DataCell(Text("Dr Grey")),
                  DataCell(Text("10:00 AM")),
                  DataCell(Text("Scheduled")),
                  DataCell(Text("Routine Checkup")),
                ],
              ),

              DataRow(
                cells: [
                  DataCell(Text("2")),
                  DataCell(Text("Sarah Smith")),
                  DataCell(Text("Dr Wilson")),
                  DataCell(Text("11:30 AM")),
                  DataCell(Text("Completed")),
                  DataCell(Text("Follow-up")),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}