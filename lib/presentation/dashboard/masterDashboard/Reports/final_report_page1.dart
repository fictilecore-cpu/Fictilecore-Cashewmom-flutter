// import 'package:cashewmom/core/services/api_service.dart';
// import 'package:flutter/foundation.dart' show kIsWeb;
// import 'package:flutter/material.dart';
// import 'package:excel/excel.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:share_plus/share_plus.dart';
// import 'dart:io' show File; // mobile only
// import 'package:universal_html/html.dart' as html; // web only

// class FinalReportScreen extends StatefulWidget {
//   final int tenantId;
//   final String lotMark;

//   const FinalReportScreen({
//     super.key,
//     required this.tenantId,
//     required this.lotMark,
//   });

//   @override
//   State<FinalReportScreen> createState() => _FinalReportScreenState();
// }

// class _FinalReportScreenState extends State<FinalReportScreen> {
//   final ApiService apiService = ApiService();

//   Map<String, dynamic>? report;
//   bool loading = true;

//   @override
//   void initState() {
//     super.initState();
//     fetchReport();
//   }

//   Future<void> fetchReport() async {
//     try {
//       final data = await apiService.fetchFinalReport(
//         lotMark: widget.lotMark,
//         tenantId: widget.tenantId,
//       );
//       if (mounted) {
//         setState(() {
//           report = data;
//           loading = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() => loading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to load report: $e')),
//         );
//       }
//     }
//   }

//   Future<void> exportFinalReportExcel() async {
//     if (report == null) return;

//     try {
//       final excel = Excel.createExcel();
//       final sheet = excel['Final Report'];

//       int rowIndex = 0;

//       // Cell styles
//       // Cell styles
//       final headerStyle = CellStyle(
//         bold: true,
//         backgroundColorHex: "#D3D3D3",
//         fontColorHex: "#000000",
//         horizontalAlign: HorizontalAlign.Center,
//         verticalAlign: VerticalAlign.Center,
//       );

//       final subTotalStyle = CellStyle(
//         bold: true,
//         backgroundColorHex: "#EFEFEF",
//         fontColorHex: "#000000",
//         horizontalAlign: HorizontalAlign.Center,
//         verticalAlign: VerticalAlign.Center,
//       );

//       final defaultStyle = CellStyle(
//           // borders are automatically applied by the Excel package
//           );

//       // Helper to add a row with styling
//       void addRow(List<dynamic> values, {CellStyle? style}) {
//         for (int col = 0; col < values.length; col++) {
//           final cellIndex = CellIndex.indexByColumnRow(
//             columnIndex: col,
//             rowIndex: rowIndex,
//           );
//           final val = values[col];

//           sheet.cell(cellIndex)
//             ..value = val ?? ''
//             ..cellStyle = style ?? defaultStyle;
//         }
//         rowIndex++;
//       }

//       // Header
//       addRow(['Final Report'], style: headerStyle);
//       addRow(['Lot Number', report?['printName'] ?? widget.lotMark]);
//       addRow([]);

//       // ────────────────────────────────
//       // CALIBRATION
//       // ────────────────────────────────
//       addRow(['CALIBRATION'], style: headerStyle);
//       addRow(['Date', 'Origin', 'Size', 'Bags', 'Qty', '%', 'Count/Kg'],
//           style: headerStyle);

//       double calTotal = 0;
//       final calList = report!['calibration'] as List? ?? [];
//       for (final item in calList) {
//         final qty = (item['productionQty'] as num?)?.toDouble() ?? 0.0;
//         calTotal += qty;

//         addRow([
//           item['date'],
//           item['origin'],
//           item['sizeRange'],
//           item['noOfBags'],
//           item['productionQty'],
//           item['percentage'],
//           item['countPerKg'],
//         ]);
//       }
//       addRow(['', '', 'TOTAL', '', calTotal, '', ''], style: subTotalStyle);
//       addRow([]);

//       // ────────────────────────────────
//       // ROASTING
//       // ────────────────────────────────
//       addRow(['ROASTING'], style: headerStyle);
//       addRow([
//         'Date',
//         'Origin',
//         'Size',
//         'Roaster',
//         'Cooking Time',
//         'Roast Duration',
//         'Soaking Moisture',
//         'Moisture After',
//         'Total Roasted',
//         'Cutting Line',
//       ], style: headerStyle);

