import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

class PeelingViewTasksPage extends StatefulWidget {
  final int tenantId;
  final int employeeId;

  const PeelingViewTasksPage({
    super.key,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  State<PeelingViewTasksPage> createState() => _PeelingViewTasksPageState();
}

class _PeelingViewTasksPageState extends State<PeelingViewTasksPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> tasks = [];
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    fetchPeelingReports();
  }

  String formatNumber(dynamic n) {
    final val = double.tryParse(n.toString());
    if (val == null) return "0";
    return NumberFormat("#,##0.##").format(val);
  }

  String formatDate(String? date) {
    if (date == null || date.isEmpty) return "N/A";
    try {
      return DateFormat('dd/MM/yyyy').format(DateTime.parse(date));
    } catch (_) {
      return "N/A";
    }
  }

  Future<void> fetchPeelingReports() async {
    setState(() => isLoading = true);

    String url =
        'https://fictilecore.com/api/peeling-reports/ViewEmplyeeUpdates'
        '?tenantId=${widget.tenantId}&employeeId=${widget.employeeId}';

    if (selectedDate != null) {
      url += '&date=${DateFormat('yyyy-MM-dd').format(selectedDate!)}';
    }

    try {
      final response = await http.get(Uri.parse(url));

      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        final mapped = data.map<Map<String, dynamic>>((r) {
          return {
            "date": r["date"],
            "lotMark": r["lotMark"] ?? '',
            "origin": r["origin"] ?? '',
            "sizeRange": r["sizeRange"] ?? '',
            "wwPeeledKgs": r["wwPeeledKgs"] ?? 0,
            "addTestKgs": r["addTestKgs"] ?? 0,
            "unPeeledKgs": r["unPeeledKgs"] ?? 0,
            "brokenAfterPeeling": r["brokenAfterPeeling"] ?? 0,
            "sauPl": r["sauPl"] ?? 0,
            "rejectionAfterPeeled": r["rejectionAfterPeeled"] ?? 0,
            "husk": r["husk"] ?? 0,
          };
        }).toList();

        mapped.sort((a, b) {
          final da = DateTime.tryParse(a["date"] ?? '') ?? DateTime(1970);
          final db = DateTime.tryParse(b["date"] ?? '') ?? DateTime(1970);
          return db.compareTo(da);
        });

        setState(() {
          tasks = mapped;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
      await fetchPeelingReports();
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isTablet = width > 850;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text("Peeling Reports"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: pickDate,
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: fetchPeelingReports,
        child: isLoading
            ? _loading()
            : tasks.isEmpty
                ? _empty()
                : isTablet
                    ? _desktopView()
                    : _mobileView(),
      ),
    );
  }

  Widget _loading() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (_, __) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            height: 130,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        );
      },
    );
  }

  Widget _empty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined,
              size: 90, color: Colors.grey.shade400),
          const SizedBox(height: 20),
          const Text(
            "No Peeling Reports Found",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _desktopView() {
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final t = tasks[index];

        return Card(
          elevation: 4,
          margin: const EdgeInsets.only(bottom: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                        child: Text(formatDate(t["date"]),
                            style:
                                const TextStyle(fontWeight: FontWeight.bold))),
                    Expanded(child: Text(t["lotMark"])),
                    Expanded(child: Text(t["origin"])),
                    Expanded(child: Text(t["sizeRange"])),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    _stat("WW Peeled", t["wwPeeledKgs"]),
                    _stat("Add Test", t["addTestKgs"]),
                    _stat("Unpeeled", t["unPeeledKgs"]),
                    _stat("Broken", t["brokenAfterPeeling"]),
                    _stat("SauPl", t["sauPl"]),
                    _stat("Reject", t["rejectionAfterPeeled"]),
                    _stat("Husk", t["husk"]),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _mobileView() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final t = tasks[index];

        return Card(
          elevation: 5,
          margin: const EdgeInsets.only(bottom: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Lot: ${t["lotMark"]}",
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text("Origin: ${t["origin"]}"),
                Text("Size: ${t["sizeRange"]}"),
                const SizedBox(height: 8),
                Text("Date: ${formatDate(t["date"])}"),
                const Divider(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _chip("WW Peeled", t["wwPeeledKgs"]),
                    _chip("Add Test", t["addTestKgs"]),
                    _chip("Unpeeled", t["unPeeledKgs"]),
                    _chip("Broken", t["brokenAfterPeeling"]),
                    _chip("SauPl", t["sauPl"]),
                    _chip("Reject", t["rejectionAfterPeeled"]),
                    _chip("Husk", t["husk"]),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _stat(String label, dynamic value) {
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

  Widget _chip(String label, dynamic value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade50,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        "$label : ${formatNumber(value)}",
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
    );
  }
}