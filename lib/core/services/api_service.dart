import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:cashewmom/core/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = "https://fictilecore.com/api";

  // -------------------------------
  // COMMON HEADERS
  // -------------------------------
  Map<String, String> _headers({String? token}) {
    return {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  // ---------------------------------------------------
  // LOGIN REQUEST
  // ---------------------------------------------------
  Future<Map<String, dynamic>?> login(
    String identifier,
    String password,
  ) async {
    try {
      final url = Uri.parse("$baseUrl/employees/login");

      final response = await http.post(
        url,
        headers: _headers(),
        body: jsonEncode({"identifier": identifier, "password": password}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ---------------------------------------------------
  // TOKEN VALIDATION
  // ---------------------------------------------------
  Future<Map<String, dynamic>?> validateToken(String token) async {
    try {
      final url = Uri.parse("$baseUrl/employees/validate");

      final response = await http.get(url, headers: _headers(token: token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["valid"] == true) {
          return data;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ---------------------------------------------------
  // FETCH REPORTS BY TENANT
  // ---------------------------------------------------
  Future<List<dynamic>?> fetchReportsByTenant(int tenantId) async {
    try {
      final url = Uri.parse("$baseUrl/calibration-reports/tenant/$tenantId");

      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> submitCalibrationTasks({
    required int tenantId,
    required int employeeId,
    required List<Map<String, dynamic>> tasks,
  }) async {
    try {
      final url = Uri.parse(
        "$baseUrl/calibration-reports/tenant/$tenantId/employee/$employeeId",
      );

      final body = tasks.map((task) {
        final qty = task["productionQty"] as double;

        return {
          "date": task["date"].split("T")[0],
          "lotMark": task["lot"],
          "origin": task["origin"],
          "perBagWeight": task["perBagWeight"],
          "sizeRange": task["size"],
          "noOfBags": (task["totalBags"] as int).toDouble(),
          "productionQty": qty,
          "totalProductionMts": qty,
          "percentage": task["percentage"],
          "countPerKg": task["countPerKg"],
          "tenant": {"id": tenantId},
          "employee": {"id": employeeId},
        };
      }).toList();

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<List<dynamic>?> fetchPendingShellingReports({
    required int tenantId,
  }) async {
    try {
      final url = Uri.parse(
        "$baseUrl/shelling-reports/tenant/$tenantId/pending",
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  // ApiService.dart

  Future<List<dynamic>?> fetchPendingBormaReports({
    required int tenantId,
  }) async {
    try {
      final url = Uri.parse(
        "$baseUrl/shelling-reports/tenant/$tenantId/pending",
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  Future<List<dynamic>?> fetchPendingCalibrationReports({
    required int tenantId,
  }) async {
    try {
      final url = Uri.parse(
        "$baseUrl/calibration-reports/tenant/$tenantId/pending",
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      }

      return null;
    } catch (_) {
      return null;
    }
  }

Future<bool> submitRoastingReport({
  required int tenantId,
  required int employeeId,
  required Map<String, dynamic> report,
  required String cookingTime,
  required String roaster,
  required String roastDuration,
  required String soackingMoisture,
  required String moistureAfterRoast,
  required String totalRoasted,
  required String note,
}) async {
  try {
    final url = Uri.parse(
      "$baseUrl/roasting-reports/tenant/$tenantId/employee/$employeeId",
    );

    final payload = {
      "lotMark": report["lotMark"],
      "origin": report["origin"],
      "sizeRange": report["sizeRange"],
      "status": "Pending",
      "cookingTime": cookingTime,
      "roasterName": roaster,
      "roastingDuration": roastDuration,
      "soackingMoisture": soackingMoisture,
      "moistureAfterRoasting": moistureAfterRoast,
      "totalRoasted": totalRoasted,
      "note":note,
    };

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(payload),
    );

    return response.statusCode == 200 || response.statusCode == 201;
  } catch (e) {
    debugPrint(e.toString());
    return false;
  }
}
Future<bool> closeCalibrationTask({
  required int tenantId,
  required int taskId,
}) async {
  try {
    final url = Uri.parse("$baseUrl/calibration-reports/$taskId");

    final response = await http.patch(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "tenant": {"id": tenantId},
        "status": "Completed",
      }),
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return true;
    } else {
      debugPrint("Close task failed: ${response.body}");
      return false;
    }
  } on TimeoutException {
    debugPrint("API Timeout while closing task");
    return false;
  } on SocketException {
    debugPrint("Network error while closing task");
    return false;
  } catch (e) {
    debugPrint("Unexpected error: $e");
    return false;
  }
}




  Future<List<Map<String, dynamic>>> fetchCookingReports({
    required int tenantId,
    required int employeeId,
  }) async {
    try {
      final url = Uri.parse(
        "$baseUrl/roasting-reports/tenant/$tenantId/employee/$employeeId",
      );

      final response = await http.get(url);

      if (response.statusCode != 200) return [];

      final List<dynamic> data = jsonDecode(response.body);

      final reports = data.map<Map<String, dynamic>>((report) {
        String lot = '';
        if (report["lotMark"] != null &&
            report["lotMark"].toString().contains("-")) {
          lot = report["lotMark"].split("-")[0];
        }

        return {
          "id": report["id"],
          "lot": lot,
          "date": report["date"] ?? '',
          "origin": report["origin"] ?? '',
          "size": report["sizeRange"] ?? '',
          "totalBags": report["noOfBags"]?.toInt() ?? 0,
          "productionQty": report["productionQty"] ?? 0,
          "percentage": report["percentage"] ?? 0,
          "countPerKg": report["countPerKg"] ?? 0,
          "status": report["status"] ?? '',

          // Cooking
          "cookingTime": report["cookingTime"] ?? '',
          "dryRcnMoisture": report["dryRcnMoisture"] ?? '',

          // Roasting
          "roasterName": report["roasterName"] ?? '',
          "tempForVnMachine": report["tempForVnMachine"] ?? '',
          "roastingDuration": report["roastingDuration"] ?? '',
          "soackingMoisture": report["soackingMoisture"] ?? '',
          "moistureAfterRoasting": report["moistureAfterRoasting"] ?? '',
          "totalRoasted": report["totalRoasted"] ?? '',
          "cuttingLine": report["cuttingLine"] ?? '',
        };
      }).toList();

      /// sort latest first
      reports.sort((a, b) {
        final ad = DateTime.tryParse(a["date"] ?? '') ?? DateTime(1970);
        final bd = DateTime.tryParse(b["date"] ?? '') ?? DateTime(1970);
        return bd.compareTo(ad);
      });

      return reports;
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchShellingReports({
    required int tenantId,
    required int employeeId,
  }) async {
    try {
      final url = Uri.parse(
        "$baseUrl/shelling-reports/tenant/$tenantId/employee/$employeeId",
      );

      final response = await http.get(url);

      if (response.statusCode != 200) return [];

      final List<dynamic> data = jsonDecode(response.body);

      final reports = data.map<Map<String, dynamic>>((report) {
        String lot = '';
        if (report["lotMark"] != null &&
            report["lotMark"].toString().contains("-")) {
          lot = report["lotMark"].split("-")[0];
        }

        return {
          "id": report["id"],
          "lot": lot,
          "date": report["date"] ?? '',
          "origin": report["origin"] ?? '',
          "size": report["sizeRange"] ?? '',
          "totalBags": report["noOfBags"]?.toInt() ?? 0,
          "productionQty": report["productionQty"] ?? 0,
          "percentage": report["percentage"] ?? 0,
          "countPerKg": report["countPerKg"] ?? 0,
          "status": report["status"] ?? '',

          // Cooking
          "cookingTime": report["cookingTime"] ?? '',
          "dryRcnMoisture": report["dryRcnMoisture"] ?? '',

          // Roasting
          "roasterName": report["roasterName"] ?? '',
          "tempForVnMachine": report["tempForVnMachine"] ?? '',
          "roastingDuration": report["roastingDuration"] ?? '',
          "soackingMoisture": report["soackingMoisture"] ?? '',
          "moistureAfterRoasting": report["moistureAfterRoasting"] ?? '',
          "totalRoasted": report["totalRoasted"] ?? '',
          "cuttingLine": report["cuttingLine"] ?? '',
        };
      }).toList();

      // sort latest first
      reports.sort((a, b) {
        final ad = DateTime.tryParse(a["date"] ?? '') ?? DateTime(1970);
        final bd = DateTime.tryParse(b["date"] ?? '') ?? DateTime(1970);
        return bd.compareTo(ad);
      });

      return reports;
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchRoastingReports({
    required int tenantId,
  }) async {
    try {
      final url = Uri.parse(
        "$baseUrl/roasting-reports/tenant/$tenantId/pending",
      );

      final response = await http.get(url);
      if (response.statusCode != 200) return [];

      final List<dynamic> data = jsonDecode(response.body);

      // Sort newest first
      data.sort((a, b) {
        final ad = DateTime.tryParse(a["date"] ?? '') ?? DateTime(1970);
        final bd = DateTime.tryParse(b["date"] ?? '') ?? DateTime(1970);
        return bd.compareTo(ad);
      });

      return List<Map<String, dynamic>>.from(data);
    } catch (_) {
      return [];
    }
  }

  Future<bool> submitShellingReport({
    required int tenantId,
    required int employeeId,
    required Map<String, dynamic> report,
    required String wholes,
    required String broken,
    required String rejection,
    required String uncut,
    required String partly,
  }) async {
    final postUrl = Uri.parse(
      "$baseUrl/shelling-reports/tenant/$tenantId/employee/$employeeId",
    );
    final patchUrl = Uri.parse("$baseUrl/roasting-reports/${report["id"]}");

    final payload = {
      "lotMark": report["lotMark"],
      "origin": report["origin"],
      "sizeRange": report["sizeRange"],
      "noOfBags": report["noOfBags"],
      "productionQty": report["productionQty"],
      "percentage": report["percentage"],
      "countPerKg": report["countPerKg"],
      "totalProductionMts": report["totalProductionMts"],
      "cookingTime": report["cookingTime"],
      "dryRcnMoisture": report["dryRcnMoisture"],
      "roasterName": report["roasterName"],
      "tempForVnMachine": report["tempForVnMachine"],
      "roastingDuration": report["roastingDuration"],
      "soackingMoisture": report["soackingMoisture"],
      "moistureAfterRoasting": report["moistureAfterRoasting"],
      "totalRoasted": report["totalRoasted"],

      "wholes": double.tryParse(wholes),
      "broken": double.tryParse(broken),
      "rejection": double.tryParse(rejection),
      "uncut": double.tryParse(uncut),
      "partly": double.tryParse(partly),

      "tenant": {"id": tenantId},
      "employee": {"id": employeeId},
    };

    try {
      final postRes = await http.post(
        postUrl,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      if (postRes.statusCode != 200 && postRes.statusCode != 201) return false;

      final patchRes = await http.patch(
        patchUrl,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"status": "Completed"}),
      );

      return patchRes.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<dynamic> fetchReportsByTenantAndDate(
    int tenantId,
    String formattedDate,
  ) async {}


Future<dynamic> getRequest(String endpoint) async {
  final token = await StorageService().getToken();

  final response = await http.get(
    Uri.parse("$baseUrl$endpoint"),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  }

  return null;
}



// ---------------------------------------------------
// FETCH FINAL REPORT BY LOTMARK
// ---------------------------------------------------
Future<Map<String, dynamic>?> fetchFinalReport({
  required String lotMark,
  required int tenantId,
}) async {
  try {
    final uri = Uri.parse("$baseUrl/final-reports/report").replace(
      queryParameters: {
        "lotMark": lotMark,
        "tenantId": tenantId.toString(),
      },
    );

    final response = await http
        .get(
          uri,
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));

    // ✅ Success
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      } else {
        debugPrint("Unexpected response format: ${response.body}");
        return null;
      }
    }

    // ❌ Client or server error
    debugPrint(
        "Final Report API Error: ${response.statusCode} - ${response.body}");
    return null;
  } on TimeoutException {
    debugPrint("Final Report API Timeout");
    return null;
  } catch (e) {
    debugPrint("Final Report API Exception: $e");
    return null;
  }
}
}