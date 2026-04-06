import 'dart:convert';
import 'package:cashewmom/presentation/dashboard/GradingDepartment/DailyReportBydate.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/borma/borma_api_service.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/borma/borma_card.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/borma/borma_summary_response.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/borma/dashboard/BormaDashboardPage.dart'
    hide BormaApiService;
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/calibration/CalibrationApiService.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/calibration/CalibrationCard.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/calibration/CalibrationSummaryResponse.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/calibration/EmployeePresenceCard.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/calibration/dashboard/CalibrationDashboardPage.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/grading/grading_api_service.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/grading/grading_card.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/grading/grading_summary_response.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/peeling/dashboard/peelingDashboard.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/peeling/peeling_api_service.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/peeling/peeling_card.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/peeling/peeling_summary_response.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/roasting/RoastingApiService.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/roasting/RoastingCard.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/roasting/RoastingSummaryResponse.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/roasting/dashboard/RoastingDashboardPage.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/shelling/dashboard/ShellingDashboardPage.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/shelling/shelling_api_service.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/shelling/shelling_card.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/shelling/shelling_summary_response.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/SalesDashboard/SalesDashboard.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/cashewStock/CashewNutsStock.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/* ===========================
   MASTER OVERVIEW PAGE
   =========================== */

class MasterOverviewPage extends StatefulWidget {
  final int tenantId;

  const MasterOverviewPage({super.key, required this.tenantId});

  @override
  State<MasterOverviewPage> createState() => _MasterOverviewPageState();
}

class _MasterOverviewPageState extends State<MasterOverviewPage> {
  static const String baseUrl = 'https://fictilecore.com';

  late Future<List<Employee>> presentEmployeesFuture;

  late Future<CalibrationSummaryResponse> calibrationFuture;
  late Future<RoastingSummaryResponse> roastingFuture;
  late Future<ShellingSummaryResponse> shellingFuture;
  late Future<BormaSummaryResponse> bormaFuture;
  late Future<PeelingSummaryResponse> peelingFuture;
  late Future<GradingSummaryResponse> gradingFuture;

  @override
  void initState() {
    super.initState();

    presentEmployeesFuture = fetchTodayPresentEmployees();

    calibrationFuture =
        CalibrationApiService().fetchTodaySummary(widget.tenantId);
    roastingFuture = RoastingApiService().fetchTodaySummary(widget.tenantId);
    shellingFuture = ShellingApiService().fetchTodaySummary(widget.tenantId);
    bormaFuture = BormaApiService().fetchTodaySummary(widget.tenantId);
    peelingFuture = PeelingApiService().fetchTodaySummary(widget.tenantId);
    gradingFuture = GradingApiService().fetchTodaySummary(widget.tenantId);
  }

  Future<List<Employee>> fetchTodayPresentEmployees() async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/api/employees/tenant/${widget.tenantId}/today-present',
      ),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load employees');
    }

    final List data = jsonDecode(response.body);
    return data.map((e) => Employee.fromJson(e)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final bool isTablet = constraints.maxWidth >= 720;

        return SafeArea(
          child: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 28 : 16,
              vertical: 16,
            ),
            children: <Widget>[
              EmployeePresenceCard(
                presentEmployeesFuture: presentEmployeesFuture,
                isTablet: isTablet,
              ),
              const SizedBox(height: 24),
              RoleReportsSection(
                tenantId: widget.tenantId,
                isTablet: isTablet,
                calibrationFuture: calibrationFuture,
                roastingFuture: roastingFuture,
                shellingFuture: shellingFuture,
                bormaFuture: bormaFuture,
                peelingFuture: peelingFuture,
                gradingFuture: gradingFuture,
              ),
              const SizedBox(height: 24),
              RawMaterialSection(
                isTablet: isTablet,
              ),
            ],
          ),
        );
      },
    );
  }
}

/* ===========================
   ROLE REPORTS SECTION
   =========================== */

class RoleReportsSection extends StatelessWidget {
  final bool isTablet;
  final int tenantId;

