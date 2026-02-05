import 'package:factory_app/presentation/dashboard/GradingDepartment/update_work_sheet.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EmployeeAssignedWorkPage extends StatefulWidget {
  const EmployeeAssignedWorkPage({super.key, required int tenantId, required int employeeId});

  @override
  State<EmployeeAssignedWorkPage> createState() =>
      _EmployeeAssignedWorkPageState();
}

class _EmployeeAssignedWorkPageState
    extends State<EmployeeAssignedWorkPage> {
  // -------------------------------
  // SAMPLE DATA (Replace with API)
  // -------------------------------
  final List<Map<String, dynamic>> assignedWorks = [
    {
      "employee": "Ravi",
      "lot": "1002-A",
      "date": "2026-02-04",
      "assignedKg": 120.5,
    },
    {
      "employee": "Suresh",
      "lot": "1003-B",
      "date": "2026-02-04",
      "assignedKg": 98.0,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Assigned Work"),
        backgroundColor: Colors.teal.shade700,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: assignedWorks.length,
        itemBuilder: (context, index) {
          return _workCard(assignedWorks[index]);
        },
      ),
    );
  }

  // -------------------------------
  // WORK CARD
  // -------------------------------
  Widget _workCard(Map<String, dynamic> w) {
    final date = DateFormat('dd MMM yyyy')
        .format(DateTime.parse(w["date"]));

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  w["employee"],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  date,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                _chip("Lot", w["lot"]),
                _chip("Assigned", "${w["assignedKg"]} Kg"),
              ],
            ),

            const SizedBox(height: 14),

            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.edit),
                label: const Text("Update"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.teal.shade700,
                  side: BorderSide(color: Colors.teal.shade700),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _openUpdateSheet(w),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, String value) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "$label: $value",
        style: const TextStyle(fontSize: 12),
      ),
    );
  }

  // -------------------------------
  // UPDATE POPUP
  // -------------------------------
  void _openUpdateSheet(Map<String, dynamic> work) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => UpdateWorkSheet(
        work: work,
      ),
    );
  }
}
