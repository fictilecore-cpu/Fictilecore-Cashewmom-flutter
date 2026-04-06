import 'package:flutter/material.dart';
import 'report_table_helpers.dart';

class BormaTable extends StatelessWidget {
  final Map<String, dynamic> report;

  const BormaTable({
    super.key,
    required this.report,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> bormaList = report["borma"] ?? [];

    if (bormaList.isEmpty) {
      return const SizedBox();
    }

    double totalAftrWholes = 0.0;
    double totalAftrBrokens = 0.0;
    double totalShortWholes = 0.0;
    double totalShortBrokens = 0.0;

    final rows = bormaList.map<TableRow>((b) {
      totalAftrWholes += (b["aftrBormaWholes"] ?? 0).toDouble();
      totalAftrBrokens += (b["aftrBormaBrokens"] ?? 0).toDouble();
      totalShortWholes += (b["shortWholes"] ?? 0).toDouble();
      totalShortBrokens += (b["shortBrokens"] ?? 0).toDouble();

      return ReportTableHelpers.dataRow([
        _buildCell(b["date"] ?? '-'),
        _buildCell(b["lotMark"] ?? '-'),
        _buildCell(b["origin"] ?? '-'),
        _buildCell(b["sizeRange"] ?? '-'),
        _buildCell(b["bormaTemperature"] ?? '-'),
        _buildCell(b["bormaTimeDuration"] ?? '-'),
        _buildCell(b["afterBormaKernelMoisture"] ?? '-'),
        _buildNumericCell(b["aftrBormaWholes"] ?? 0),
        _buildNumericCell(b["aftrBormaBrokens"] ?? 0),
        _buildNumericCell(b["shortWholes"] ?? 0),
        _buildNumericCell(b["shortBrokens"] ?? 0),
        _buildCell(b["status"] ?? '-'),
        _buildCell(b["employee"]?["employee_name"] ?? '-'),
        _buildNoteCell(b["note"] ?? '-'),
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
        totalAftrWholes.toStringAsFixed(1),
        totalAftrBrokens.toStringAsFixed(1),
        totalShortWholes.toStringAsFixed(1),
        totalShortBrokens.toStringAsFixed(1),
        "",
        "",
        "",
      ]),
    );

    return ReportTableHelpers.sectionTitle(
      "BORMA",
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ReportTableHelpers.buildTable(
          [
            "Date",
            "Lot Mark",
            "Origin",
            "Size Range",
            "Temperature",
            "Duration",
            "Moisture %",
            "Aftr Wholes",
            "Aftr Brokens",
            "Short Wholes",
            "Short Brokens",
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
    final String text = value is num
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

  // Note cell with fixed width + vertical scroll for long text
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