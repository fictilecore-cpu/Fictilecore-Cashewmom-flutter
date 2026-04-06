import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io' show File;
import 'package:universal_html/html.dart' as html;

class ReportExporter {
  // Private helper to safely get percentage
  static String _getPercentage(dynamic value) {
    if (value == null) return '-';
    final num? numVal = num.tryParse(value.toString());
    return numVal != null ? '${numVal.toStringAsFixed(2)}%' : value.toString();
  }

  static Future<void> exportFinalReportExcel({
    required BuildContext context,
    required Map<String, dynamic> report,
    required String lotMark,
  }) async {
    try {
      final excel = Excel.createExcel();
      final sheet = excel['Final Report'];
      int rowIndex = 0;

      final headerStyle = CellStyle(
        bold: true,
        backgroundColorHex: "#D3D3D3",
        fontColorHex: "#000000",
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
      );

      final subTotalStyle = CellStyle(
        bold: true,
        backgroundColorHex: "#EFEFEF",
        fontColorHex: "#000000",
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
      );

      final defaultStyle = CellStyle();

      void addRow(List<dynamic> values, {CellStyle? style}) {
        for (int col = 0; col < values.length; col++) {
          final cellIndex = CellIndex.indexByColumnRow(
            columnIndex: col,
            rowIndex: rowIndex,
          );
          sheet.cell(cellIndex)
            ..value = values[col] ?? ''
            ..cellStyle = style ?? defaultStyle;
        }
        rowIndex++;
      }

      // Main Header
      addRow(['Final Report'], style: headerStyle);
      addRow(['Lot Number', report['printName'] ?? lotMark]);
      addRow([]);

      // ==================== CALIBRATION ====================
      addRow(['CALIBRATION'], style: headerStyle);
      addRow(['Date', 'Origin', 'Size', 'Bags', 'Qty', '%', 'Count/Kg'], style: headerStyle);

      double calTotal = 0;
      final calList = report['calibration'] as List? ?? [];
      for (final item in calList) {
        final qty = (item['productionQty'] as num?)?.toDouble() ?? 0.0;
        calTotal += qty;
        addRow([
          item['date'] ?? '-',
          item['origin'] ?? '-',
          item['sizeRange'] ?? '-',
          item['noOfBags'] ?? '-',
          item['productionQty'] ?? 0,
          _getPercentage(item['percentage']),
          item['countPerKg'] ?? '-',
        ]);
      }
      addRow(['', '', 'TOTAL', '', calTotal, '', ''], style: subTotalStyle);
      addRow([]);

      // ==================== ROASTING ====================
      addRow(['ROASTING'], style: headerStyle);
      addRow([
        'Date', 'Origin', 'Size', 'Roaster', 'Cooking Time', 'Roast Duration',
        'Soaking Moisture', 'Moisture After', 'Total Roasted', 'Cutting Line'
      ], style: headerStyle);

      double roastTotal = 0;
      final roastList = report['roasting'] as List? ?? [];
      for (final item in roastList) {
        final tr = double.tryParse(item['totalRoasted']?.toString() ?? '0') ?? 0.0;
        roastTotal += tr;
        addRow([
          item['date'] ?? '-',
          item['origin'] ?? '-',
          item['sizeRange'] ?? '-',
          item['roasterName'] ?? '-',
          item['cookingTime'] ?? '-',
          item['roastingDuration'] ?? '-',
          item['soackingMoisture'] ?? '-',
          item['moistureAfterRoasting'] ?? '-',
          tr,
          item['cuttingLine'] ?? '-',
        ]);
      }
      addRow(['', '', '', '', '', '', '', 'TOTAL', roastTotal, ''], style: subTotalStyle);
      addRow([]);

      // ==================== SHELLING ====================
      addRow(['SHELLING'], style: headerStyle);
      addRow([
        'Date', 'Origin', 'Size', 'Wholes', 'Broken', 'Rejection', 'Uncut', 'Partly'
      ], style: headerStyle);

      double shWholes = 0, shBroken = 0, shRej = 0, shUncut = 0, shPartly = 0;
      final shellList = report['shelling'] as List? ?? [];
      for (final item in shellList) {
        shWholes += (item['wholes'] as num?)?.toDouble() ?? 0;
        shBroken += (item['broken'] as num?)?.toDouble() ?? 0;
        shRej += (item['rejection'] as num?)?.toDouble() ?? 0;
        shUncut += (item['uncut'] as num?)?.toDouble() ?? 0;
        shPartly += (item['partly'] as num?)?.toDouble() ?? 0;

        addRow([
          item['date'] ?? '-',
          item['origin'] ?? '-',
          item['sizeRange'] ?? '-',
          item['wholes'] ?? 0,
          item['broken'] ?? 0,
          item['rejection'] ?? 0,
          item['uncut'] ?? 0,
          item['partly'] ?? 0,
        ]);
      }
      addRow(['', 'TOTAL', '', shWholes, shBroken, shRej, shUncut, shPartly], style: subTotalStyle);
      addRow([]);

      // ==================== BORMA ====================
      addRow(['BORMA'], style: headerStyle);
      addRow(['Date', 'Origin', 'Size', 'Temp', 'Duration', 'Kernel Moisture', 'Wholes', 'Brokens'], style: headerStyle);

      double boWholes = 0, boBrokens = 0;
      final bormaList = report['borma'] as List? ?? [];
      for (final item in bormaList) {
        boWholes += (item['aftrBormaWholes'] as num?)?.toDouble() ?? 0;
        boBrokens += (item['aftrBormaBrokens'] as num?)?.toDouble() ?? 0;

        addRow([
          item['date'] ?? '-',
          item['origin'] ?? '-',
          item['sizeRange'] ?? '-',
          item['bormaTemperature'] ?? '-',
          item['bormaTimeDuration'] ?? '-',
          item['afterBormaKernelMoisture'] ?? '-',
          item['aftrBormaWholes'] ?? 0,
          item['aftrBormaBrokens'] ?? 0,
        ]);
      }
      addRow(['', 'TOTAL', '', '', '', '', boWholes, boBrokens], style: subTotalStyle);
      addRow([]);

      // ==================== PEELING ====================
      addRow(['PEELING'], style: headerStyle);
      addRow(['Date', 'Origin', 'Size', 'WW Peeled', 'Broken', 'Rejection', 'Husk'], style: headerStyle);

      double peelPeeled = 0, peelBroken = 0, peelRej = 0, peelHusk = 0;
      final peelList = report['peeling'] as List? ?? [];
      for (final item in peelList) {
        peelPeeled += (item['wwPeeledKgs'] as num?)?.toDouble() ?? 0;
        peelBroken += (item['brokenAfterPeeling'] as num?)?.toDouble() ?? 0;
        peelRej += (item['rejectionAfterPeeled'] as num?)?.toDouble() ?? 0;
        peelHusk += (item['husk'] as num?)?.toDouble() ?? 0;

        addRow([
          item['date'] ?? '-',
          item['origin'] ?? '-',
          item['sizeRange'] ?? '-',
          item['wwPeeledKgs'] ?? 0,
          item['brokenAfterPeeling'] ?? 0,
          item['rejectionAfterPeeled'] ?? 0,
          item['husk'] ?? 0,
        ]);
      }
      addRow(['', 'TOTAL', peelPeeled, peelBroken, peelRej, peelHusk], style: subTotalStyle);
      addRow([]);

      // ==================== GRADING ====================
      addRow(['GRADING'], style: headerStyle);
      addRow(['Date', 'Wholes Grade', 'Wholes Qty', 'Broken Grade', 'Broken Qty'], style: headerStyle);

      double grWholes = 0, grBroken = 0;
      final gradList = report['grading'] as List? ?? [];
      for (final item in gradList) {
        grWholes += (item['wholesGradingQty'] as num?)?.toDouble() ?? 0;
        grBroken += (item['brokenGradingQty'] as num?)?.toDouble() ?? 0;

        addRow([
          item['date'] ?? '-',
          item['wholesGrading'] ?? '-',
          item['wholesGradingQty'] ?? 0,
          item['brokenGrading'] ?? '-',
          item['brokenGradingQty'] ?? 0,
        ]);
      }
      addRow(['', 'TOTAL', grWholes, '', grBroken], style: subTotalStyle);

      // Save File
      final bytes = excel.encode();
      if (bytes == null) throw Exception('Failed to encode Excel file');

      final fileName = 'Final_Report_$lotMark.xlsx';

      if (kIsWeb) {
        final blob = html.Blob([bytes], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)..setAttribute('download', fileName)..click();
        html.Url.revokeObjectUrl(url);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Excel file downloaded')),
          );
        }
      } else {
        final dir = await getApplicationDocumentsDirectory();
        final path = '${dir.path}/$fileName';
        final file = File(path);
        await file.writeAsBytes(bytes);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Excel saved at: $path')),
          );
          await Share.shareXFiles([XFile(path)], text: 'Final Lot Report - $lotMark');
        }
      }
    } catch (e) {
      debugPrint('Export failed: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }
}