//       double roastTotal = 0;
//       final roastList = report!['roasting'] as List? ?? [];
//       for (final item in roastList) {
//         final tr =
//             double.tryParse(item['totalRoasted']?.toString() ?? '0') ?? 0.0;
//         roastTotal += tr;
//         addRow([
//           item['date'],
//           item['origin'],
//           item['sizeRange'],
//           item['roasterName'],
//           item['cookingTime'],
//           item['roastingDuration'],
//           item['soackingMoisture'],
//           item['moistureAfterRoasting'],
//           tr,
//           item['cuttingLine'],
//         ]);
//       }
//       addRow(['', '', '', '', '', '', '', 'TOTAL', roastTotal, ''],
//           style: subTotalStyle);
//       addRow([]);

//       // ────────────────────────────────
//       // SHELLING
//       // ────────────────────────────────
//       addRow(['SHELLING'], style: headerStyle);
//       addRow(
//           ['Date', 'Size', 'Wholes', 'Broken', 'Rejection', 'Uncut', 'Partly'],
//           style: headerStyle);

//       double shWholes = 0, shBroken = 0, shRej = 0, shUncut = 0, shPartly = 0;
//       final shellList = report!['shelling'] as List? ?? [];
//       for (final item in shellList) {
//         shWholes += (item['wholes'] as num?)?.toDouble() ?? 0;
//         shBroken += (item['broken'] as num?)?.toDouble() ?? 0;
//         shRej += (item['rejection'] as num?)?.toDouble() ?? 0;
//         shUncut += (item['uncut'] as num?)?.toDouble() ?? 0;
//         shPartly += (item['partly'] as num?)?.toDouble() ?? 0;

//         addRow([
//           item['date'],
//           item['sizeRange'],
//           item['wholes'],
//           item['broken'],
//           item['rejection'],
//           item['uncut'],
//           item['partly'],
//         ]);
//       }
//       addRow(['', 'TOTAL', shWholes, shBroken, shRej, shUncut, shPartly],
//           style: subTotalStyle);
//       addRow([]);

//       // ────────────────────────────────
//       // BORMA
//       // ────────────────────────────────
//       addRow(['BORMA'], style: headerStyle);
//       addRow(['Date', 'Size', 'Temp', 'Duration', 'Wholes', 'Brokens'],
//           style: headerStyle);

//       double boWholes = 0, boBrokens = 0;
//       final bormaList = report!['borma'] as List? ?? [];
//       for (final item in bormaList) {
//         boWholes += (item['aftrBormaWholes'] as num?)?.toDouble() ?? 0;
//         boBrokens += (item['aftrBormaBrokens'] as num?)?.toDouble() ?? 0;

//         addRow([
//           item['date'],
//           item['sizeRange'],
//           item['bormaTemperature'],
//           item['bormaTimeDuration'],
//           item['aftrBormaWholes'],
//           item['aftrBormaBrokens'],
//         ]);
//       }
//       addRow(['', 'TOTAL', '', '', boWholes, boBrokens], style: subTotalStyle);
//       addRow([]);

//       // ────────────────────────────────
//       // PEELING
//       // ────────────────────────────────
//       addRow(['PEELING'], style: headerStyle);
//       addRow(['Date', 'Size', 'WW Peeled', 'Broken', 'Rejection', 'Husk'],
//           style: headerStyle);

//       double peelPeeled = 0, peelBroken = 0, peelRej = 0, peelHusk = 0;
//       final peelList = report!['peeling'] as List? ?? [];
//       for (final item in peelList) {
//         peelPeeled += (item['wwPeeledKgs'] as num?)?.toDouble() ?? 0;
//         peelBroken += (item['brokenAfterPeeling'] as num?)?.toDouble() ?? 0;
//         peelRej += (item['rejectionAfterPeeled'] as num?)?.toDouble() ?? 0;
//         peelHusk += (item['husk'] as num?)?.toDouble() ?? 0;

//         addRow([
//           item['date'],
//           item['sizeRange'],
//           item['wwPeeledKgs'],
//           item['brokenAfterPeeling'],
//           item['rejectionAfterPeeled'],
//           item['husk'],
//         ]);
//       }
//       addRow(['', 'TOTAL', peelPeeled, peelBroken, peelRej, peelHusk],
//           style: subTotalStyle);
//       addRow([]);

//       // ────────────────────────────────
//       // GRADING
//       // ────────────────────────────────
//       addRow(['GRADING'], style: headerStyle);
//       addRow(
//           ['Date', 'Wholes Grade', 'Wholes Qty', 'Broken Grade', 'Broken Qty'],
//           style: headerStyle);

//       double grWholes = 0, grBroken = 0;
//       final gradList = report!['grading'] as List? ?? [];
//       for (final item in gradList) {
//         grWholes += (item['wholesGradingQty'] as num?)?.toDouble() ?? 0;
//         grBroken += (item['brokenGradingQty'] as num?)?.toDouble() ?? 0;

