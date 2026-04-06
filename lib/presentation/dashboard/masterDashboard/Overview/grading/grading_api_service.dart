import 'dart:convert';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/grading/grading_summary_response.dart';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class GradingApiService {
  static const String baseUrl = 'https://fictilecore.com/api';

  Future<GradingSummaryResponse> fetchTodaySummary(int tenantId) async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final url =
        '$baseUrl/final-reports/tenant/$tenantId/date/$today';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return GradingSummaryResponse.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      throw Exception(
        'Failed to load grading summary (${response.statusCode})',
      );
    }
  }
}
