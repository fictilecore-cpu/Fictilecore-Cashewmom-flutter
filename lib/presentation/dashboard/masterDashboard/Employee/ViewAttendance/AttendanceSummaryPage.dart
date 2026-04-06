import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'EmployeeAttendanceCalendarPage.dart';

class Employee {
  final int id;
  final String name;
  final int presentDays;
  final int partialPresent;
  final int completePresent;

  Employee({
    required this.id,
    required this.name,
    required this.presentDays,
    required this.partialPresent,
    required this.completePresent,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      name: json['name'],
      presentDays: json['presentDays'] ?? 0,
      partialPresent: json['partialpresent'] ?? 0,
      completePresent: json['compltePresent'] ?? 0,
    );
  }
}

class AttendanceSummaryPage extends StatefulWidget {
  final int tenantId;

  const AttendanceSummaryPage({super.key, required this.tenantId});

  @override
  State<AttendanceSummaryPage> createState() => _AttendanceSummaryPageState();
}

class _AttendanceSummaryPageState extends State<AttendanceSummaryPage> {
  // ✅ FIX for emulator
  static const String baseUrl = 'https://fictilecore.com';

  late Future<List<Employee>> _employeesFuture;

  @override
  void initState() {
    super.initState();
    _employeesFuture = fetchEmployees();
  }

  Future<List<Employee>> fetchEmployees() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/employees/tenant/${widget.tenantId}'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load employees');
    }

    final List data = jsonDecode(response.body);
    return data.map((e) => Employee.fromJson(e)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Summary')),
      body: FutureBuilder<List<Employee>>(
        future: _employeesFuture,
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final employees = snapshot.data!;
          if (employees.isEmpty) {
            return const Center(child: Text('No employees found'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: employees.length,
            itemBuilder: (_, index) {
              final emp = employees[index];

              return Card(
                elevation: 3,
                child: ListTile(
                  leading: const Icon(Icons.person, size: 30),
                  title: Text(
                    emp.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  // ✅ UPDATED SUBTITLE (FULL DETAILS)
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Present: ${emp.presentDays}'),
                      Text(
                        'Complete: ${emp.completePresent}',
                        style: const TextStyle(color: Colors.green),
                      ),
                      Text(
                        'Partial: ${emp.partialPresent}',
                        style: const TextStyle(color: Colors.orange),
                      ),
                    ],
                  ),

                  trailing: const Icon(Icons.calendar_month),

                  // ✅ PASS employeeId
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EmployeeAttendanceCalendarPage(   employeeId: emp.id,
        employeeName: emp.name,
                        
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}