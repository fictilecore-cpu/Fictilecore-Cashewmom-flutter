import 'dart:convert';
import 'package:cashewmom/state/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';



class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  Map<String, dynamic>? accessData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    // Delay to safely access provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchAccessData();
    });
  }

  Future<void> fetchAccessData() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final tenantId = authProvider.tenantId;

      final response = await http.get(
        Uri.parse("https://fictilecore.com/api/setup/validate/$tenantId"),
      );

      if (response.statusCode == 200) {
        setState(() {
          accessData = json.decode(response.body);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Widget buildDetail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.w500, fontSize: 15)),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 15)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Access Details"), // ✅ SAFE TITLE
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : accessData == null
              ? const Center(child: Text("No data available"))
              : Padding(
                  padding: const EdgeInsets.all(20),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          // ✅ STATUS (SAFE)
                          buildDetail(
                            "Status",
                            accessData!["status"] ?? "Active",
                          ),

                          buildDetail(
                            "Start Date",
                            accessData!["startDate"] ?? "-",
                          ),

                          buildDetail(
                            "Valid Till",
                            accessData!["expiryDate"] ?? "-",
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}