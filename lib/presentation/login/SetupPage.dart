
import 'package:cashewmom/presentation/login/DirectorPage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SetupPage extends StatefulWidget {
  const SetupPage({
    super.key,
    required this.tenantId,
    required this.tenantName,
  });

  final int tenantId;
  final String tenantName;

  @override
  State<SetupPage> createState() =>
      _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  bool loading = false;

  final String accessType = "PREMIUM";
  final int durationDays = 29;

  final String baseUrl = "https://fictilecore.com/api/setup/start";

  Future<void> startnow() async {
    setState(() => loading = true);

    final url =
        "$baseUrl?tenantId=${widget.tenantId}&accessType=$accessType&durationDays=$durationDays";

    try {
      final response = await http.post(Uri.parse(url));

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => RegisterDirectorPage(
              tenantId: widget.tenantId,
              tenantName: widget.tenantName,
              gstNumber: "",
            ),
          ),
        );
      } else {
        _showSnack("failed to submit: ${response.body}");
      }
    } catch (e) {
      _showSnack("Error: $e");
    } finally {
      setState(() => loading = false); 
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Start Now"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// Header Icon
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.settings_outlined,
  
                      size: 42,
                      color: Colors.orange,
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// Title
                  const Text(
                    "Setup Completed",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  /// Tenant Name
                  Text(
                    widget.tenantName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),

                  const SizedBox(height: 16),

                  /// Description
                  const Text(
                    "Full access is enabled for 29 days.\n\n"
                    "You can use analytics, employee management, reports "
                    "and all available features.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 22),

                
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blueGrey.shade50, // neutral color
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.blueGrey.shade300, // neutral border
                      ),
                    ),
                    child: Column(
                      children: const [
                        Text(
                          "Current Access",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          "FULL • 29 DAYS",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color.fromARGB(255, 44, 147, 199),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  /// CTA Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: loading ? null : startnow,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: loading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              "Continue to Setup",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
