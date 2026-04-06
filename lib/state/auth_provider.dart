import 'package:flutter/material.dart';
import '../core/services/storage_service.dart';
import '../core/services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  bool isLoggedIn = false;
  bool isLoading = true;

  Map<String, dynamic>? userData;
  String? _token;                    // ← Added: Store token in memory

  final StorageService storage = StorageService();
  final ApiService api = ApiService();

  // ==================== GETTERS ====================

  // Token Getter (CRITICAL for logo upload & authenticated APIs)
  String? get token => _token;

  String? get userRole => userData?["employee_role"] ?? userData?["role"];
  String? get employeeName => userData?["employee_name"];
  String? get employeeEmail => userData?["email"];
  String? get employeePhone => userData?["contact"];
  String? get tenantName => userData?["tenant_name"];

  int? get employeeId => userData?["employee_id"];
  int? get tenantId => userData?["tenant_id"];

  String? get gstNumber => userData?["gstNumber"];
  String? get contact => userData?["contact"];
  String? get email => userData?["email"];

  // Address Getters
  String? get addressLine1 => userData?["tenantAddress"]?["line1"];
  String? get addressLine2 => userData?["tenantAddress"]?["line2"];
  String? get street => userData?["tenantAddress"]?["street"];
  String? get city => userData?["tenantAddress"]?["city"];
  String? get district => userData?["tenantAddress"]?["district"];
  String? get state => userData?["tenantAddress"]?["state"];
  String? get pinCode => userData?["tenantAddress"]?["pinCode"];
  String? get country => userData?["tenantAddress"]?["country"];

  String get tenantAddress {
    final parts = [
      addressLine1,
      addressLine2,
      street,
      city,
      district,
      state,
    ].where((e) => e != null && e.isNotEmpty);

    final address = parts.join(", ");
    final pin = pinCode != null && pinCode!.isNotEmpty ? " - $pinCode" : "";
    return address.isEmpty ? "Address not available" : "$address$pin";
  }

  // ==================== AUTO LOGIN ====================
  Future<bool> tryAutoLogin() async {
    final savedToken = await storage.getToken();

    if (savedToken == null) {
      isLoggedIn = false;
      _token = null;
      notifyListeners();
      return false;
    }

    final response = await api.validateToken(savedToken);

    if (response != null && response["valid"] == true) {
      _token = savedToken;                    // ← Store token in memory
      _setUserDataFromResponse(response);
      isLoggedIn = true;
      notifyListeners();
      return true;
    }

    // Invalid/expired token
    await storage.clearToken();
    _token = null;
    isLoggedIn = false;
    userData = null;
    notifyListeners();
    return false;
  }

  // ==================== LOGIN ====================
  Future<bool> login(String username, String password) async {
    try {
      final response = await api.login(username, password);

      if (response != null && response["token"] != null) {
        final newToken = response["token"] as String;

        await storage.saveToken(newToken);
        _token = newToken;                    // ← Store token

        _setUserDataFromResponse(response);

        isLoggedIn = true;
        notifyListeners();
        return true;
      }

      return false;
    } catch (e) {
      debugPrint("Login Error: $e");
      return false;
    }
  }

  // ==================== HELPER METHOD ====================
  void _setUserDataFromResponse(Map<String, dynamic> response) {
    final tenantAddress = response["tenantAddress"] as Map<String, dynamic>? ?? {};

    userData = {
      // Employee Data
      "employee_id": response["employee_id"],
      "employee_name": response["employee_name"],
      "employee_role": response["employee_role"],

      // Tenant Data
      "tenant_id": response["tenant_id"],
      "tenant_name": response["tenant_name"],
      "gstNumber": response["gstNumber"],

      // Keep full nested address object
      "tenantAddress": tenantAddress,

      // Flat fields for backward compatibility
      "line1": tenantAddress["line1"],
      "line2": tenantAddress["line2"],
      "street": tenantAddress["street"],
      "city": tenantAddress["city"],
      "district": tenantAddress["district"],
      "state": tenantAddress["state"],
      "pinCode": tenantAddress["pinCode"],
      "country": tenantAddress["country"],

      // Fallback fields
      "role": response["employee_role"],
      "email": response["email"],
      "phone": response["phone"],
      "contact": response["contact"],
    };
  }

  // ==================== LOGOUT ====================
  Future<void> logout() async {
    await storage.clearToken();
    _token = null;
    userData = null;
    isLoggedIn = false;
    notifyListeners();
  }

  // ==================== CHECK LOGIN STATUS ====================
  Future<void> checkLoginStatus() async {
    isLoading = true;
    notifyListeners();

    await tryAutoLogin();

    isLoading = false;
    notifyListeners();
  }

  // ==================== WELCOME SCREEN ====================
  bool _welcomeAccepted = false;
  bool get welcomeAccepted => _welcomeAccepted;

  void acceptWelcome() {
    _welcomeAccepted = true;
    notifyListeners();
  }

  void resetWelcome() {
    _welcomeAccepted = false;
    notifyListeners();
  }
}