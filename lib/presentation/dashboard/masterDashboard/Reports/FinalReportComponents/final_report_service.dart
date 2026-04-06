import 'package:cashewmom/core/services/api_service.dart';

class FinalReportService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>?> fetchFinalReport({
    required String lotMark,
    required int tenantId,
  }) async {
    try {
      final data = await _apiService.fetchFinalReport(
        lotMark: lotMark,
        tenantId: tenantId,
      );
      return data;
    } catch (e) {
      rethrow; // Let the UI handle the error
    }
  }
}