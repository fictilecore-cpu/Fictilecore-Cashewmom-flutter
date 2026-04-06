import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class CalibrationReport {
  final int id;
  final DateTime? date;
  final String lotMark;
  final String origin;
  final String sizeRange;
  final int noOfBags;
  final double productionQty;
  final double countPerKg;
  final double? perBagWeight;
  final String? note;

  CalibrationReport({
    required this.id,
    required this.date,
    required this.lotMark,
    required this.origin,
    required this.sizeRange,
    required this.noOfBags,
    required this.productionQty,
    required this.countPerKg,
    this.perBagWeight,
    this.note,
  });

  factory CalibrationReport.fromJson(Map<String, dynamic> json) {
    return CalibrationReport(
      id: json['id'] ?? 0,
      date: DateTime.tryParse(json['date'] ?? ''),
      lotMark: json['lotMark'] ?? '',
      origin: json['origin'] ?? '',
      sizeRange: json['sizeRange'] ?? '',
      noOfBags: json['noOfBags'] ?? 0,
      productionQty: (json['productionQty'] ?? 0).toDouble(),
      countPerKg: (json['countPerKg'] ?? 0).toDouble(),
      perBagWeight: json['perBagWeight']?.toDouble(),
      note: json['note'],
    );
  }
}

class CalibrationTasksPage extends StatefulWidget {
  final int tenantId;
  final int employeeId;

  const CalibrationTasksPage({
    super.key,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  State<CalibrationTasksPage> createState() => _CalibrationTasksPageState();
}

class _CalibrationTasksPageState extends State<CalibrationTasksPage> {
  List<CalibrationReport> allReports = [];
  List<CalibrationReport> filteredReports = [];

  bool isLoading = true;
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    fetchReports();
  }

  Future<void> fetchReports() async {
    setState(() => isLoading = true);

    final url =
        "https://fictilecore.com/api/calibration-reports/tenant/${widget.tenantId}/employee/${widget.employeeId}";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode != 200) {
        throw Exception("Failed to fetch reports");
      }

      final List data = jsonDecode(response.body);

      final reports =
          data.map((e) => CalibrationReport.fromJson(e)).toList();

      reports.sort((a, b) {
        final d1 = a.date ?? DateTime(2000);
        final d2 = b.date ?? DateTime(2000);
        return d2.compareTo(d1);
      });

      setState(() {
        allReports = reports;
        filteredReports = reports;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => isLoading = false);
    }
  }

  void applyDateFilter() {
    if (selectedDate == null) {
      setState(() => filteredReports = allReports);
      return;
    }

    final filtered = allReports.where((r) {
      if (r.date == null) return false;

      return r.date!.year == selectedDate!.year &&
          r.date!.month == selectedDate!.month &&
          r.date!.day == selectedDate!.day;
    }).toList();

    setState(() => filteredReports = filtered);
  }

  String formatDate(DateTime? d) {
    if (d == null) return "-";
    return DateFormat('dd MMM yyyy').format(d);
  }

  String formatNumber(dynamic n) {
    final val = double.tryParse(n.toString());
    if (val == null) return "-";
    return NumberFormat("#,##0.##").format(val);
  }

  Widget buildField(String label, String value) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 2),
            Text(value,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget buildReportCard(CalibrationReport r) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// Header
            Row(
              children: [
                Text("Lot: ${r.lotMark}",
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const Spacer(),
                Text(formatDate(r.date),
                    style: const TextStyle(color: Colors.grey)),
              ],
            ),

            const SizedBox(height: 10),

            /// Row 1
            Row(
              children: [
                buildField("Origin", r.origin),
                buildField("Size", r.sizeRange),
                buildField("Bags", r.noOfBags.toString()),
              ],
            ),

            const SizedBox(height: 6),

            /// Row 2
            Row(
              children: [
                buildField("Production", formatNumber(r.productionQty)),
                buildField("Count/Kg", formatNumber(r.countPerKg)),
                buildField("Bag Weight", formatNumber(r.perBagWeight)),
              ],
            ),

            if (r.note != null && r.note!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(6),
                  border:
                      Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.note_alt_outlined,
                        size: 18, color: Colors.orange),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        r.note!,
                        style: const TextStyle(
                            fontSize: 13,
                            fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const Text("Filter by Date",
              style: TextStyle(fontWeight: FontWeight.bold)),
          const Spacer(),
          Text(
            selectedDate == null
                ? "All"
                : DateFormat('dd MMM yyyy').format(selectedDate!),
          ),
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );

              if (picked != null) {
                selectedDate = picked;
                applyDateFilter();
              }
            },
          ),
          if (selectedDate != null)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                selectedDate = null;
                applyDateFilter();
              },
            )
        ],
      ),
    );
  }

  Widget buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined,
              size: 60, color: Colors.grey),
          SizedBox(height: 10),
          Text("No calibration reports found"),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Calibration Reports")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                buildFilterBar(),
                Expanded(
                  child: filteredReports.isEmpty
                      ? buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: fetchReports,
                          child: ListView.builder(
                            itemCount: filteredReports.length,
                            itemBuilder: (context, index) {
                              return buildReportCard(
                                  filteredReports[index]);
                            },
                          ),
                        ),
                )
              ],
            ),
    );
  }
}