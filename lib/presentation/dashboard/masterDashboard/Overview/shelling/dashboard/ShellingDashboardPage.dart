import 'dart:convert';
import 'package:cashewmom/state/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../shelling_summary_response.dart';// adjust path if needed

class ShellingDashboardPage extends StatefulWidget {
  const ShellingDashboardPage({super.key});

  @override
  State<ShellingDashboardPage> createState() => _ShellingDashboardPageState();
}

class _ShellingDashboardPageState extends State<ShellingDashboardPage> {
  static const String baseUrl = 'https://fictilecore.com/api';

  late DateTime selectedDate;
  late Future<ShellingSummaryResponse> summaryFuture;

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now();
    _loadData();
  }

  void _loadData() {
    final tenantId =
        Provider.of<AuthProvider>(context, listen: false).tenantId;

    summaryFuture = _fetchShellingSummary(
      tenantId!,
      DateFormat('yyyy-MM-dd').format(selectedDate),
    );
  }

  Future<ShellingSummaryResponse> _fetchShellingSummary(
    int tenantId,
    String date,
  ) async {
    final url =
        '$baseUrl/shelling-reports/tenant/$tenantId/date/$date';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception('Failed to load shelling data');
    }

    return ShellingSummaryResponse.fromJson(
      jsonDecode(response.body),
    );
  }

  void _changeDate(int days) {
    setState(() {
      selectedDate = selectedDate.add(Duration(days: days));
      _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('dd MMM yyyy').format(selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shelling Dashboard'),
      ),
      body: Column(
        children: [
          /// DATE SELECTOR
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _changeDate(-1),
                ),
                Text(
                  dateLabel,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _changeDate(1),
                ),
              ],
            ),
          ),

          /// DATA VIEW
          Expanded(
            child: FutureBuilder<ShellingSummaryResponse>(
              future: summaryFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(snapshot.error.toString()),
                  );
                }

                final data = snapshot.data!;
                return _ShellingContent(data: data);
              },
            ),
          ),
        ],
      ),
    );
  }
}
class _ShellingContent extends StatelessWidget {
  final ShellingSummaryResponse data;

  const _ShellingContent({required this.data});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        /// TOTAL SHELLED
        Card(
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'Total Shelled',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  data.totalShelledSum.toStringAsFixed(0),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        /// CUTTING LINE TOTALS
        const Text(
          'Cutting Line Wise Total',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        Wrap(
          spacing: 8,
          children: data.cuttingLineWiseTotalRoasted.entries.map((e) {
            return Chip(
              label: Text('${e.key}: ${e.value.toStringAsFixed(0)}'),
            );
          }).toList(),
        ),

        const SizedBox(height: 20),

        /// REPORTS
        const Text(
          'Reports',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        ...data.reports.map((r) {
          return Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lot: ${r.lotMark}  (${r.origin.toUpperCase()})',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('Size: ${r.sizeRange}'),
                  const Divider(),
                  _row('Wholes', r.wholes),
                  _row('Broken', r.broken),
                  _row('Rejection', r.rejection),
                  _row('Uncut', r.uncut),
                  _row('Partly', r.partly),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _row(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value.toStringAsFixed(0),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
