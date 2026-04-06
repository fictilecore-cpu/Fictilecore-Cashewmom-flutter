import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ViewTasksPage extends StatefulWidget {
  final List<Map<String, dynamic>> tasks;
  final int tenantId;
  final int employeeId;
  final ValueChanged<List<Map<String, dynamic>>> onTasksUpdated;

  const ViewTasksPage({
    super.key,
    required this.tasks,
    required this.tenantId,
    required this.employeeId,
    required this.onTasksUpdated,
  });

  @override
  State<ViewTasksPage> createState() => _ViewTasksPageState();
}

class _ViewTasksPageState extends State<ViewTasksPage> {
  final ScrollController _scrollController = ScrollController();

  void deleteTask(int index) {
    setState(() {
      widget.tasks.removeAt(index);
      widget.onTasksUpdated(widget.tasks);
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Task removed!')));
  }

  Future<void> submitAllTasks() async {
    if (widget.tasks.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No tasks to submit')));
      return;
    }

    final url = Uri.parse(
        'https://fictilecore.com/api/calibration-reports/tenant/${widget.tenantId}/employee/${widget.employeeId}');

    final body = widget.tasks.map((task) {
      final qty = (task["productionQty"] ?? 0).toDouble();

      return {
        "date": task["date"],
        "lotMark": task["lot"],
        "origin": task["origin"],
        "sizeRange": task["size"],
        "perBagWeight": task["perBagWeight"],
        "note": task["note"],
        "noOfBags": task["totalBags"] == null
            ? null
            : (task["totalBags"] as int).toDouble(),
        "productionQty": qty,
        "totalProductionMts": qty,
        "countPerKg": task["countPerKg"],
        "tenant": {"id": widget.tenantId},
        "employee": {"id": widget.employeeId},
      };
    }).toList();

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tasks submitted successfully!')),
        );

        setState(() {
          widget.tasks.clear();
          widget.onTasksUpdated(widget.tasks);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Submit failed: ${response.statusCode}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  String displayValue(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return "-";
    }
    return value.toString();
  }

  Widget taskRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
              flex: 2,
              child: Text(label,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(flex: 3, child: Text(displayValue(value))),
        ],
      ),
    );
  }

  Widget buildTaskCard(int index) {
    final task = widget.tasks[index];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Lot: ${displayValue(task["lot"])}",
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => deleteTask(index),
                )
              ],
            ),
            const Divider(),

            taskRow("Origin", task["origin"]),
            taskRow("Size", task["size"]),
            taskRow("Production Qty", task["productionQty"]),
            taskRow("Total Bags", task["totalBags"]),
            taskRow("Bag Weight", task["perBagWeight"]),
            taskRow("Count/Kg", task["countPerKg"]),
            taskRow("Note", task["note"]),
            taskRow("Date", task["date"]),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('View Tasks')),

      body: widget.tasks.isEmpty
          ? const Center(child: Text("No tasks added yet"))
          : SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [

                  ...List.generate(
                    widget.tasks.length,
                    (index) => buildTaskCard(index),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: submitAllTasks,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        "Submit All Tasks",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }
}