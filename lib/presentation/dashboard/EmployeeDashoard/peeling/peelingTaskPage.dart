import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class PeelingTasksPage extends StatefulWidget {
  final int tenantId;
  final int employeeId;

  const PeelingTasksPage({
    super.key,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  State<PeelingTasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<PeelingTasksPage> {
  bool isLoading = true;
  List<dynamic> reports = [];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => isLoading = true);

    final url = "https://fictilecore.com/api/borma-reports/tenant/${widget.tenantId}/pending";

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

  Future<void> _markPeelingCompleted(int reportId) async {
    final url = "https://fictilecore.com/api/borma-reports/tenant/${widget.tenantId}/report/$reportId";

    await http.patch(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"status": "Completed"}),
    );

    await _loadReports();
  }

  void _openUpdateDialog(Map<String, dynamic> report) {
    final wwPeeledKgsCtl = TextEditingController();
    final addTestKgsCtl = TextEditingController();
    final unPeeledKgsCtl = TextEditingController();
    final brokenAfterPeelingCtl = TextEditingController();
    final sauPlCtl = TextEditingController();
    final rejectionAfterPeeledCtl = TextEditingController();
    final huskCtl = TextEditingController();
    final noteCtl = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          title: Text(
            "Update Peeling Task",
            style: TextStyle(
              color: Colors.deepPurple.shade800,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _readOnlyRow("Lot Mark", report["lotMark"]),
                _readOnlyRow("Origin", report["origin"]),
                _readOnlyRow("Size Range", report["sizeRange"]),
                _readOnlyRow("Issued Wholes", report["aftrBormaWholes"]),
                _readOnlyRow("Issued Broken", report["aftrBormaBrokens"]),
                _readOnlyRow("Short Wholes", report["shortWholes"]),
                _readOnlyRow("Short Broken", report["shortBrokens"]),

                const Divider(height: 32),

                _numberInput("Wholes", wwPeeledKgsCtl),
                _numberInput("Brokens", brokenAfterPeelingCtl),
                _numberInput("Rejection", rejectionAfterPeeledCtl),
                _numberInput("Un Peeled", unPeeledKgsCtl),
                _numberInput("Add Testa", addTestKgsCtl),
                _numberInput("SAU Peeled", sauPlCtl),
                _numberInput("Husk", huskCtl),

                const SizedBox(height: 20),

                TextField(
                  controller: noteCtl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: "Note / Comment",
                    labelStyle: const TextStyle(color: Color(0xFF7C3AED)),
                    filled: true,
                    fillColor: Colors.deepPurple.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text("Cancel", style: TextStyle(color: Colors.grey.shade700)),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                final payload = {
                  "lotMark": report["lotMark"],
                  "origin": report["origin"],
                  "sizeRange": report["sizeRange"],
                  "wwPeeledKgs": int.tryParse(wwPeeledKgsCtl.text) ?? 0,
                  "addTestKgs": int.tryParse(addTestKgsCtl.text) ?? 0,
                  "unPeeledKgs": int.tryParse(unPeeledKgsCtl.text) ?? 0,
                  "brokenAfterPeeling": int.tryParse(brokenAfterPeelingCtl.text) ?? 0,
                  "sauPl": int.tryParse(sauPlCtl.text) ?? 0,
                  "rejectionAfterPeeled": int.tryParse(rejectionAfterPeeledCtl.text) ?? 0,
                  "husk": int.tryParse(huskCtl.text) ?? 0,
                  "note": noteCtl.text,
                };

                try {
                  final postUrl =
                      "https://fictilecore.com/api/peeling-reports/tenant/${widget.tenantId}/employee/${widget.employeeId}";

                  final res = await http.post(
                    Uri.parse(postUrl),
                    headers: {"Content-Type": "application/json"},
                    body: jsonEncode(payload),
                  );

                  if (res.statusCode == 200 || res.statusCode == 201) {
                    
                    if (!mounted) return;

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Task Updated Successfully"),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Error: $e"), backgroundColor: Colors.redAccent),
                  );
                }
              },
              icon: const Icon(Icons.check, size: 20),
              label: const Text("Submit"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.deepPurple.shade600),
          ),
        ),
      );
    }

    if (reports.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.hourglass_empty_rounded, size: 80, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                "No pending reports found",
                style: TextStyle(fontSize: 18, color: Colors.grey.shade700),
              ),
            ],
          ),
        ),
      );
    }

    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text('Pending Peeling Tasks'),
        backgroundColor: Colors.deepPurple.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // You can open a new task creation dialog here if needed
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Add new task feature coming soon")),
          );
        },
        backgroundColor: Colors.deepPurple.shade600,
        icon: const Icon(Icons.add_task),
        label: const Text("Add Task"),
      ),
      body: width < 800 ? _mobileView() : _desktopView(),
    );
  }

  Widget _desktopView() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF7C3AED), Color(0xFFAB47BC)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: const [
                Expanded(child: _Header("Date")),
                Expanded(child: _Header("Lot")),
                Expanded(child: _Header("Origin")),
                Expanded(child: _Header("Size")),
                Expanded(child: _Header("Wholes")),
                Expanded(child: _Header("Broken")),
                Expanded(child: _Header("Short W")),
                Expanded(child: _Header("Short B")),
                Expanded(child: _Header("Action")),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: reports.length,
              itemBuilder: (context, index) {
                final r = reports[index];
                final date = r["date"] != null
                    ? DateFormat('dd/MM/yyyy').format(DateTime.parse(r["date"]))
                    : "-";

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(child: Text(date, textAlign: TextAlign.center)),
                        Expanded(child: Text(r["lotMark"] ?? "-", textAlign: TextAlign.center)),
                        Expanded(child: Text(r["origin"] ?? "-", textAlign: TextAlign.center)),
                        Expanded(child: Text(r["sizeRange"] ?? "-", textAlign: TextAlign.center)),
                        Expanded(child: Text("${r["aftrBormaWholes"] ?? "-"}", textAlign: TextAlign.center)),
                        Expanded(child: Text("${r["aftrBormaBrokens"] ?? "-"}", textAlign: TextAlign.center)),
                        Expanded(child: Text("${r["shortWholes"] ?? "-"}", textAlign: TextAlign.center)),
                        Expanded(child: Text("${r["shortBrokens"] ?? "-"}", textAlign: TextAlign.center)),
                        Expanded(
                          child: PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert, color: Color(0xFF7C3AED)),
                            onSelected: (value) {
                              if (value == "update") {
                                _openUpdateDialog(r);
                              } else {
                                _markPeelingCompleted(r["id"]);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(value: "update", child: Text("Update Task")),
                              const PopupMenuItem(value: "close", child: Text("Close Task")),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _mobileView() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reports.length,
      itemBuilder: (context, index) {
        final r = reports[index];
        final date = r["date"] != null
            ? DateFormat('dd/MM/yyyy').format(DateTime.parse(r["date"]))
            : "-";

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 6,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Lot: ${r["lotMark"] ?? "-"}",
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: Color(0xFF7C3AED)),
                      onSelected: (value) {
                        if (value == "update") {
                          _openUpdateDialog(r);
                        } else {
                          _markPeelingCompleted(r["id"]);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: "update", child: Text("Update Task")),
                        const PopupMenuItem(value: "close", child: Text("Close Task")),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text("Date: $date", style: TextStyle(color: Colors.grey.shade700)),
                Text("Origin: ${r["origin"] ?? "-"}"),
                Text("Size: ${r["sizeRange"] ?? "-"}"),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Wholes: ${r["aftrBormaWholes"] ?? "-"}"),
                    Text("Broken: ${r["aftrBormaBrokens"] ?? "-"}"),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Short Wholes: ${r["shortWholes"] ?? "-"}"),
                    Text("Short Broken: ${r["shortBrokens"] ?? "-"}"),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _readOnlyRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                value?.toString() ?? "-",
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _numberInput(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xFF7C3AED)),
          filled: true,
          fillColor: Colors.deepPurple.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String title;

  const _Header(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.white,
        fontSize: 15,
      ),
    );
  }
}