import 'dart:convert';
import 'package:cashewmom/presentation/dashboard/GradingDepartment/WorkAssignPage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class GradingTasksPage extends StatefulWidget {
  final int tenantId;
  final int employeeId;

  const GradingTasksPage({
    super.key,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  State<GradingTasksPage> createState() => _GradingTasksPageState();
}

class _GradingTasksPageState extends State<GradingTasksPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> reports = [];
  int? submittingId;

  @override
  void initState() {
    super.initState();
    fetchReports();
  }

  String formatNumber(dynamic n) {
    final val = double.tryParse(n.toString());
    if (val == null) return "0";
    return NumberFormat("#,##0.##").format(val);
  }

  String formatDate(String? date) {
    if (date == null || date.isEmpty) return "N/A";
    try {
      return DateFormat("dd MMM yyyy").format(DateTime.parse(date));
    } catch (_) {
      return "N/A";
    }
  }

  Future<void> fetchReports() async {
    setState(() => isLoading = true);

    final url =
        "https://fictilecore.com/api/peeling-reports/tenant/${widget.tenantId}/pending";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        setState(() {
          reports = data.map((e) => Map<String, dynamic>.from(e)).toList();
          isLoading = false;
        });
      } else {
        showSnack("Failed loading reports", false);
      }
    } catch (e) {
      showSnack("Error: $e", false);
    }
  }

  Future<void> markCompleted(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Confirm Completion"),
        content: const Text("Mark this lot as completed?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Confirm"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => submittingId = id);

    try {
      final response = await http.patch(
        Uri.parse("https://fictilecore.com/api/peeling-reports/$id"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"status": "Completed"}),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        showSnack("Marked completed", true);
        fetchReports();
      } else {
        showSnack("Failed to update", false);
      }
    } catch (e) {
      showSnack("Error: $e", false);
    }

    if (mounted) {
      setState(() => submittingId = null);
    }
  }

  void openAssign(Map<String, dynamic> r) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkAssignPage(
          tenantId: widget.tenantId,
          reportData: r,
        ),
      ),
    );
  }

  void showSnack(String message, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width > 850;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text("Grading Tasks"),
        backgroundColor: Colors.indigo,
      ),
      body: RefreshIndicator(
        onRefresh: fetchReports,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : reports.isEmpty
                ? const Center(child: Text("No pending reports"))
                : isDesktop
                    ? desktopView()
                    : mobileView(),
      ),
    );
  }

  Widget desktopView() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: reports.length,
      itemBuilder: (context, index) {
        final r = reports[index];

        return Card(
          elevation: 4,
          margin: const EdgeInsets.only(bottom: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Text(formatDate(r["date"]))),
                    Expanded(child: Text(r["lotMark"] ?? "-")),
                    Expanded(child: Text(r["sizeRange"] ?? "-")),
                    Expanded(child: Text(r["origin"] ?? "-")),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == "assign") {
                          openAssign(r);
                        } else if (value == "complete") {
                          markCompleted(r["id"]);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: "assign",
                          child: Text("Assign Task"),
                        ),
                        const PopupMenuItem(
                          value: "complete",
                          child: Text("Complete Task"),
                        ),
                      ],
                    )
                  ],
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    stat("WW", r["wwPeeledKgs"]),
                    stat("Test", r["addTestKgs"]),
                    stat("Unpeeled", r["unPeeledKgs"]),
                    stat("Broken", r["brokenAfterPeeling"]),
                    stat("Sau PL", r["sauPl"]),
                    stat("Reject", r["rejectionAfterPeeled"]),
                    stat("Husk", r["husk"]),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget mobileView() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reports.length,
      itemBuilder: (context, index) {
        final r = reports[index];

        return Card(
          elevation: 5,
          margin: const EdgeInsets.only(bottom: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Lot: ${r["lotMark"]}",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == "assign") {
                          openAssign(r);
                        } else if (value == "complete") {
                          markCompleted(r["id"]);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: "assign",
                          child: Text("Assign Task"),
                        ),
                        const PopupMenuItem(
                          value: "complete",
                          child: Text("Complete Task"),
                        ),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 4),
                Text("Origin: ${r["origin"] ?? "-"}"),
                Text("Size: ${r["sizeRange"] ?? "-"}"),
                Text("Date: ${formatDate(r["date"])}"),
                const Divider(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    chip("WW", r["wwPeeledKgs"]),
                    chip("Test", r["addTestKgs"]),
                    chip("Unpeeled", r["unPeeledKgs"]),
                    chip("Broken", r["brokenAfterPeeling"]),
                    chip("Sau PL", r["sauPl"]),
                    chip("Reject", r["rejectionAfterPeeled"]),
                    chip("Husk", r["husk"]),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget stat(String label, dynamic value) {
    return Expanded(
      child: Column(
        children: [
          Text(label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          const SizedBox(height: 4),
          Text(formatNumber(value),
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ],
      ),
    );
  }

  Widget chip(String label, dynamic value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text("$label : ${formatNumber(value)}"),
    );
  }
}