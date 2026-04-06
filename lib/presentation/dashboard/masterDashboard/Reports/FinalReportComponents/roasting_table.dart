import 'package:flutter/material.dart';
import 'report_table_helpers.dart';

class RoastingTable extends StatelessWidget {
  final Map<String, dynamic> report;

  const RoastingTable({
    super.key,
    required this.report,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> roastingList = report["roasting"] ?? [];

    if (roastingList.isEmpty) {
      return const SizedBox();
    }

    double totalRoastedSum = 0.0;

    final rows = roastingList.map<TableRow>((r) {
      final double totalRoasted =
          double.tryParse(r["totalRoasted"]?.toString() ?? "0") ?? 0;
      totalRoastedSum += totalRoasted;

      return ReportTableHelpers.dataRow([
        _buildCell(r["date"] ?? '-'),
        _buildCell(r["lotMark"] ?? '-'),
        _buildCell(r["origin"] ?? '-'),
        _buildCell(r["sizeRange"] ?? '-'),
        _buildCell(r["roasterName"] ?? '-'),
        _buildCell(r["cookingTime"] ?? '-'),
        _buildCell(r["roastingDuration"] ?? '-'),
        _buildCell(r["soackingMoisture"] ?? '-'),
        _buildCell(r["moistureAfterRoasting"] ?? '-'),
        _buildNumericCell(totalRoasted),
        _buildCell(r["status"] ?? '-'),
        _buildCell(r["employee"]?["employee_name"] ?? '-'),
        _buildNoteCell(r["note"] ?? '-'),
      ]);
    }).toList();

    // Total Row
    rows.add(
      ReportTableHelpers.subTotalRow([
        "",
        "",
        "",
        "",
        "",
        "",
        "",
        "",
        "",
        totalRoastedSum.toStringAsFixed(0),
        "",
        "",
        "",
      ]),
    );

    return ReportTableHelpers.sectionTitle(
      "ROASTING",
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ReportTableHelpers.buildTable(
          [
            "Date",
            "Lot Mark",
            "Origin",
            "Size Range",
            "Roaster Name",
            "Cooking Time",
            "Roasting Duration",
            "Soaking Moisture",
            "Moisture After Roasting",
            "Total Roasted",
            "Status",
            "Employee",
            "Note"
          ],
          rows,
        ),
      ),
    );
  }

  // Normal text cell with auto wrap
  Widget _buildCell(String text, {Alignment alignment = Alignment.centerLeft}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14),
        textAlign: alignment == Alignment.centerRight ? TextAlign.right : TextAlign.left,
        softWrap: true,
        overflow: TextOverflow.visible,
      ),
    );
  }

  // Numeric cell (right aligned)
  Widget _buildNumericCell(dynamic value) {
    final String text = (value is num)
        ? value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1)
        : value.toString();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14),
        textAlign: TextAlign.right,
        softWrap: true,
      ),
    );
  }

  // Note cell - Fixed width + vertical scroll for long text
  Widget _buildNoteCell(String text) {
    return SizedBox(
      width: 220, // Fixed width for Note column
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Text(
            text,
            style: const TextStyle(fontSize: 14),
            softWrap: true,
            overflow: TextOverflow.visible,
          ),
        ),
      ),
    );
  }
}