//         addRow([
//           item['date'],
//           item['wholesGrading'],
//           item['wholesGradingQty'],
//           item['brokenGrading'],
//           item['brokenGradingQty'],
//         ]);
//       }
//       addRow(['', 'TOTAL', grWholes, '', grBroken], style: subTotalStyle);

//       // Encode Excel
//       final bytes = excel.encode();
//       if (bytes == null) throw Exception('Failed to encode Excel file');

//       final fileName = 'Final_Report_${widget.lotMark}.xlsx';

//       if (kIsWeb) {
//         final blob = html.Blob([
//           bytes
//         ], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
//         final url = html.Url.createObjectUrlFromBlob(blob);
//         final anchor = html.AnchorElement(href: url)
//           ..setAttribute('download', fileName)
//           ..click();
//         html.Url.revokeObjectUrl(url);

//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text('Excel file downloaded')),
//           );
//         }
//       } else {
//         final dir = await getApplicationDocumentsDirectory();
//         final path = '${dir.path}/$fileName';
//         final file = File(path);
//         await file.writeAsBytes(bytes);

//         if (!mounted) return;

//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Excel file saved at: $path')),
//         );

//         // Optional: share
//         await Share.shareXFiles(
//           [XFile(path)],
//           text: 'Final Lot Report - ${widget.lotMark}',
//           subject: 'Final Report Export',
//         );
//       }
//     } catch (e, stack) {
//       debugPrint('Export failed: $e\n$stack');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Export failed: $e')),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenHeight = MediaQuery.of(context).size.height;

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Final Lot Report"),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.download),
//             tooltip: "Export Excel",
//             onPressed:
//                 (report == null || loading) ? null : exportFinalReportExcel,
//           ),
//         ],
//       ),
//       body: loading
//           ? const Center(child: CircularProgressIndicator())
//           : report == null
//               ? const Center(child: Text("No Data Found"))
//               : InteractiveViewer(
//                   scaleEnabled: true,
//                   panEnabled: true,
//                   boundaryMargin: const EdgeInsets.all(100),
//                   minScale: 0.5,
//                   maxScale: 3.0,
//                   child: SizedBox(
//                     width: MediaQuery.of(context).size.width,
//                     height: screenHeight, // important for responsive zoom
//                     child: SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: ConstrainedBox(
//                         constraints: BoxConstraints(
//                           minWidth: MediaQuery.of(context).size.width,
//                         ),
//                         child: SingleChildScrollView(
//                           padding: const EdgeInsets.only(bottom: 80),
//                           child: Padding(
//                             padding: const EdgeInsets.all(12),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 buildHeader(),
//                                 const SizedBox(height: 20),
//                                 buildCalibrationTable(),
//                                 const SizedBox(height: 20),
//                                 buildRoastingTable(),
//                                 const SizedBox(height: 20),
//                                 buildShellingTable(),
//                                 const SizedBox(height: 20),
//                                 buildBormaTable(),
//                                 const SizedBox(height: 20),
//                                 buildPeelingTable(),
//                                 const SizedBox(height: 20),
//                                 buildGradingTable(),
//                                 const SizedBox(height: 80),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//     );
//   }

//   // ─────────────────────────────────────────────────────────────
//   //   Your existing UI building methods (unchanged)
//   // ─────────────────────────────────────────────────────────────

//   Widget buildHeader() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           " Final Report",
//           style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//         ),
//         const SizedBox(height: 6),
//         Text(
//           "Lot Number : ${report?["printName"] ?? widget.lotMark}",
//           style: const TextStyle(fontWeight: FontWeight.bold),
//         ),
//         const Divider(thickness: 2),
//       ],
//     );
//   }

//   Widget buildCalibrationTable() {
//     final List list = report!["calibration"] ?? [];
//     if (list.isEmpty) return const SizedBox();

//     double totalQty = 0;

//     final rows = list.map<TableRow>((c) {
//       totalQty += (c["productionQty"] ?? 0).toDouble();

//       return dataRow([
//         c["date"],
//         c["origin"],
//         c["sizeRange"],
//         c["noOfBags"],
//         c["productionQty"],
//         c["percentage"],
//         c["countPerKg"],
//       ]);
//     }).toList();

//     rows.add(
//       subTotalRow([
//         "",
//         "",
//         "TOTAL",
//         "",
//         totalQty,
//         "",
//         "",
//       ]),
//     );

//     return sectionTitle(
//       "CALIBRATION",
//       buildTable(
//         ["Date", "Origin", "Size", "Bags", "Qty", "%", "Count/Kg"],
//         rows,
//       ),
//     );
//   }

