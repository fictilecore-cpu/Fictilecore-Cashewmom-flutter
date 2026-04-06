class GradingSummaryResponse {
  final double totalGradingSum;

  GradingSummaryResponse({
    required this.totalGradingSum,
  });

  factory GradingSummaryResponse.fromJson(Map<String, dynamic> json) {
    return GradingSummaryResponse(
      totalGradingSum: (json['totalGradingSum'] ?? 0).toDouble(),
    );
  }
}
