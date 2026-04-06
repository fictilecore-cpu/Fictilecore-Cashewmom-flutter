import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

class EmployeeAssignedWorkPage extends StatefulWidget {
  final int tenantId;
  final int employeeId;

  const EmployeeAssignedWorkPage({
    super.key,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  State<EmployeeAssignedWorkPage> createState() =>
      _EmployeeAssignedWorkPageState();
}

class _EmployeeAssignedWorkPageState extends State<EmployeeAssignedWorkPage> {
  List<Map<String, dynamic>> assignedWorks = [];
  bool loading = true;
  bool error = false;

  @override
  void initState() {
    super.initState();
    _fetchAssignedWorks();
  }

  // -------------------------------
  // FETCH DATA FROM API
  // -------------------------------
  Future<void> _fetchAssignedWorks() async {
    final url =
        'https://fictilecore.com/api/grading/tenant/${widget.tenantId}/pending';

    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        final List<dynamic> data = jsonDecode(res.body);

        setState(() {
          assignedWorks = data.map((e) {
            return {
              "id": e["id"] ?? 0,
              "tenantId": widget.tenantId,
              "employeeId":
                  e["employeeId"] ??
                  widget.employeeId, // <-- Use assigned employeeId
              "employeeName": e["employeeName"]?.toString() ?? "-",
              "lotMark": e["lotMark"]?.toString() ?? "-",
              "date": e["date"]?.toString() ?? "-",
              "wholesQty": (e["wholesQty"] ?? 0).toDouble(),
              "brokenQty": (e["brokenQty"] ?? 0).toDouble(),
              "origin": e["origin"]?.toString() ?? "",
              "sizeRange": e["sizeRange"]?.toString() ?? "",
              "status": e["status"]?.toString() ?? "",
            };
          }).toList();
          loading = false;
        });
      } else {
        setState(() {
          loading = false;
          error = true;
        });
      }
    } catch (e) {
      setState(() {
        loading = false;
        error = true;
      });
      debugPrint("Error fetching data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text("Assigned Work"),
        backgroundColor: Colors.teal.shade700,
        elevation: 2,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error
          ? Center(
              child: Text(
                "Failed to load data",
                style: TextStyle(color: Colors.red.shade700, fontSize: 16),
              ),
            )
          : assignedWorks.isEmpty
          ? const Center(
              child: Text("No pending work", style: TextStyle(fontSize: 16)),
            )
          : ListView.builder(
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
    final date = (w["date"] != null && w["date"].toString().isNotEmpty)
        ? (() {
            try {
              return DateFormat(
                'dd MMM yyyy',
              ).format(DateTime.parse(w["date"]));
            } catch (_) {
              return "-";
            }
          })()
        : "-";

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      shadowColor: Colors.grey.shade200,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Employee & Date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  w["employeeName"]?.toString() ?? "-",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  date,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Chips Row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip("Lot", w["lotMark"] ?? "-"),
                  const SizedBox(width: 8),
                  _chip("Assigned", "${w["wholesQty"] ?? 0} Kg"),
                  const SizedBox(width: 8),
                  if ((w["brokenQty"] ?? 0) != 0)
                    _chip("Broken", "${w["brokenQty"] ?? 0} Kg"),
                  if ((w["origin"] ?? "").isNotEmpty) ...[
                    const SizedBox(width: 8),
                    _chip("Origin", w["origin"]),
                  ],
                  if ((w["sizeRange"] ?? "").isNotEmpty) ...[
                    const SizedBox(width: 8),
                    _chip("Size", w["sizeRange"]),
                  ],
                  if ((w["status"] ?? "").isNotEmpty) ...[
                    const SizedBox(width: 8),
                    _chip("Status", w["status"]),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Update button
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.edit, size: 18),
                label: const Text("Update"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal.shade700,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 20,
                  ),
                  textStyle: const TextStyle(fontSize: 14),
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Text(
        "$label: $value",
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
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
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(5)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (_, scrollController) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                controller: scrollController,
                child: UpdateWorkSheet(work: work),
              ),
            );
          },
        );
      },
    ).then((refresh) {
      if (refresh == true) _fetchAssignedWorks();
    });
  }
}

// ----------------------------------------------
// Update Work Sheet Popup
// ----------------------------------------------
class UpdateWorkSheet extends StatefulWidget {
  final Map<String, dynamic> work;

  const UpdateWorkSheet({super.key, required this.work});

  @override
  State<UpdateWorkSheet> createState() => _UpdateWorkSheetState();
}

class _UpdateWorkSheetState extends State<UpdateWorkSheet> {
  final List<_GradingRow> rows = [];
  DateTime selectedDate = DateTime.now();
  bool submitting = false;

  @override
  void initState() {
    super.initState();
    rows.add(_GradingRow());
  }

  @override
  void dispose() {
    for (final r in rows) r.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (rows.isEmpty) return;

    setState(() => submitting = true);

    final gradingPayload = {
      "tenantId": widget.work["tenantId"] ?? 0,
      "employeeId": widget.work["employeeId"] ?? 0, // <- now correct employeeId
      "gradings": rows.map((r) {
        return r.toJson(
          date: DateFormat('yyyy-MM-dd').format(selectedDate),
          lot: widget.work["lotMark"]?.toString() ?? "",
        );
      }).toList(),
    };

    try {
      // POST grading
      final postRes = await http.post(
        Uri.parse("https://fictilecore.com/api/grading/final/batch"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(gradingPayload),
      );

      if (postRes.statusCode != 200 && postRes.statusCode != 201) {
        throw Exception(
          "Grading submission failed (HTTP ${postRes.statusCode})",
        );
      }

      // PATCH status
      final statusUrl =
          "https://fictilecore.com/api/grading/tenant/${widget.work["tenantId"] ?? 0}/report/${widget.work["id"] ?? 0}/status";

      final patchRes = await http.patch(
        Uri.parse(statusUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"status": "COMPLETED"}),
      );

      if (patchRes.statusCode != 200 && patchRes.statusCode != 204) {
        throw Exception("Status update failed (HTTP ${patchRes.statusCode})");
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Update Grading",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Date"),
              subtitle: Text(DateFormat('dd MMM yyyy').format(selectedDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => selectedDate = picked);
              },
            ),
            const Divider(),
            Text(
              "Lot Mark: ${widget.work["lotMark"]?.toString() ?? "-"}",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            ...rows.asMap().entries.map((e) => _rowCard(e.key, e.value)),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => setState(() => rows.add(_GradingRow())),
              icon: const Icon(Icons.add),
              label: const Text("Add Entry"),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: submitting ? null : _submit,
                child: submitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Submit"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rowCard(int index, _GradingRow row) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _field("Enter Grade", row.wholesGrade),
            _field("Quantity (kg)", row.wholesQty, isNumber: true),

            if (rows.length > 1)
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    setState(() {
                      rows[index].dispose();
                      rows.removeAt(index);
                    });
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}

class _GradingRow {
  final wholesGrade = TextEditingController();
  final wholesQty = TextEditingController();


  void dispose() {
    wholesGrade.dispose();
    wholesQty.dispose();

  }

  Map<String, dynamic> toJson({required String date, required String lot}) {
    return {
      "date": date,
      "lotMark": lot,
      "wholesGrading": wholesGrade.text.isNotEmpty ? wholesGrade.text : "",
      "wholesGradingQty": double.tryParse(wholesQty.text) ?? 0,
    };
  }
}
