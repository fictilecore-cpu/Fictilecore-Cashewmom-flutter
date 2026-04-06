/* ===========================
   Calibration Summary Model
   =========================== */
class CalibrationSummaryResponse {
  final String date;
  final double totalProductionQty;
  final Map<String, double> sizeWiseProductionQty;

  CalibrationSummaryResponse({
    required this.date,
    required this.totalProductionQty,
    required this.sizeWiseProductionQty,
  });

  factory CalibrationSummaryResponse.fromJson(Map<String, dynamic> json) {
    return CalibrationSummaryResponse(
      date: json['date'] ?? '',
      totalProductionQty:
          (json['totalProductionQty'] as num?)?.toDouble() ?? 0.0,
      sizeWiseProductionQty: json['sizeWiseProductionQty'] != null
          ? Map<String, double>.from(
              (json['sizeWiseProductionQty'] as Map).map(
                (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
              ),
            )
          : {}, // If null, use empty map
    );
  }
}