import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'peeling_summary_response.dart';

class PeelingApiService {
  static const String baseUrl = 'https://fictilecore.com/api';

  Future<PeelingSummaryResponse> fetchTodaySummary(int tenantId) async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final url =
        '$baseUrl/peeling-reports/tenant/$tenantId/date/$today';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return PeelingSummaryResponse.fromJson(
        jsonDecode(response.body),
      );
    } else {
      throw Exception('Failed to load peeling summary');
    }
  }
}
