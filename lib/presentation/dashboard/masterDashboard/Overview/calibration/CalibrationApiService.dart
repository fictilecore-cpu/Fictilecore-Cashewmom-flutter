/* ===========================
   Calibration API Service
   =========================== */
import 'dart:convert';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/calibration/CalibrationSummaryResponse.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class CalibrationApiService {
  static const String baseUrl = 'https://fictilecore.com/api';

  Future<CalibrationSummaryResponse> fetchTodaySummary(int tenantId) async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final url =
        '$baseUrl/calibration-reports/tenant/$tenantId/date/$today';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return CalibrationSummaryResponse.fromJson(
        jsonDecode(response.body),
      );
    } else {
      throw Exception('Failed to load calibration summary');
    }
  }
}
