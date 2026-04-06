import 'package:flutter/material.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Reports/FinalReportComponents/borma_table.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Reports/FinalReportComponents/calibration_table.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Reports/FinalReportComponents/final_report_service.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Reports/FinalReportComponents/grading_table.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Reports/FinalReportComponents/peeling_table.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Reports/FinalReportComponents/report_exporter.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Reports/FinalReportComponents/report_header.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Reports/FinalReportComponents/roasting_table.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Reports/FinalReportComponents/shelling_table.dart';

class FinalReportScreen extends StatefulWidget {
  final int tenantId;
  final String lotMark;

  const FinalReportScreen({
    super.key,
    required this.tenantId,
    required this.lotMark,
  });

  @override
  State<FinalReportScreen> createState() => _FinalReportScreenState();
}

class _FinalReportScreenState extends State<FinalReportScreen> {
  final FinalReportService _reportService = FinalReportService();

  Map<String, dynamic>? report;
  bool loading = true;
  String? errorMessage;

  // ✅ Scroll Controllers (IMPORTANT)
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _fetchReport();
  }

  Future<void> _fetchReport() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final data = await _reportService.fetchFinalReport(
        lotMark: widget.lotMark,
        tenantId: widget.tenantId,
      );

      if (mounted) {
        setState(() {
          report = data;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
          errorMessage = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Final Lot Report"),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: "Export Excel",
            onPressed: (report == null || loading)
                ? null
                : () => ReportExporter.exportFinalReportExcel(
                      context: context,
                      report: report!,
                      lotMark: widget.lotMark,
                    ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Refresh",
            onPressed: loading ? null : _fetchReport,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: $errorMessage'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchReport,
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    if (report == null) {
      return const Center(child: Text("No Data Found"));
    }

    final content = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReportHeader(report: report, lotMark: widget.lotMark),
          const SizedBox(height: 30),
          CalibrationTable(report: report!),
          const SizedBox(height: 40),
          RoastingTable(report: report!),
          const SizedBox(height: 40),
          ShellingTable(report: report!),
          const SizedBox(height: 40),
          BormaTable(report: report!),
          const SizedBox(height: 40),
          PeelingTable(report: report!),
          const SizedBox(height: 40),
          GradingTable(report: report!),
          const SizedBox(height: 120),
        ],
      ),
    );

    return Scrollbar(
      controller: _verticalController,
      thumbVisibility: true,
      trackVisibility: true,
      child: SingleChildScrollView(
        controller: _verticalController,
        scrollDirection: Axis.vertical,
        child: Scrollbar(
          controller: _horizontalController,
          thumbVisibility: true,
          trackVisibility: true,
          notificationPredicate: (notif) => notif.depth == 1,
          child: SingleChildScrollView(
            controller: _horizontalController,
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: MediaQuery.of(context).size.width,
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}