import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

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
  bool isLoading = true;
  List<dynamic> reports = [];

  final List<String> shellingLines = [
    "A",
    "A+",
    "B",
    "B+",
    "C",
    "C+",
    "D",
    "D+",
    "AB",
    "CD"
  ];

  String? selectedShellingLine;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  // ---------------------------------------------------
  // FETCH ROASTING REPORTS
  // ---------------------------------------------------
  Future<void> _loadReports() async {
    setState(() => isLoading = true);

    final url =
        "https://fictilecore.com/api/roasting-reports/tenant/${widget.tenantId}/pending";

    try {
      final res = await http.get(Uri.parse(url));

      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);

        data.sort((a, b) => (b["date"] ?? "").compareTo(a["date"] ?? ""));

        if (!mounted) return;

        setState(() {
          reports = data;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (_) {
      setState(() => isLoading = false);
    }
  }

  // ---------------------------------------------------
  // PATCH STATUS = COMPLETED
  // ---------------------------------------------------
  Future<void> _markShellingCompleted(int reportId) async {
    final url =
        "https://fictilecore.com/api/roasting-reports/tenant/${widget.tenantId}/report/$reportId";

    final res = await http.patch(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"status": "Completed"}),
    );

    if (res.statusCode != 200) {
      throw Exception("Failed to update roasting status");
    }
  }

  // ---------------------------------------------------
  // UPDATE DIALOG
  // ---------------------------------------------------
  void _openUpdateDialog(Map<String, dynamic> report) {
    final wholesCtrl = TextEditingController();
    final brokenCtrl = TextEditingController();
    final rejectionCtrl = TextEditingController();
    final uncutCtrl = TextEditingController();
    final partlyCtrl = TextEditingController();
    final shellCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    selectedShellingLine = null;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Submit Shelling Output"),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _readOnlyRow("Lot Mark", report["lotMark"]),
                    _readOnlyRow("Origin", report["origin"]),
                    _readOnlyRow("Size Range", report["sizeRange"]),
                    _readOnlyRow("Production Qty", report["totalRoasted"]),
                    const Divider(height: 24),
                    _shellingDropdown(setState),
                    _numberInput("Wholes", wholesCtrl),
                    _numberInput("Broken", brokenCtrl),
                    _numberInput("Rejection", rejectionCtrl),
                    _numberInput("Uncut", uncutCtrl),
                    _numberInput("Partly", partlyCtrl),
                    _numberInput("Shell", shellCtrl),
                    _noteInput("Notes / Comment", noteCtrl),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (selectedShellingLine == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please select Shelling Line"),
                        ),
                      );
                      return;
                    }
                    final payload = {
                      "id": report["id"],
                      "lotMark": report["lotMark"],
                      "origin": report["origin"],
                      "sizeRange": report["sizeRange"],
                      "shellingLine": selectedShellingLine,
                      "wholes": double.tryParse(wholesCtrl.text) ?? 0,
                      "broken": double.tryParse(brokenCtrl.text) ?? 0,
                      "rejection": double.tryParse(rejectionCtrl.text) ?? 0,
                      "uncut": double.tryParse(uncutCtrl.text) ?? 0,
                      "partly": double.tryParse(partlyCtrl.text) ?? 0,
                      "shell": double.tryParse(shellCtrl.text) ?? 0,
                      "note": noteCtrl.text
                    };

                    try {
                      final postUrl =
                          "https://fictilecore.com/api/shelling-reports/tenant/${widget.tenantId}/employee/${widget.employeeId}";

                      final postRes = await http.post(
                        Uri.parse(postUrl),
                        headers: {"Content-Type": "application/json"},
                        body: jsonEncode(payload),
                      );

                      if (postRes.statusCode != 200 &&
                          postRes.statusCode != 201) {
                        throw Exception("Shelling submission failed");
                      }

                      if (!mounted) return;

                      Navigator.pop(dialogContext);

                      await _loadReports();

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Submitted & Completed"),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString())),
                      );
                    }
                  },
                  child: const Text("Submit"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------
  // SHELLING LINE DROPDOWN
  // ---------------------------------------------------
  Widget _shellingDropdown(Function setState) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: selectedShellingLine,
        decoration: const InputDecoration(
          labelText: "Shelling Line",
          border: OutlineInputBorder(),
        ),
        items: shellingLines
            .map(
              (line) => DropdownMenuItem(
                value: line,
                child: Text(line),
              ),
            )
            .toList(),
        onChanged: (value) {
          setState(() {
            selectedShellingLine = value;
          });
        },
      ),
    );
  }

  // ---------------------------------------------------
  // ACTION MENU
  // ---------------------------------------------------
  Widget _actionMenu(Map<String, dynamic> report) {
    if (report["status"] == "Completed") {
      return const Padding(
        padding: EdgeInsets.all(8),
        child: Text("Completed"),
      );
    }

    return PopupMenuButton<String>(
      onSelected: (value) async {
        if (value == "update") {
          _openUpdateDialog(report);
        }

        if (value == "close") {
          try {
            await _markShellingCompleted(report["id"]);
            await _loadReports();

            if (!mounted) return;

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Task Closed Successfully"),
              ),
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(e.toString())),
            );
          }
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
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text("Action"),
      ),
    );
  }

  // ---------------------------------------------------
  // UI
  // ---------------------------------------------------
@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.grey.shade100,
    appBar: AppBar(
      title: const Text("Roasting Tasks"),
      elevation: 1,
    ),
    body: isLoading
        ? const Center(child: CircularProgressIndicator())
        : reports.isEmpty
            ? const Center(child: Text("No reports found"))
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: reports.length,
                itemBuilder: (context, index) {
                  final r = reports[index];

                  final date = r["date"] != null
                      ? DateFormat('dd/MM/yyyy')
                          .format(DateTime.parse(r["date"]))
                      : "-";

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "Lot: ${r["lotMark"] ?? "-"}",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              _actionMenu(r),
                            ],
                          ),

                          const SizedBox(height: 8),

                          _infoRow("Date", date),
                          _infoRow("Origin", r["origin"]),
                          _infoRow("Size Range", r["sizeRange"]),
                          _infoRow("Production Qty",
                              "${r["totalRoasted"] ?? "-"}"),

                          const SizedBox(height: 6),

                          if (r["status"] == "Completed")
                            const Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                "Completed",
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
  );
}

Widget _infoRow(String label, dynamic value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          flex: 4,
          child: Text(value?.toString() ?? "-"),
        ),
      ],
    ),
  );
}
  // ---------------------------------------------------
  // HELPERS
  // ---------------------------------------------------
  Widget _readOnlyRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(
            flex: 6,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(value?.toString() ?? "-"),
            ),
          ),
        ],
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
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

Widget _noteInput(String label, TextEditingController ctrl) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: ctrl,
      maxLines: 3,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        alignLabelWithHint: true,
      ),
    ),
  );
}

class _TableHeader extends StatelessWidget {
  final String title;

  const _TableHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _TableCellText extends StatelessWidget {
  final String text;

  const _TableCellText(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(text),
    );
  }
}
