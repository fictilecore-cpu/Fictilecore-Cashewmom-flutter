import 'package:flutter/material.dart';
// Enhanced version
class ReportHeader extends StatelessWidget {
  final Map<String, dynamic>? report;
  final String lotMark;

  const ReportHeader({super.key, required this.report, required this.lotMark});

  @override
  Widget build(BuildContext context) {
    final String lotNumber = report?['printName'] ?? lotMark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Final Report",
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Text("Lot Number :", style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(width: 8),
            Text(lotNumber, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        if (report?['date'] != null) ...[
          const SizedBox(height: 6),
          Text("Date: ${report!['date']}"),
        ],
        const Divider(thickness: 2, height: 40),
      ],
    );
  }
}