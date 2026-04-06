import 'package:flutter/material.dart';

class ReportTableHelpers {
  static Widget sectionTitle(String title, Widget table) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        table,
      ],
    );
  }

  static Widget buildTable(List<String> headers, List<TableRow> rows) {
    return Table(
      border: TableBorder.all(color: Colors.black),
      defaultColumnWidth: const FixedColumnWidth(145),
      children: [
        headerRow(headers),
        ...rows,
      ],
    );
  }

  static TableRow headerRow(List<String> cells) {
    return TableRow(
      decoration: const BoxDecoration(color: Colors.grey),
      children: cells.map((c) => tableCell(c, isHeader: true)).toList(),
    );
  }

  static TableRow dataRow(List<dynamic> cells) {
    return TableRow(
      children: cells.map((c) => tableCell(c)).toList(),
    );
  }

  static TableRow subTotalRow(List<dynamic> cells) {
    return TableRow(
      decoration: const BoxDecoration(color: Color(0xFFEFEFEF)),
      children: cells.map((c) => tableCell(c, isHeader: true)).toList(),
    );
  }

  // ✅ FIXED: supports both Widget & String
  static Widget tableCell(dynamic content, {bool isHeader = false}) {
    if (content is Widget) {
      return content; // 🔥 IMPORTANT FIX
    }

    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        content?.toString() ?? "-",
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}