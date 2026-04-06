import 'package:cashewmom/core/services/api_service.dart';
import 'package:flutter/material.dart';

class TasksPage extends StatefulWidget {
  final int tenantId;
  final int employeeId;

  const TasksPage({
    super.key,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final ApiService apiService = ApiService();
  final ScrollController _horizontalCtrl = ScrollController();

  bool isLoading = true;
  List<dynamic> reports = [];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  @override
  void dispose() {
    _horizontalCtrl.dispose();
    super.dispose();
  }

  // ---------------------------------------------------
  // FETCH REPORTS
  // ---------------------------------------------------
  Future<void> _loadReports() async {
    final data = await apiService.fetchPendingCalibrationReports(
      tenantId: widget.tenantId,
    );

    if (!mounted) return;

    setState(() {
      reports = data ?? [];
      isLoading = false;
    });
  }

  // ---------------------------------------------------
  // CLOSE TASK
  // ---------------------------------------------------
  Future<void> _closeTask(Map<String, dynamic> report) async {
    try {
      setState(() => isLoading = true);

      final success = await apiService.closeCalibrationTask(
        tenantId: widget.tenantId,
        taskId: report["id"],
      );

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Task closed successfully"),
            backgroundColor: Colors.green,
          ),
        );

        await _loadReports();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to close task"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // ---------------------------------------------------
  // UPDATE DIALOG
  // ---------------------------------------------------
  void _openUpdateDialog(Map<String, dynamic> report) {
    final cookingTimeCtrl = TextEditingController();
    final dryMoistureCtrl = TextEditingController();
    final roasterCtrl = TextEditingController();
    final tempVnCtrl = TextEditingController();
    final roastDurationCtrl = TextEditingController();
    final soakingMoistureCtrl = TextEditingController();
    final moistureAfterCtrl = TextEditingController();
    final totalRoastedCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: SizedBox(
            width: 550,
            height: MediaQuery.of(context).size.height * 0.85,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // HEADER
                  Row(
                    children: const [
                      Icon(Icons.local_fire_department, color: Colors.orange),
                      SizedBox(width: 8),
                      Text(
                        "Roasting Update",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    ],
                  ),

                  const SizedBox(height: 15),

                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [

                          _readOnlyRow("Date", report["date"]),
                          _readOnlyRow("Lot Mark", report["lotMark"]),
                          _readOnlyRow("Origin", report["origin"]),
                          _readOnlyRow("Size Range", report["sizeRange"]),
                          _readOnlyRow("Production Qty", report["productionQty"]),

                          const SizedBox(height: 15),
                          const Divider(),

                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Roasting Details",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          _input("Cooking Time", cookingTimeCtrl),

                          _input("Roaster Name", roasterCtrl),

                          _numberInput(
                            "VN Machine Temperature (Optional)",
                            tempVnCtrl,
                          ),

                          _input("Roasting Duration", roastDurationCtrl),

                          _numberInput("Soaking Moisture", soakingMoistureCtrl),

                          _numberInput(
                              "Moisture After Roasting", moistureAfterCtrl),

                          _numberInput("Total Roasted", totalRoastedCtrl),

                          const SizedBox(height: 10),

                          _noteInput("Notes / Comment", noteCtrl),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [

                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text("Cancel"),
                      ),

                      const SizedBox(width: 10),

                      ElevatedButton.icon(
                        icon: const Icon(Icons.save),
                        label: const Text("Submit"),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                        ),
                        onPressed: () async {
                          final success = await apiService.submitRoastingReport(
                            tenantId: widget.tenantId,
                            employeeId: widget.employeeId,
                            cookingTime: cookingTimeCtrl.text,
                            roaster: roasterCtrl.text,
                            roastDuration: roastDurationCtrl.text,
                            soackingMoisture: soakingMoistureCtrl.text,
                            moistureAfterRoast: moistureAfterCtrl.text,
                            totalRoasted: totalRoastedCtrl.text,
                            report: report,
                            note: noteCtrl.text,
                          );

                          if (success && mounted) {
                            Navigator.pop(dialogContext);
                            _loadReports();
                          }
                        },
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------
  // ACTION MENU
  // ---------------------------------------------------
  Widget _actionMenu(Map<String, dynamic> report) {
    return PopupMenuButton<String>(
      child: ElevatedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.settings),
        label: const Text("Action"),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueGrey,
        ),
      ),
      onSelected: (value) {
        if (value == "update") {
          _openUpdateDialog(report);
        }

        if (value == "close") {
          _closeTask(report);
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: "update",
          child: Text("Update Task"),
        ),
        PopupMenuItem(
          value: "close",
          child: Text("Close Task"),
        ),
      ],
    );
  }

  // ---------------------------------------------------
  // UI
  // ---------------------------------------------------
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (reports.isEmpty) {
      return const Center(child: Text("No pending tasks"));
    }

    return Scrollbar(
      controller: _horizontalCtrl,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: _horizontalCtrl,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(16),
        child: DataTable(
          headingRowColor:
              MaterialStateProperty.all(Colors.blueGrey.shade100),
          columnSpacing: 30,
          columns: const [
            DataColumn(label: Text("Date")),
            DataColumn(label: Text("Lot")),
            DataColumn(label: Text("Origin")),
            DataColumn(label: Text("Size")),
            DataColumn(label: Text("Qty")),
            DataColumn(label: Text("Action")),
          ],
          rows: reports.map((r) {
            return DataRow(
              cells: [
                DataCell(Text(r["date"] ?? "-")),
                DataCell(Text(r["lotMark"] ?? "-")),
                DataCell(Text(r["origin"] ?? "-")),
                DataCell(Text(r["sizeRange"] ?? "-")),
                DataCell(Text("${r["productionQty"] ?? "-"}")),
                DataCell(_actionMenu(r)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  // ---------------------------------------------------
  // INPUT STYLES
  // ---------------------------------------------------
  Widget _input(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _numberInput(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _noteInput(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: label,
          alignLabelWithHint: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _readOnlyRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 6,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(value?.toString() ?? "-"),
            ),
          ),
        ],
      ),
    );
  }
}