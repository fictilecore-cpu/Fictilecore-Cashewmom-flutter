import 'dart:convert';

import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/roasting/RoastingSummaryResponse.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class RoastingApiService {
  static const String baseUrl = 'https://fictilecore.com/api';

  Future<RoastingSummaryResponse> fetchTodaySummary(int tenantId) async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final url =
        '$baseUrl/roasting-reports/tenant/$tenantId/date/$today';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return RoastingSummaryResponse.fromJson(
        jsonDecode(response.body),
      );
    } else {
      throw Exception('Failed to load Roasting summary');
    }
  }
}
