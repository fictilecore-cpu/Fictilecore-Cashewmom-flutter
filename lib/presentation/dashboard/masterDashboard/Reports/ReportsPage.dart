import 'dart:convert';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Reports/FinalReportComponents/final_report_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../state/auth_provider.dart';
import 'package:intl/intl.dart';
import 'package:cashewmom/core/services/api_service.dart';
import 'package:shimmer/shimmer.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  final ApiService api = ApiService();

  DateTime endDate = DateTime.now();
  late DateTime startDate;

  bool isLoading = false;
  List<dynamic> reports = [];

  @override
  void initState() {
    super.initState();
    startDate = DateTime.now().subtract(const Duration(days: 30));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchReports();
    });
  }

  Future<void> fetchReports() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final tenantId = auth.tenantId;

    if (tenantId == null) return;

    setState(() => isLoading = true);

    final formattedStart = DateFormat('yyyy-MM-dd').format(startDate);
    final formattedEnd = DateFormat('yyyy-MM-dd').format(endDate);

    final response = await api.getRequest(
      "/calibration-reports/tenant/$tenantId/reports"
      "?startDate=$formattedStart&endDate=$formattedEnd",
    );

    if (response != null && mounted) {
      setState(() {
        reports = response;
      });
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  Future<void> pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF7C3AED),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: const Color(0xFF7C3AED)),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != startDate && mounted) {
      setState(() => startDate = picked);
      await fetchReports();
    }
  }

  Future<void> pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF7C3AED),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: const Color(0xFF7C3AED)),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != endDate && mounted) {
      setState(() => endDate = picked);
      await fetchReports();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width >= 720;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text('Complete Reports'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          setState(() {
            startDate = DateTime.now().subtract(const Duration(days: 30));
            endDate = DateTime.now();
          });
          fetchReports();
        },
        backgroundColor: Colors.deepPurple.shade600,
        icon: const Icon(Icons.refresh_rounded),
        label: const Text("Reset Dates"),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF9FAFB), Color(0xFFF0F4FF)],
          ),
        ),
        child: RefreshIndicator(
          onRefresh: fetchReports,
          color: Colors.deepPurple.shade600,
          child: Column(
            children: [
              // Date Filter – modern & elegant
              Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Card(
                  elevation: 4,
                  shadowColor: Colors.deepPurple.withOpacity(0.15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildDateButton(
                            label: "Start Date",
                            date: startDate,
                            onTap: pickStartDate,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildDateButton(
                            label: "End Date",
                            date: endDate,
                            onTap: pickEndDate,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Reports List
              Expanded(
                child: isLoading
                    ? _buildLoadingShimmer()
                    : reports.isEmpty
                        ? _buildEmptyState()
                        : isTablet
                            ? _buildTabletDesktopView()
                            : _buildMobileView(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateButton({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.deepPurple.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.deepPurple.shade200),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Colors.deepPurple.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              DateFormat('dd MMM yyyy').format(date),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade200,
          highlightColor: Colors.grey.shade100,
          child: Card(
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: const SizedBox(height: 100),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
     Icon(Icons.analytics_outlined, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 24),
          Text(
            "No Reports Found",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Adjust the date range to see available reports",
            style: TextStyle(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: () {
              setState(() {
                startDate = DateTime.now().subtract(const Duration(days: 30));
                endDate = DateTime.now();
              });
              fetchReports();
            },
            icon: const Icon(Icons.refresh),
            label: const Text("Reset & Refresh"),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileView() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reports.length,
      itemBuilder: (context, index) {
        final report = reports[index];
        final date = report["date"] != null
            ? DateFormat('dd MMM yyyy').format(DateTime.parse(report["date"]))
            : "N/A";

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 4,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            leading: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.analytics_rounded, color: Color(0xFF7C3AED)),
            ),
            title: Text(
              "Lot: ${report["lotMark"] ?? 'Unknown'}",
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                "Date: $date",
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF7C3AED)),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FinalReportScreen(
                    lotMark: report["lotMark"]?.toString() ?? '',
                    tenantId: report["tenantId"] ?? 0,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTabletDesktopView() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 400,
          mainAxisExtent: 140,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
        ),
        itemCount: reports.length,
        itemBuilder: (context, index) {
          final report = reports[index];
          final date = report["date"] != null
              ? DateFormat('dd MMM yyyy').format(DateTime.parse(report["date"]))
              : "N/A";

          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            elevation: 4,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FinalReportScreen(
                      lotMark: report["lotMark"]?.toString() ?? '',
                      tenantId: report["tenantId"] ?? 0,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.deepPurple.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.analytics_rounded, color: Color(0xFF7C3AED)),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            "Lot: ${report["lotMark"] ?? 'Unknown'}",
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Date: $date",
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}