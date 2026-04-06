import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'SetupPage.dart';

class RegisterTenantPage extends StatefulWidget {
  const RegisterTenantPage({super.key});

  @override
  State<RegisterTenantPage> createState() => _RegisterTenantPageState();
}

class _RegisterTenantPageState extends State<RegisterTenantPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final tenantNameCtrl = TextEditingController();
  final gstCtrl = TextEditingController();
  final cinCtrl = TextEditingController();
  final line1Ctrl = TextEditingController();
  final line2Ctrl = TextEditingController();
  final streetCtrl = TextEditingController();
  final cityCtrl = TextEditingController();
  final districtCtrl = TextEditingController();
  final stateCtrl = TextEditingController();
  final pinCtrl = TextEditingController();

  bool _isSubmitting = false;
  String _selectedCountry = 'India';

  final List<String> _countries = [
    'India', 'United States', 'United Kingdom', 'Canada', 'Australia',
    'Germany', 'France', 'Japan', 'China', 'Singapore', // top ones first
    // ... (you can keep your full list here)
  ];

  final _gstRegex = RegExp(r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$');

  final _apiUrl = 'https://fictilecore.com/api/tenants';

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final payload = {
      "tenantName": tenantNameCtrl.text.trim(),
      "gstNumber": gstCtrl.text.trim().toUpperCase(),
      "cinNumber": cinCtrl.text.trim().isEmpty ? null : cinCtrl.text.trim(),
      "address": {
        "line1": line1Ctrl.text.trim(),
        "line2": line2Ctrl.text.trim(),
        "street": streetCtrl.text.trim(),
        "city": cityCtrl.text.trim(),
        "district": districtCtrl.text.trim(),
        "state": stateCtrl.text.trim(),
        "pinCode": pinCtrl.text.trim(),
        "country": _selectedCountry,
      },
    };

    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => SetupPage(
              tenantId: data['id'],
              tenantName: data['tenantName'],
            ),
          ),
        );
      } else {
        _showSnack("Failed: ${response.body}");
      }
    } catch (e) {
      _showSnack("Error: $e");
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  void dispose() {
    tenantNameCtrl.dispose();
    gstCtrl.dispose();
    cinCtrl.dispose();
    line1Ctrl.dispose();
    line2Ctrl.dispose();
    streetCtrl.dispose();
    cityCtrl.dispose();
    districtCtrl.dispose();
    stateCtrl.dispose();
    pinCtrl.dispose();
    super.dispose();
  }

  InputDecoration _inputDeco(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: Colors.deepPurple),
      filled: true,
      fillColor: Colors.white.withOpacity(0.85),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isTablet = width >= 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 40 : 24,
              vertical: 32,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isTablet ? 600 : width * 0.92,
              ),
              child: Card(
                elevation: 12,
                shadowColor: Colors.deepPurple.withOpacity(0.15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Padding(
                  padding: EdgeInsets.all(isTablet ? 48 : 32),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header with logo
                        Center(
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontFamily: 'Billabong',
                                fontSize: isTablet ? 56 : 48,
                                letterSpacing: 4.0,
                                height: 1.0,
                              ),
                              children: const [
                                TextSpan(text: 'C', style: TextStyle(color: Color(0xFF22C55E))),
                                TextSpan(text: 'A', style: TextStyle(color: Color(0xFF06B6D4))),
                                TextSpan(text: 'S', style: TextStyle(color: Color(0xFFF59E0B))),
                                TextSpan(text: 'H', style: TextStyle(color: Color(0xFFF97316))),
                                TextSpan(text: 'E', style: TextStyle(color: Color(0xFF6366F1))),
                                TextSpan(text: 'W ', style: TextStyle(color: Color(0xFF3B82F6))),
                                TextSpan(text: 'M', style: TextStyle(color: Color(0xFF8B5CF6))),
                                TextSpan(text: 'O', style: TextStyle(color: Color(0xFFEC4899))),
                                TextSpan(text: 'M', style: TextStyle(color: Color(0xFFEF4444))),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          'Tenant Registration',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isTablet ? 24 : 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple.shade800,
                          ),
                        ),

                        const SizedBox(height: 40),

                        // Basic Info Section
                        _sectionHeader('Basic Information'),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: tenantNameCtrl,
                          decoration: _inputDeco('Company Name *'),
                          validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: gstCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: _inputDeco('GST Number *', hint: '22AAAAA0000A1Z5'),
                          validator: (v) {
                            final val = v?.trim().toUpperCase() ?? '';
                            if (val.isEmpty) return 'Required';
                            if (!_gstRegex.hasMatch(val)) return 'Invalid GST format';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: cinCtrl,
                          decoration: _inputDeco('CIN Number (Optional)'),
                        ),
                        const SizedBox(height: 32),

                        // Address Section
                        _sectionHeader('Registered Address'),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: line1Ctrl,
                          decoration: _inputDeco('Address Line 1 *'),
                          validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: line2Ctrl,
                          decoration: _inputDeco('Address Line 2'),
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: streetCtrl,
                          decoration: _inputDeco('Street / Road *'),
                          validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: cityCtrl,
                          decoration: _inputDeco('City / Taluka *'),
                          validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: districtCtrl,
                          decoration: _inputDeco('District *'),
                          validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: stateCtrl,
                          decoration: _inputDeco('State / Province *'),
                          validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: pinCtrl,
                          keyboardType: TextInputType.number,
                          decoration: _inputDeco('PIN / ZIP Code *'),
                          validator: (v) => (v?.trim().length ?? 0) < 4 ? 'Invalid PIN' : null,
                        ),
                        const SizedBox(height: 16),

                        DropdownButtonFormField<String>(
                          value: _selectedCountry,
                          decoration: _inputDeco('Country *'),
                          items: _countries.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                          onChanged: (v) => setState(() => _selectedCountry = v!),
                        ),

                        const SizedBox(height: 40),

                        // Submit Button
                        SizedBox(
                          height: 56,
                          child: ElevatedButton.icon(
                            onPressed: _isSubmitting ? null : _submit,
                            icon: _isSubmitting
                                ? const SizedBox.shrink()
                                : const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                            label: _isSubmitting
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 3,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : const Text(
                                    'Continue',
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple.shade600,
                              foregroundColor: Colors.white,
                              elevation: 8,
                              shadowColor: Colors.deepPurple.withOpacity(0.4),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.deepPurple.shade800,
      ),
    );
  }
}