import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:cashewmom/state/auth_provider.dart';

class AddEditAccountPage extends StatefulWidget {
  final Map<String, dynamic>? existingAccount; // null = Add New

  const AddEditAccountPage({super.key, this.existingAccount});

  @override
  State<AddEditAccountPage> createState() => _AddEditAccountPageState();
}

class _AddEditAccountPageState extends State<AddEditAccountPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _accountNameCtrl;
  late TextEditingController _accountNumberCtrl;
  late TextEditingController _bankNameCtrl;
  late TextEditingController _branchNameCtrl;
  late TextEditingController _ifscCodeCtrl;
  late TextEditingController _swiftCodeCtrl;
  late TextEditingController _upiIdCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _websiteCtrl;
  late TextEditingController _industryCtrl;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _accountNameCtrl = TextEditingController(text: widget.existingAccount?['accountName'] ?? '');
    _accountNumberCtrl = TextEditingController(text: widget.existingAccount?['accountNumber'] ?? '');
    _bankNameCtrl = TextEditingController(text: widget.existingAccount?['bankName'] ?? '');
    _branchNameCtrl = TextEditingController(text: widget.existingAccount?['branchName'] ?? '');
    _ifscCodeCtrl = TextEditingController(text: widget.existingAccount?['ifscCode'] ?? '');
    _swiftCodeCtrl = TextEditingController(text: widget.existingAccount?['swiftCode'] ?? '');
    _upiIdCtrl = TextEditingController(text: widget.existingAccount?['upiId'] ?? '');
    _emailCtrl = TextEditingController(text: widget.existingAccount?['email'] ?? '');
    _phoneCtrl = TextEditingController(text: widget.existingAccount?['phone'] ?? '');
    _websiteCtrl = TextEditingController(text: widget.existingAccount?['website'] ?? '');
    _industryCtrl = TextEditingController(text: widget.existingAccount?['industry'] ?? '');
  }

  @override
  void dispose() {
    _accountNameCtrl.dispose();
    _accountNumberCtrl.dispose();
    _bankNameCtrl.dispose();
    _branchNameCtrl.dispose();
    _ifscCodeCtrl.dispose();
    _swiftCodeCtrl.dispose();
    _upiIdCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _websiteCtrl.dispose();
    _industryCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveAccount() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final tenantId = auth.tenantId;

      if (tenantId == null) throw Exception("Tenant ID not found");

      final payload = {
        "accountName": _accountNameCtrl.text.trim(),
        "accountNumber": _accountNumberCtrl.text.trim(),
        "bankName": _bankNameCtrl.text.trim(),
        "branchName": _branchNameCtrl.text.trim(),
        "ifscCode": _ifscCodeCtrl.text.trim().toUpperCase(),
        "swiftCode": _swiftCodeCtrl.text.trim().toUpperCase(),
        "upiId": _upiIdCtrl.text.trim(),
        "email": _emailCtrl.text.trim(),
        "phone": _phoneCtrl.text.trim(),
        "website": _websiteCtrl.text.trim(),
        "industry": _industryCtrl.text.trim(),
        "status": "active",           // Default status
      };

      final url = 'https://fictilecore.com/api/tenants/$tenantId/accounts';

      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Account created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true); // Return success to refresh list
        }
      } else {
        throw Exception('Failed to create account. Status: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Bank Account'),
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Account Information", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),

              _buildTextField(_accountNameCtrl, "Account Holder Name", Icons.person, isRequired: true),
              const SizedBox(height: 16),
              _buildTextField(_accountNumberCtrl, "Account Number", Icons.numbers, isRequired: true),

              const SizedBox(height: 24),

              Text("Bank Details", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),

              _buildTextField(_bankNameCtrl, "Bank Name", Icons.business),
              const SizedBox(height: 16),
              _buildTextField(_branchNameCtrl, "Branch Name", Icons.location_on_outlined),
              const SizedBox(height: 16),
              _buildTextField(_ifscCodeCtrl, "IFSC Code", Icons.code, textCapitalization: TextCapitalization.characters),
              const SizedBox(height: 16),
              _buildTextField(_swiftCodeCtrl, "SWIFT Code (Optional)", Icons.language),

              const SizedBox(height: 24),

              Text("Contact & Digital Info", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),

              _buildTextField(_upiIdCtrl, "UPI ID", Icons.payment),
              const SizedBox(height: 16),
              _buildTextField(_emailCtrl, "Email Address", Icons.email_outlined, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 16),
              _buildTextField(_phoneCtrl, "Phone Number", Icons.phone_outlined, keyboardType: TextInputType.phone),
              const SizedBox(height: 16),
              _buildTextField(_websiteCtrl, "Website", Icons.web),
              const SizedBox(height: 16),
              _buildTextField(_industryCtrl, "Industry", Icons.work_outline),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveAccount,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Save Account', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isRequired = false,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      validator: isRequired
          ? (value) => (value == null || value.trim().isEmpty) ? '$label is required' : null
          : null,
    );
  }
}