//   Widget buildRoastingTable() {
//     final List list = report!["roasting"] ?? [];
//     if (list.isEmpty) return const SizedBox();

//     double totalRoastedSum = 0;

//     final rows = list.map<TableRow>((r) {
//       final double totalRoasted =
//           double.tryParse(r["totalRoasted"]?.toString() ?? "0") ?? 0;

//       totalRoastedSum += totalRoasted;

//       return dataRow([
//         r["date"],
//         r["origin"],
//         r["sizeRange"],
//         r["roasterName"],
//         r["cookingTime"],
//         r["roastingDuration"],
//         r["soackingMoisture"],
//         r["moistureAfterRoasting"],
//         totalRoasted,
//         r["cuttingLine"],
//       ]);
//     }).toList();

//     rows.add(
//       subTotalRow([
//         "",
//         "",
//         "",
//         "",
//         "",
//         "",
//         "",
//         "TOTAL",
//         totalRoastedSum,
//         "",
//       ]),
//     );

//     return sectionTitle(
//       "ROASTING",
//       Table(
//         border: TableBorder.all(color: Colors.black),
//         defaultColumnWidth: const FixedColumnWidth(140),
//         children: [
//           headerRow([
//             "Date",
//             "Origin",
//             "Size",
//             "Roaster",
//             "Cooking Time",
//             "Roast Duration",
//             "Soaking Moisture",
//             "Moisture After",
//             "Total Roasted",
//             "Cutting Line",
//           ]),
//           ...rows,
//         ],
//       ),
//     );
//   }

//   Widget buildShellingTable() {
//     final List list = report!["shelling"] ?? [];
//     if (list.isEmpty) return const SizedBox();

//     double totalWholes = 0;
//     double totalBroken = 0;
//     double totalRejection = 0;
//     double totalUncut = 0;
//     double totalPartly = 0;

//     final rows = list.map<TableRow>((s) {
//       totalWholes += (s["wholes"] ?? 0).toDouble();
//       totalBroken += (s["broken"] ?? 0).toDouble();
//       totalRejection += (s["rejection"] ?? 0).toDouble();
//       totalUncut += (s["uncut"] ?? 0).toDouble();
//       totalPartly += (s["partly"] ?? 0).toDouble();

//       return dataRow([
//         s["date"],
//         s["sizeRange"],
//         s["wholes"],
//         s["broken"],
//         s["rejection"],
//         s["uncut"],
//         s["partly"],
//       ]);
//     }).toList();

//     rows.add(
//       subTotalRow([
//         "",
//         "TOTAL",
//         totalWholes,
//         totalBroken,
//         totalRejection,
//         totalUncut,
//         totalPartly,
//       ]),
//     );

//     return sectionTitle(
//       "SHELLING",
//       buildTable(
//         ["Date", "Size", "Wholes", "Broken", "Rejection", "Uncut", "Partly"],
//         rows,
//       ),
//     );
//   }

// Widget buildBormaTable() {
//   final List list = report!["borma"] ?? [];
//   if (list.isEmpty) return const SizedBox();

//   double totalWholes = 0;
//   double totalBrokens = 0;
//   double totalShortWholes = 0;
//   double totalShortBrokens = 0;

//   final rows = list.map<TableRow>((b) {
//     totalWholes += (b["aftrBormaWholes"] ?? 0).toDouble();
//     totalBrokens += (b["aftrBormaBrokens"] ?? 0).toDouble();
//     totalShortWholes += (b["shortWholes"] ?? 0).toDouble();
//     totalShortBrokens += (b["shortBrokens"] ?? 0).toDouble();

//     return dataRow([
//       b["date"],
//       b["origin"],
//       b["sizeRange"],
//       b["bormaTemperature"],
//       b["bormaTimeDuration"],
//       b["afterBormaKernelMoisture"],
//       b["aftrBormaWholes"],
//       b["aftrBormaBrokens"],
//       b["shortWholes"],
//       b["shortBrokens"],
//     ]);
//   }).toList();

//   // ✅ EXACTLY 10 cells
//   rows.add(
//     subTotalRow([
//       "",
//       "",
//       "TOTAL",
//       "",
//       "",
//       "",
//       totalWholes,
//       totalBrokens,
//       totalShortWholes,
//       totalShortBrokens,
//     ]),
//   );

//   return sectionTitle(
//     "BORMA",
//     buildTable(
//       [
//         "Date",
//         "Origin",
//         "Size",
//         "Temp",
//         "Duration",
//         "After Borma Kernel Moisture",
//         "Wholes",
//         "Brokens",
//         "Short Wholes",
//         "Short Brokens",
//       ],
//       rows,
//     ),
//   );
// }

