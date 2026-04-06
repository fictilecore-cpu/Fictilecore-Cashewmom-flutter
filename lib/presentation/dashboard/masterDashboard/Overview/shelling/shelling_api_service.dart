import 'dart:convert';

import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/shelling/shelling_summary_response.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';


class ShellingApiService {
  static const String baseUrl = 'https://fictilecore.com/api';

  Future<ShellingSummaryResponse> fetchTodaySummary(int tenantId) async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final url = '$baseUrl/shelling-reports/tenant/$tenantId/date/$today';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return ShellingSummaryResponse.fromJson(
        jsonDecode(response.body),
      );
    } else {
      throw Exception('Failed to load shelling summary');
    }
  }
}
