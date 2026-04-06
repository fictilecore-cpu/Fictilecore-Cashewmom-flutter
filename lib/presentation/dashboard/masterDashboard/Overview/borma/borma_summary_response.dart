class BormaSummaryResponse {
  final String date;
  final double totalBormaSum;
  final Map<String, double> cuttingLineWiseTotalRoasted;

  BormaSummaryResponse({
    required this.date,
    required this.totalBormaSum,
    required this.cuttingLineWiseTotalRoasted,
  });

  factory BormaSummaryResponse.fromJson(Map<String, dynamic> json) {
    return BormaSummaryResponse(
      date: json['date'],
      totalBormaSum: (json['totalBormaSum'] as num).toDouble(),
      cuttingLineWiseTotalRoasted: Map<String, double>.from(
        (json['cuttingLineWiseTotalRoasted'] as Map).map(
          (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
        ),
      ),
    );
  }

  get reports => null;
}
