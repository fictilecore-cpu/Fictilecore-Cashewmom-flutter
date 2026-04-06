import 'dart:convert';
import 'package:cashewmom/state/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// =======================================================
/// ===================== MODELS ==========================
/// =======================================================

class BormaDashboardResponse {
  final String date;
  final double totalBormaSum;
  final Map<String, double> cuttingLineWiseTotalRoasted;
  final List<BormaReport> reports;

  BormaDashboardResponse({
    required this.date,
    required this.totalBormaSum,
    required this.cuttingLineWiseTotalRoasted,
    required this.reports,
  });

  factory BormaDashboardResponse.fromJson(Map<String, dynamic> json) {
    return BormaDashboardResponse(
      date: json['date'] ?? "",
      totalBormaSum: (json['totalBormaSum'] ?? 0).toDouble(),
      cuttingLineWiseTotalRoasted: Map<String, double>.from(
        (json['cuttingLineWiseTotalRoasted'] ?? {})
            .map((k, v) => MapEntry(k, (v as num).toDouble())),
      ),
      reports: (json['reports'] as List? ?? [])
          .map((e) => BormaReport.fromJson(e))
          .toList(),
    );
  }
}

class BormaReport {
  final int id;
  final String lotMark;
  final String origin;
  final String sizeRange;
  final String afterBormaKernelMoisture;
  final String bormaTimeDuration;
  final String bormaTemperature;
  final double aftrBormaWholes;
  final double aftrBormaBrokens;
  final double shortWholes;
  final double shortBrokens;
  final String employeeName;

  BormaReport({
    required this.id,
    required this.lotMark,
    required this.origin,
    required this.sizeRange,
    required this.afterBormaKernelMoisture,
    required this.bormaTimeDuration,
    required this.bormaTemperature,
    required this.aftrBormaWholes,
    required this.aftrBormaBrokens,
    required this.shortWholes,
    required this.shortBrokens,
    required this.employeeName,
  });

  factory BormaReport.fromJson(Map<String, dynamic> json) {
    return BormaReport(
      id: json['id'] ?? 0,
      lotMark: json['lotMark'] ?? "",
      origin: json['origin'] ?? "",
      sizeRange: json['sizeRange'] ?? "",
      afterBormaKernelMoisture: json['afterBormaKernelMoisture'] ?? "",
      bormaTimeDuration: json['bormaTimeDuration'] ?? "",
      bormaTemperature: json['bormaTemperature'] ?? "",
      aftrBormaWholes: (json['afterBormaWholes'] ?? 0).toDouble(),
      aftrBormaBrokens: (json['afterBormaBrokens'] ?? 0).toDouble(),
      shortWholes: (json['shortWholes'] ?? 0).toDouble(),
      shortBrokens: (json['shortBrokens'] ?? 0).toDouble(),
      employeeName: json['employeeName'] ?? "",
    );
  }
}

/// =======================================================
/// ===================== API ==============================
/// =======================================================

class BormaApiService {
  static const String baseUrl =
      "https://fictilecore.com/api/borma-reports";

  Future<BormaDashboardResponse> fetchBormaReport(
      int tenantId, DateTime? date) async {
    final selectedDate = date ?? DateTime.now();

    final formattedDate =
        DateFormat('yyyy-MM-dd').format(selectedDate);

    final url = "$baseUrl/tenant/$tenantId/date/$formattedDate";

    final response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return BormaDashboardResponse.fromJson(json);
    } else {
      throw Exception(
          "Failed to load Borma dashboard (${response.statusCode})");
    }
  }
}

/// =======================================================
/// ===================== UI PAGE ==========================
/// =======================================================

class BormaDashboardPage extends StatefulWidget {
  const BormaDashboardPage({super.key});

  @override
  State<BormaDashboardPage> createState() => _BormaDashboardPageState();
}

class _BormaDashboardPageState extends State<BormaDashboardPage> {
  final BormaApiService _api = BormaApiService();

  late DateTime selectedDate;
  late Future<BormaDashboardResponse> future;

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now();
    _loadData();
  }

  void _loadData() {
    final tenantId =
        Provider.of<AuthProvider>(context, listen: false).tenantId!;
    future = _api.fetchBormaReport(tenantId, selectedDate);
  }

  void _changeDate(int days) {
    setState(() {
      selectedDate = selectedDate.add(Duration(days: days));
      _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      appBar: AppBar(title: const Text('Borma Dashboard')),
      body: Column(
        children: [
          /// ================= DATE NAV =================
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => _changeDate(-1)),
                Text(
                  DateFormat('dd MMM yyyy').format(selectedDate),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => _changeDate(1)),
              ],
            ),
          ),

          /// ================= DATA =================
          Expanded(
            child: FutureBuilder<BormaDashboardResponse>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator());
                }

                if (!snapshot.hasData) {
                  return const Center(child: Text("No Data"));
                }

                final data = snapshot.data!;

                return ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    /// ================= TOTAL CARD =================
                    Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 2,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 20 : 14,
                            vertical: isTablet ? 16 : 12),
                        child: Column(
                          children: [
                            const Icon(Icons.local_fire_department,
                                color: Colors.green, size: 32),
                            const SizedBox(height: 6),
                            const Text("Total Borma",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius:
                                    BorderRadius.circular(12),
                              ),
                              child: Text(
                                data.totalBormaSum
                                    .toStringAsFixed(0),
                                style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// ================= LOT WISE =================
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: data.cuttingLineWiseTotalRoasted
                          .entries
                          .map(
                            (e) => Chip(
                              backgroundColor:
                                  Colors.green.shade50,
                              label: Text(
                                "Lot ${e.key} : ${e.value}",
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500),
                              ),
                            ),
                          )
                          .toList(),
                    ),

                    const SizedBox(height: 12),

                    /// ================= REPORT LIST =================
                    ...data.reports.map(
                      (r) => Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(14)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Lot ${r.lotMark} • ${r.employeeName}",
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),

                              Text(
                                  "Origin: ${r.origin} | Size: ${r.sizeRange}"),

                              Text(
                                  "Temp: ${r.bormaTemperature}° | Time: ${r.bormaTimeDuration}"),

                              Text(
                                  "Moisture: ${r.afterBormaKernelMoisture}%"),

                              const Divider(),

                              Text(
                                  "Wholes: ${r.aftrBormaWholes}, Brokens: ${r.aftrBormaBrokens}"),

                              Text(
                                  "Short W: ${r.shortWholes}, Short B: ${r.shortBrokens}"),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}