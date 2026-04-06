import 'package:flutter/foundation.dart';

class ShellingSummaryResponse {
  final String date;
  final double totalShelledSum;
  final Map<String, double> cuttingLineWiseTotalRoasted;
  final List<ShellingReportResponse> reports;

  ShellingSummaryResponse({
    required this.date,
    required this.totalShelledSum,
    required this.cuttingLineWiseTotalRoasted,
    required this.reports,
  });

  factory ShellingSummaryResponse.fromJson(Map<String, dynamic> json) {

    return ShellingSummaryResponse(
      date: json['date'],
      totalShelledSum: (json['totalShelledSum'] as num).toDouble(),
      cuttingLineWiseTotalRoasted: Map<String, double>.from(
        (json['cuttingLineWiseTotalRoasted'] as Map).map(
          (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
        ),
      ),
      reports: (json['reports'] as List)
          .map((e) => ShellingReportResponse.fromJson(e))
          .toList(),
    );
  }
}

class ShellingReportResponse {
  final String date;
  final String lotMark;
  final String origin;
  final String sizeRange;
  final double wholes;
  final double broken;
  final double rejection;
  final double uncut;
  final double partly;

  ShellingReportResponse({
    required this.date,
    required this.lotMark,
    required this.origin,
    required this.sizeRange,
    required this.wholes,
    required this.broken,
    required this.rejection,
    required this.uncut,
    required this.partly,
  });

  factory ShellingReportResponse.fromJson(Map<String, dynamic> json) {
    return ShellingReportResponse(
      date: json['date'],
      lotMark: json['lotMark'],
      origin: json['origin'],
      sizeRange: json['sizeRange'],
      wholes: double.parse(json['wholes'].toString()),
      broken: double.parse(json['broken'].toString()),
      rejection: double.parse(json['rejection'].toString()),
      uncut: double.parse(json['uncut'].toString()),
      partly: double.parse(json['partly'].toString()),
    );
  }
}
