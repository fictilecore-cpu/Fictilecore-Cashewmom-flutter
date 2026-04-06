import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class PeelingdashboardPage extends StatefulWidget {
  const PeelingdashboardPage({super.key});

  @override
  State<PeelingdashboardPage> createState() => _PeelingdashboardPageState();
}

class _PeelingdashboardPageState extends State<PeelingdashboardPage> {
  DateTime selectedDate = DateTime.now();

  bool isLoading = true;
  Map<String, dynamic>? dashboardData;

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    setState(() => isLoading = true);

    final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);
    final url = Uri.parse(
      'https://fictilecore.com/api/peeling-reports/tenant/1/date/$formattedDate',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        dashboardData = jsonDecode(response.body);
      } else {
        dashboardData = null;
      }
    } catch (e) {
      dashboardData = null;
    }

    setState(() => isLoading = false);
  }

  void changeDate(int days) {
    selectedDate = selectedDate.add(Duration(days: days));
    fetchDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peeling Dashboard'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : dashboardData == null
              ? const Center(child: Text('No data available'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _dateSelector(),
                      const SizedBox(height: 16),
                      _summaryCard(),
                      const SizedBox(height: 16),
                      _cuttingLineCard(),
                      const SizedBox(height: 16),
                      _reportsTable(),
                    ],
                  ),
                ),
    );
  }

  // 📅 Date Selector with arrows
  Widget _dateSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_left),
          onPressed: () => changeDate(-1),
        ),
        Text(
          DateFormat('dd MMM yyyy').format(selectedDate),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        IconButton(
          icon: const Icon(Icons.arrow_right),
          onPressed: () => changeDate(1),
        ),
      ],
    );
  }

  // 📊 Summary
  Widget _summaryCard() {
    return Card(
      child: ListTile(
        title: const Text('Total Peeling Sum'),
        trailing: Text(
          dashboardData!['totalPeelingSum'].toString(),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // 🏭 Cutting Line Wise Totals
  Widget _cuttingLineCard() {
    final Map<String, dynamic> lines =
        dashboardData!['cuttingLineWiseTotalRoasted'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cutting Line Wise Total Roasted',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            ...lines.entries.map(
              (e) => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Lot ${e.key}'),
                  Text(e.value.toString()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 📋 Reports Table
Widget _reportsTable() {
  final List reports = dashboardData!['reports'] ?? [];

  if (reports.isEmpty) {
    return const Center(child: Text('No reports found'));
  }

  return Card(
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Lot')),
          DataColumn(label: Text('Origin')),
          DataColumn(label: Text('Size')),
          DataColumn(label: Text('WW Peeled')),
          DataColumn(label: Text('Unpeeled')),
          DataColumn(label: Text('Broken')),
          DataColumn(label: Text('Husk')),
          DataColumn(label: Text('Employee')),
        ],
        rows: reports.map<DataRow>((r) {
          return DataRow(cells: [
            DataCell(Text(r['lotMark']?.toString() ?? '-')),
            DataCell(Text(r['origin']?.toString() ?? '-')),
            DataCell(Text(r['sizeRange']?.toString() ?? '-')),
            DataCell(Text((r['wwPeeledKgs'] ?? 0).toString())),
            DataCell(Text((r['unPeeledKgs'] ?? 0).toString())),
            DataCell(Text((r['brokenAfterPeeling'] ?? 0).toString())),
            DataCell(Text((r['husk'] ?? 0).toString())),
            DataCell(Text(r['employeeName']?.toString() ?? '-')),
          ]);
        }).toList(),
      ),
    ),
  );
}

}