// Widget buildPeelingTable() {
//   final List list = report!["peeling"] ?? [];
//   if (list.isEmpty) return const SizedBox();

//   double totalPeeled = 0;
//   double totalAddTest = 0;
//   double totalUnPeeled = 0;
//   double totalBroken = 0;
//   double totalSauPl = 0;
//   double totalRejection = 0;
//   double totalHusk = 0;

//   final rows = list.map<TableRow>((p) {
//     totalPeeled += (p["wwPeeledKgs"] ?? 0).toDouble();
//     totalAddTest += (p["addTestKgs"] ?? 0).toDouble();
//     totalUnPeeled += (p["unPeeledKgs"] ?? 0).toDouble();
//     totalBroken += (p["brokenAfterPeeling"] ?? 0).toDouble();
//     totalSauPl += (p["sauPl"] ?? 0).toDouble();
//     totalRejection += (p["rejectionAfterPeeled"] ?? 0).toDouble();
//     totalHusk += (p["husk"] ?? 0).toDouble();

//     return dataRow([
//       p["date"],
//       p["sizeRange"],
//       p["wwPeeledKgs"],
//       p["addTestKgs"],
//       p["unPeeledKgs"],
//       p["brokenAfterPeeling"],
//       p["sauPl"],
//       p["rejectionAfterPeeled"],
//       p["husk"],
//     ]);
//   }).toList();

//   // ✅ EXACTLY 9 cells
//   rows.add(
//     subTotalRow([
//       "",
//       "TOTAL",
//       totalPeeled,
//       totalAddTest,
//       totalUnPeeled,
//       totalBroken,
//       totalSauPl,
//       totalRejection,
//       totalHusk,
//     ]),
//   );

//   return sectionTitle(
//     "PEELING",
//     buildTable(
//       [
//         "Date",
//         "Size",
//         "WW Peeled",
//         "Add Test Kgs",
//         "Un Peeled Kgs",
//         "Broken",
//         "Sau Pl",
//         "Rejection",
//         "Husk",
//       ],
//       rows,
//     ),
//   );
// }

//   Widget buildGradingTable() {
//     final List list = report!["grading"] ?? [];
//     if (list.isEmpty) return const SizedBox();

//     double totalWholes = 0;
//     double totalBroken = 0;

//     final rows = list.map<TableRow>((g) {
//       totalWholes += (g["wholesGradingQty"] ?? 0).toDouble();
//       totalBroken += (g["brokenGradingQty"] ?? 0).toDouble();

//       return dataRow([
//         g["date"],
//         g["wholesGrading"],
//         g["wholesGradingQty"],
//         g["brokenGrading"],
//         g["brokenGradingQty"],
//       ]);
//     }).toList();

//     rows.add(subTotalRow(["", "TOTAL", totalWholes, "", totalBroken]));

//     return sectionTitle(
//       "GRADING",
//       buildTable(
//         ["Date", "Wholes Grade", "Wholes Qty", "Broken Grade", "Broken Qty"],
//         rows,
//       ),
//     );
//   }

//   Widget sectionTitle(String title, Widget table) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//         const SizedBox(height: 8),
//         table,
//       ],
//     );
//   }

//   Widget buildTable(List<String> headers, List<TableRow> rows) {
//     return Table(
//       border: TableBorder.all(color: Colors.black),
//       defaultColumnWidth: const FixedColumnWidth(140),
//       children: [
//         headerRow(headers),
//         ...rows,
//       ],
//     );
//   }

//   TableRow headerRow(List<String> cells) {
//     return TableRow(
//       decoration: const BoxDecoration(color: Colors.grey),
//       children: cells.map((c) => tableCell(c, isHeader: true)).toList(),
//     );
//   }

//   TableRow dataRow(List<dynamic> cells) {
//     return TableRow(
//       children: cells.map((c) => tableCell(c)).toList(),
//     );
//   }

//   TableRow subTotalRow(List<dynamic> cells) {
//     return TableRow(
//       decoration: const BoxDecoration(color: Color(0xFFEFEFEF)),
//       children: cells.map((c) => tableCell(c, isHeader: true)).toList(),
//     );
//   }

//   Widget tableCell(dynamic text, {bool isHeader = false}) {
//     return Padding(
//       padding: const EdgeInsets.all(6),
//       child: Text(
//         text?.toString() ?? "-",
//         style: TextStyle(
//           fontSize: 13,
//           fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
//         ),
//       ),
//     );
//   }
// }
