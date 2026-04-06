import 'package:flutter/material.dart';
import 'report_table_helpers.dart';

class CalibrationTable extends StatelessWidget {
  final Map<String, dynamic> report;

  const CalibrationTable({
    super.key,
    required this.report,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> calibrations =
        (report["calibration"] ?? []) as List<dynamic>;

    if (calibrations.isEmpty) {
      return const SizedBox();
    }

    double totalQty = 0.0;

    final List<TableRow> rows = calibrations.map<TableRow>((c) {
      final qty = _toDouble(c["productionQty"]);
      totalQty += qty;

      return ReportTableHelpers.dataRow([
        _buildCell(_text(c["date"])),
        _buildCell(_text(c["lotMark"])),
        _buildCell(_text(c["sizeRange"])),
        _buildCell(_text(c["origin"])),

        // ✅ Right aligned numeric column
        _buildCell(
          qty.toStringAsFixed(2),
          alignment: Alignment.centerRight,
        ),

        _buildCell(
          _text(c["countPerKg"]),
          alignment: Alignment.centerRight,
        ),

        _buildCell(_text(c["status"])),

        // ✅ Safe employee parsing
        _buildCell(_getEmployeeName(c["employee"])),

        _buildNoteCell(_text(c["note"])),
      ]);
    }).toList();

    // ✅ TOTAL ROW
    rows.add(
      ReportTableHelpers.subTotalRow([
        "",
        "",
        "",
        "TOTAL",
        totalQty.toStringAsFixed(2),
        "",
        "",
        "",
        "",
      ]),
    );

    return ReportTableHelpers.sectionTitle(
      "CALIBRATION",
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ReportTableHelpers.buildTable(
          const [
            "Date",
            "Lot Mark",
            "Size Range",
            "Origin",
            "Production Qty",
            "Count/Kg",
            "Status",
            "Employee",
            "Note"
          ],
          rows,
        ),
      ),
    );
  }

  // ================================
  // 🔹 SAFE HELPERS
  // ================================

  String _text(dynamic value) {
    if (value == null) return '-';
    if (value.toString().trim().isEmpty) return '-';
    return value.toString();
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  String _getEmployeeName(dynamic employee) {
    if (employee is Map && employee["employee_name"] != null) {
      return employee["employee_name"].toString();
    }
    return '-';
  }

  // ================================
  // 🔹 UI BUILDERS
  // ================================

  Widget _buildCell(
    String text, {
    Alignment alignment = Alignment.centerLeft,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14),
        textAlign: alignment == Alignment.centerRight
            ? TextAlign.right
            : TextAlign.left,
        softWrap: true,
      ),
    );
  }

  // ✅ Better Note Cell (No inner scroll = smooth UI)
  Widget _buildNoteCell(String text) {
    return SizedBox(
      width: 220,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Text(
          text,
          style: const TextStyle(fontSize: 14),
          softWrap: true,
        ),
      ),
    );
  }
}