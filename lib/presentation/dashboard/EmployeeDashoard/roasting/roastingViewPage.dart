import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class ViewTasksPage extends StatefulWidget {
  final int tenantId;
  final int employeeId;

  const ViewTasksPage({
    super.key,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  State<ViewTasksPage> createState() => _ViewTasksPageState();
}

class _ViewTasksPageState extends State<ViewTasksPage> {
  List<Map<String, dynamic>> tasks = [];
  bool isLoading = true;
  List<bool> expanded = [];
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    fetchCookingReports();
  }

  Future<void> fetchCookingReports() async {
    setState(() {
      isLoading = true;
    });

    // ✅ Always send date (default = today)
    final DateTime dateToSend =
        selectedDate ?? DateTime.now();

    final uri = Uri.https(
      'fictilecore.com',
      '/api/roasting-reports/ViewEmplyeeUpdates',
      {
        'tenantId': widget.tenantId.toString(),
        'employeeId': widget.employeeId.toString(),
        'date': DateFormat('yyyy-MM-dd').format(dateToSend),
      },
    );

    try {
      final response = await http.get(uri);
      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        final mappedTasks = data.map<Map<String, dynamic>>((report) {
          return {
            "id": report["id"],
            "date": report["date"] ?? '',
            "lot": report["lotMark"] ?? '',
            "origin": report["origin"] ?? '',
            "size": report["sizeRange"] ?? '',
            "cookingTime": report["cookingTime"] ?? '',
            "roasterName": report["roasterName"] ?? '',
            "roastingDuration": report["roastingDuration"] ?? '',
            "soackingMoisture": report["soackingMoisture"] ?? '',
            "moistureAfterRoasting": report["moistureAfterRoasting"] ?? '',
            "totalRoasted": report["totalRoasted"] ?? '',
            "cuttingLine": report["cuttingLine"] ?? '',
            "employeeName": report["employeeName"] ?? '',
          };
        }).toList();

        // ✅ Sort by latest date
        mappedTasks.sort((a, b) {
          final dateA =
              DateTime.tryParse(a["date"]) ?? DateTime(1970);
          final dateB =
              DateTime.tryParse(b["date"]) ?? DateTime(1970);
          return dateB.compareTo(dateA);
        });

        setState(() {
          tasks = mappedTasks;
          expanded = List.filled(tasks.length, false);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed: ${response.statusCode}")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Future<void> pickDate() async {
    DateTime now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
      await fetchCookingReports();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Roasting Reports"),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: pickDate,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : tasks.isEmpty
              ? const Center(child: Text("No reports found"))
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text("ID")),
                      DataColumn(label: Text("Date")),
                      DataColumn(label: Text("Lot")),
                      DataColumn(label: Text("Origin")),
                      DataColumn(label: Text("Size")),
                      DataColumn(label: Text("Cooking Time")),
                      DataColumn(label: Text("Roaster")),
                      DataColumn(label: Text("Total Roasted")),
                      DataColumn(label: Text("Employee")),
                    ],
                    rows: tasks.map((task) {
                      final formattedDate = task["date"].isNotEmpty
                          ? DateFormat('dd/MM/yyyy')
                              .format(DateTime.parse(task["date"]))
                          : 'N/A';

                      return DataRow(cells: [
                        DataCell(Text("${task["id"]}")),
                        DataCell(Text(formattedDate)),
                        DataCell(Text(task["lot"])),
                        DataCell(Text(task["origin"])),
                        DataCell(Text(task["size"])),
                        DataCell(Text(task["cookingTime"])),
                        DataCell(Text(task["roasterName"])),
                        DataCell(Text(task["totalRoasted"])),
                        DataCell(Text(task["employeeName"])),
                      ]);
                    }).toList(),
                  ),
                ),
    );
  }
}
