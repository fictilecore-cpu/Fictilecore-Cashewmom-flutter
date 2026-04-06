class PeelingSummaryResponse {
  final String date;
  final double totalPeelingSum;
  final Map<String, double> cuttingLineWiseTotalRoasted;

  PeelingSummaryResponse({
    required this.date,
    required this.totalPeelingSum,
    required this.cuttingLineWiseTotalRoasted,
  });

  factory PeelingSummaryResponse.fromJson(Map<String, dynamic> json) {
    return PeelingSummaryResponse(
      date: json['date'],
      totalPeelingSum:
          (json['totalPeelingSum'] as num).toDouble(),
      cuttingLineWiseTotalRoasted:
          Map<String, double>.from(
            (json['cuttingLineWiseTotalRoasted'] as Map)
                .map((k, v) => MapEntry(k.toString(), (v as num).toDouble())),
          ),
    );
  }
}
