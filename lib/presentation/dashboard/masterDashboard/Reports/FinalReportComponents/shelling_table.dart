import 'package:flutter/material.dart';
import 'report_table_helpers.dart';

class ShellingTable extends StatelessWidget {
  final Map<String, dynamic> report;

  const ShellingTable({
    super.key,
    required this.report,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> list =
        (report["shelling"] ?? []) as List<dynamic>;

    if (list.isEmpty) {
      return const SizedBox();
    }

    double totalWholes = 0.0;
    double totalBroken = 0.0;
    double totalRejection = 0.0;
    double totalUncut = 0.0;
    double totalPartly = 0.0;
    double totalWbr = 0.0;
    double totalUp = 0.0;

    final List<TableRow> rows = list.map<TableRow>((s) {
      final wholes = _toDouble(s["wholes"]);
      final broken = _toDouble(s["broken"]);
      final rejection = _toDouble(s["rejection"]);
      final uncut = _toDouble(s["uncut"]);
      final partly = _toDouble(s["partly"]);
      final wbrTotal = _toDouble(s["wbrTotal"]);
      final upTotal = _toDouble(s["upTotal"]);

      totalWholes += wholes;
      totalBroken += broken;
      totalRejection += rejection;
      totalUncut += uncut;
      totalPartly += partly;
      totalWbr += wbrTotal;
      totalUp += upTotal;

      return ReportTableHelpers.dataRow([
        _cell(_text(s["date"])),
        _cell(_text(s["lotMark"])),
        _cell(_text(s["origin"])),
        _cell(_text(s["sizeRange"])),

        _cellNum(wholes),
        _cellNum(broken),
        _cellNum(rejection),
        _cellNum(uncut),
        _cellNum(partly),

        _cellNum(wbrTotal),
        _cellNum(upTotal),

        _cellPercent(s["wholesCent"]),
        _cellPercent(s["brokenCent"]),
        _cellPercent(s["rejectionCent"]),

        _cell(_text(s["status"])),
        _cell(_getEmployeeName(s["employee"])),
        _cell(_text(s["note"])),
      ]);
    }).toList();

    // ✅ TOTAL ROW
    rows.add(
      ReportTableHelpers.subTotalRow([
        "",
        "TOTAL",
        "",
        "",
        totalWholes.toStringAsFixed(2),
        totalBroken.toStringAsFixed(2),
        totalRejection.toStringAsFixed(2),
        totalUncut.toStringAsFixed(2),
        totalPartly.toStringAsFixed(2),
        totalWbr.toStringAsFixed(2),
        totalUp.toStringAsFixed(2),
        "", "", "",
        "", "", ""
      ]),
    );

    return ReportTableHelpers.sectionTitle(
      "SHELLING",
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ReportTableHelpers.buildTable(
          const [
            "Date",
            "Lot",
            "Origin",
            "Size",
            "Wholes",
            "Broken",
            "Rejection",
            "Uncut",
            "Partly",
            "W+B+R Total",
            "Uncut&Partly Total",
            "Wholes %",
            "Broken %",
            "Rejection %",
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
  // 🔹 CELL BUILDERS (FIXED ISSUE)
  // ================================

  Widget _cell(String text) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        textAlign: TextAlign.left,
      ),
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

  Widget _cellPercent(dynamic value) {
    final v = _toDouble(value);
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        v == 0 ? "-" : "${v.toStringAsFixed(2)}%",
        textAlign: TextAlign.right,
      ),
    );
  }
}