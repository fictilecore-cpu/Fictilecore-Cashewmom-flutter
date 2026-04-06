import 'dart:convert';
import 'package:cashewmom/state/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

class DailyReportTable extends StatefulWidget {
  const DailyReportTable({super.key});

  @override
  State<DailyReportTable> createState() => _DailyReportTableState();
}

class _DailyReportTableState extends State<DailyReportTable> {
  DateTime selectedDate = DateTime.now();
  Map<String, dynamic>? reportData;
  bool loading = false;

  // ✅ SAFE VALUE HELPERS
  String safeString(dynamic value, {String fallback = 'Unknown'}) {
    if (value == null) return fallback;
    return value.toString();
  }

  double safeDouble(dynamic value) {
    if (value == null) return 0.0;
    return double.tryParse(value.toString()) ?? 0.0;
  }

  List safeList(dynamic value) {
    if (value is List) return value;
    return [];
  }

  Map<String, dynamic> safeMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    return {};
  }

  Future<void> pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      fetchReport();
    }
  }

  Future<void> fetchReport() async {
    setState(() => loading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final tenantId = authProvider.tenantId;

    if (tenantId == null) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tenant ID not available")),
      );
      return;
    }

    final url =
        'https://fictilecore.com/api/grading/tenant/$tenantId/date/${DateFormat('yyyy-MM-dd').format(selectedDate)}';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        setState(() {
          reportData = jsonDecode(response.body);
          loading = false;
        });
      } else {
        setState(() {
          reportData = null;
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        reportData = null;
        loading = false;
      });
    }
  }

  // ================= LOT TABLE =================
  Widget buildLotTable(Map<String, dynamic> lotData) {
    final sizeWiseWholes = safeMap(lotData['sizeWiseWholesQty']);
    final reports = safeList(lotData['reports']);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ExpansionTile(
        title: Text(
          "Lot: ${safeString(lotData['lotMark'], fallback: '—')}",
        ),
        subtitle: Text(
          "Wholes: ${safeDouble(lotData['totalWholesQty'])}, "
        ),
        children: [
          // SIZE TABLE
          if (sizeWiseWholes.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  const DataColumn(label: Text('Type')),
                  ...sizeWiseWholes.keys.map((k) =>
                      DataColumn(label: Text(safeString(k)))),
                  
                ],
                rows: [
                  DataRow(
                    cells: [
                      const DataCell(Text('Qty')),
                      ...sizeWiseWholes.keys.map((k) => DataCell(
                          Text(safeDouble(sizeWiseWholes[k]).toString()))),
                     
                    ],
                  ),
                ],
              ),
            ),

          // REPORT TABLE
          if (reports.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Wholes')),
                  DataColumn(label: Text('Wholes Qty')),
                ],
                rows: reports.map<DataRow>((r) {
                  final row = safeMap(r);

                  return DataRow(cells: [
                    DataCell(Text(safeString(row['wholesGrading']))),
                    DataCell(Text(
                        safeDouble(row['wholesGradingQty']).toString())),
           
                  ]);
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  // ================= EMPLOYEE TABLE =================
  Widget buildEmployeeTable(Map<String, dynamic> empData) {
    final lotMarkSummaries = safeMap(empData['lotMarkSummaries']);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: ExpansionTile(
        title: Text(
          safeString(empData['employeeName']),
        ),
        subtitle: Text(
          "Wholes: ${safeDouble(empData['totalWholesQty'])}, "
        ),
        children: [
          ...lotMarkSummaries.values.map<Widget>((lot) {
            return buildLotTable(safeMap(lot));
          }).toList(),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchReport();
  }

  @override
  Widget build(BuildContext context) {
    double overallWholes = 0;


    final employees = safeList(reportData?['employees']);

    for (var emp in employees) {
      final e = safeMap(emp);
      overallWholes += safeDouble(e['totalWholesQty']);

    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Grading Report"),
        actions: [
          TextButton.icon(
            onPressed: () => pickDate(context),
            icon: const Icon(Icons.calendar_today, color: Colors.white),
            label: Text(
              DateFormat('yyyy-MM-dd').format(selectedDate),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : reportData == null
              ? const Center(child: Text("No report data"))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // OVERALL
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Overall Summary",
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold)),
                            Text("Total Wholes: $overallWholes"),
                     
                          ],
                        ),
                      ),
                    ),

                    // EMPLOYEES
                    ...employees.map<Widget>((e) {
                      return buildEmployeeTable(safeMap(e));
                    }).toList(),
                  ],
                ),
    );
  }
}