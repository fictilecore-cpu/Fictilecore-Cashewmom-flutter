import 'package:flutter/material.dart';
import 'report_table_helpers.dart';

class PeelingTable extends StatelessWidget {
  final Map<String, dynamic> report;

  const PeelingTable({
    super.key,
    required this.report,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> list =
        (report["peeling"] ?? []) as List<dynamic>;

    if (list.isEmpty) {
      return const SizedBox();
    }

    double totalPeeled = 0.0;
    double totalAddTest = 0.0;
    double totalUnPeeled = 0.0;
    double totalBroken = 0.0;
    double totalSauPl = 0.0;
    double totalRejection = 0.0;
    double totalHusk = 0.0;

    final List<TableRow> rows = list.map<TableRow>((p) {
      final peeled = _toDouble(p["wwPeeledKgs"]);
      final addTest = _toDouble(p["addTestKgs"]);
      final unPeeled = _toDouble(p["unPeeledKgs"]);
      final broken = _toDouble(p["brokenAfterPeeling"]);
      final sauPl = _toDouble(p["sauPl"]);
      final rejection = _toDouble(p["rejectionAfterPeeled"]);
      final husk = _toDouble(p["husk"]);

      totalPeeled += peeled;
      totalAddTest += addTest;
      totalUnPeeled += unPeeled;
      totalBroken += broken;
      totalSauPl += sauPl;
      totalRejection += rejection;
      totalHusk += husk;

      return ReportTableHelpers.dataRow([
        _cell(_text(p["date"])),
        _cell(_text(p["lotMark"])),
        _cell(_text(p["origin"])),
        _cell(_text(p["sizeRange"])),

        _cellNum(peeled),
        _cellNum(addTest),
        _cellNum(unPeeled),
        _cellNum(broken),
        _cellNum(sauPl),
        _cellNum(rejection),
        _cellNum(husk),

        _cell(_text(p["status"])),
        _cell(_getEmployeeName(p["employee"])),
        _cell(_text(p["note"])),
      ]);
    }).toList();

    // ✅ TOTAL ROW (must match column count)
    rows.add(
      ReportTableHelpers.subTotalRow([
        "",
        "TOTAL",
        "",
        "",
        totalPeeled.toStringAsFixed(2),
        totalAddTest.toStringAsFixed(2),
        totalUnPeeled.toStringAsFixed(2),
        totalBroken.toStringAsFixed(2),
        totalSauPl.toStringAsFixed(2),
        totalRejection.toStringAsFixed(2),
        totalHusk.toStringAsFixed(2),
        "",
        "",
        "",
      ]),
    );

    return ReportTableHelpers.sectionTitle(
      "PEELING",
      SingleChildScrollView(
        scrollDirection: Axis.horizontal, // ✅ IMPORTANT
        child: ReportTableHelpers.buildTable(
          const [
            "Date",
            "Lot",
            "Origin",
            "Size",
            "WW Peeled",
            "Add Test",
            "UnPeeled",
            "Broken",
            "Sau Pl",
            "Rejection",
            "Husk",
            "Status",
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