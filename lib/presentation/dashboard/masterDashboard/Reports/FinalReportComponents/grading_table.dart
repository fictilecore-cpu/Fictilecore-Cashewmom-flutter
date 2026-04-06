import 'package:flutter/material.dart';
import 'report_table_helpers.dart';

class GradingTable extends StatelessWidget {
  final Map<String, dynamic> report;

  const GradingTable({
    super.key,
    required this.report,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> list =
        (report["grading"] ?? []) as List<dynamic>;

    if (list.isEmpty) {
      return const SizedBox();
    }

    double totalWholes = 0.0;
    double totalBroken = 0.0;
    double totalRejection = 0.0;

    final List<TableRow> rows = list.map<TableRow>((g) {
      final wholesQty = _toDouble(g["wholesGradingQty"]);
      final brokenQty = _toDouble(g["brokenGradingQty"]);
      final rejection = _toDouble(g["rejection"]);

      totalWholes += wholesQty;
      totalBroken += brokenQty;
      totalRejection += rejection;

      return ReportTableHelpers.dataRow([
        _cell(_text(g["date"])),
        _cell(_text(g["lotMark"])),

        _cell(_text(g["wholesGrading"])),
        _cellNum(wholesQty),

        _cell(_text(g["brokenGrading"])),
        _cellNum(brokenQty),

        _cellNum(rejection),

        _cell(_getEmployeeName(g["employee"])),
        _cell(_text(g["note"])),
      ]);
    }).toList();

    // ✅ TOTAL ROW
    rows.add(
      ReportTableHelpers.subTotalRow([
        "",
        "TOTAL",
        "",
        totalWholes.toStringAsFixed(2),
        "",
        totalBroken.toStringAsFixed(2),
        totalRejection.toStringAsFixed(2),
        "",
        "",
      ]),
    );

    return ReportTableHelpers.sectionTitle(
      "GRADING",
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ReportTableHelpers.buildTable(
          const [
            "Date",
            "Lot",
            "Wholes Grade",
            "Wholes Qty",
            "Broken Grade",
            "Broken Qty",
            "Rejection",
            "Employee",
            "Note",
          ],
          rows,
        ),
      ),
    );
  }

  // ================================
  // 🔹 HELPERS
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

  String _getEmployeeName(dynamic emp) {
    if (emp == null) return '-';
    return emp["employee_name"] ?? '-';
  }

  // ================================
  // 🔹 CELL BUILDERS
  // ================================

  Widget _cell(String text) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(text),
    );
  }

  Widget _cellNum(double value) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        value.toStringAsFixed(2),
        textAlign: TextAlign.right,
      ),
    );
  }
}