  final Future<CalibrationSummaryResponse> calibrationFuture;
  final Future<RoastingSummaryResponse> roastingFuture;
  final Future<ShellingSummaryResponse> shellingFuture;
  final Future<BormaSummaryResponse> bormaFuture;
  final Future<PeelingSummaryResponse> peelingFuture;
  final Future<GradingSummaryResponse> gradingFuture;

  const RoleReportsSection({
    super.key,
    required this.isTablet,
    required this.tenantId,
    required this.calibrationFuture,
    required this.roastingFuture,
    required this.shellingFuture,
    required this.bormaFuture,
    required this.peelingFuture,
    required this.gradingFuture,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle('Today Role-wise Reports', isTablet),
        const SizedBox(height: 12),
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isTablet ? 3 : 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
          ),
          children: [
            futureCard(calibrationFuture, (data) {
              return CalibrationRoleCard(
                data: data,
                icon: Icons.tune,
                isTablet: isTablet,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        CalibrationDashboardPage(tenantId: tenantId),
                  ),
                ),
              );
            }),
            futureCard(roastingFuture, (data) {
              return RoastingRoleCard(
                data: data,
                icon: Icons.local_fire_department,
                isTablet: isTablet,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RoastingDashboardPage(tenantId: tenantId),
                  ),
                ),
              );
            }),
            futureCard(shellingFuture, (data) {
              return ShellingRoleCard(
                data: data,
                icon: Icons.settings,
                isTablet: isTablet,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ShellingDashboardPage(),
                  ),
                ),
              );
            }),
            futureCard(bormaFuture, (data) {
              return BormaRoleCard(
                data: data,
                icon: Icons.precision_manufacturing,
                isTablet: isTablet,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BormaDashboardPage(),
                  ),
                ),
              );
            }),
            futureCard(peelingFuture, (data) {
              return PeelingRoleCard(
                data: data,
                icon: Icons.layers_clear,
                isTablet: isTablet,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PeelingdashboardPage(),
                  ),
                ),
              );
            }),
            futureCard(gradingFuture, (data) {
              return GradingRoleCard(
                data: data,
                icon: Icons.rule,
                isTablet: isTablet,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DailyReportTable(),
                  ),
                ),
              );
            }),
          ],
        ),
      ],
    );
  }
}

/* ===========================
   FUTURE CARD HELPER
   =========================== */

Widget futureCard<T>(
  Future<T> future,
  Widget Function(T data) builder,
) {
  return FutureBuilder<T>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Card(
          child: SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      }

      if (snapshot.hasError) {
        return Card(
          child: SizedBox(
            height: 120,
            child: Center(
              child: Text(
                'Error: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }

      if (!snapshot.hasData) {
        return const Card(
          child: SizedBox(
            height: 120,
            child: Center(child: Text('No data')),
          ),
        );
      }

      return builder(snapshot.data as T);
    },
  );
}

/* ===========================
   RAW MATERIAL SECTION
   =========================== */

class RawMaterialSection extends StatelessWidget {
  final bool isTablet;

  const RawMaterialSection({
    super.key,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Reports'),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _zohoComingSoonCard(
                title: 'Sales & Billing',
                icon: Icons.inventory_2_outlined,
                accentColor: Colors.orange,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SalesDashboard(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _zohoComingSoonCard(
                title: 'Cashew Nuts Stock',
                icon: Icons.bar_chart_outlined,
                accentColor: Colors.blue,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StockReportPage(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: isTablet ? 20 : 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: Colors.black87,
      ),
    );
  }

  /// Zoho-style card with navigation support
  Widget _zohoComingSoonCard({
    required String title,
    required IconData icon,
    required Color accentColor,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.grey.shade300,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: isTablet ? 20 : 16,
            horizontal: isTablet ? 18 : 14,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: isTablet ? 30 : 26,
                  color: accentColor,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isTablet ? 15 : 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
/* ===========================
   HELPERS
   =========================== */

Widget sectionTitle(String title, bool isTablet) {
  return Text(
    title,
    style: TextStyle(
      fontSize: isTablet ? 20 : 18,
      fontWeight: FontWeight.bold,
    ),
  );
}
