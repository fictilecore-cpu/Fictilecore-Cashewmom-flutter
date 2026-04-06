import 'dart:convert';
import 'package:cashewmom/state/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;

class EmployeeListPage extends StatefulWidget {
  const EmployeeListPage({super.key});

  @override
  _EmployeeListPageState createState() => _EmployeeListPageState();
}

class _EmployeeListPageState extends State<EmployeeListPage> {
  late Future<List<Map<String, dynamic>>> employeesFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final tenantId = authProvider.tenantId;

    employeesFuture = fetchEmployees(tenantId);
  }

  Future<List<Map<String, dynamic>>> fetchEmployees(int? tenantId) async {
    if (tenantId == null) {
      throw Exception("Tenant ID is null. User might not be logged in.");
    }

    final url = Uri.parse(
        'https://fictilecore.com/api/employees/getall/tenant/$tenantId');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load employees');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Employee List')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: employeesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No employees found.'));
          }

          final employees = snapshot.data!;

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Name')),
                DataColumn(label: Text('Designation')),
                DataColumn(label: Text('Email')),
                DataColumn(label: Text('Password')), // Added column
                DataColumn(label: Text('Phone')),
                DataColumn(label: Text('Role')),
                DataColumn(label: Text('Registered Date')),
              ],
              rows: employees.map((employee) {
                return DataRow(cells: [
                  DataCell(Text(employee['employee_name'] ?? '-')),
                  DataCell(Text(employee['designation'] ?? '-')),
                  DataCell(Text(employee['email'] ?? '-')),
                  DataCell(Text(employee['password'] ?? '-')),
                  DataCell(Text(employee['phone'] ?? '-')),
                  DataCell(Text(employee['role'] ?? '-')),
                  DataCell(Text(employee['registeredDate'] ?? '-')),
                  // Added cell
                ]);
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}
