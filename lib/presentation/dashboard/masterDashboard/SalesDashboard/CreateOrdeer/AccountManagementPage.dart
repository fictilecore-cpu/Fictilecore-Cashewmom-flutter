import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:cashewmom/state/auth_provider.dart';

// Import your AddEditAccountPage (update path if needed)
import 'AddEditAccountPage.dart';   // <-- Make sure this path is correct

class AccountManagementPage extends StatefulWidget {
  const AccountManagementPage({super.key});

  @override
  State<AccountManagementPage> createState() => _AccountManagementPageState();
}

class _AccountManagementPageState extends State<AccountManagementPage> {
  List<Map<String, dynamic>> _accounts = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchAllAccounts();
  }

  // ====================== FETCH ALL ACCOUNTS ======================
  Future<void> _fetchAllAccounts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final tenantId = auth.tenantId;

      if (tenantId == null) throw Exception("Tenant ID not found");

      final url = 'https://fictilecore.com/api/tenants/$tenantId/accounts/all';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _accounts = List<Map<String, dynamic>>.from(data);
        });
      } else {
        throw Exception('Failed to load accounts (${response.statusCode})');
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ====================== TOGGLE STATUS (PATCH) ======================
  Future<void> _toggleStatus(Map<String, dynamic> account) async {
    final accountId = account['id'];
    final currentStatus = (account['status'] ?? 'inactive').toString().toLowerCase();
    final newStatus = currentStatus == 'active' ? 'inactive' : 'active';

    // Confirmation Dialog
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${newStatus.toUpperCase()} Account?'),
        content: Text(
          'Are you sure you want to ${newStatus} "${account['accountName']}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(newStatus.toUpperCase(), style: const TextStyle(color: Colors.orange)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final tenantId = auth.tenantId;

      final url = 'https://fictilecore.com/api/tenants/$tenantId/accounts/$accountId/status';

      final response = await http.patch(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"status": newStatus}),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _fetchAllAccounts();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Account is now ${newStatus.toUpperCase()}'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        throw Exception('Failed to update status: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // ====================== DELETE ACCOUNT ======================
  Future<void> _deleteAccount(Map<String, dynamic> account) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: Text(
          'Are you sure you want to permanently delete "${account['accountName']}"?\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final tenantId = auth.tenantId;
      final accountId = account['id'];

      final url = 'https://fictilecore.com/api/tenants/$tenantId/accounts/$accountId';

      final response = await http.delete(Uri.parse(url));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _fetchAllAccounts();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Account deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        throw Exception('Failed to delete account (${response.statusCode})');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // ====================== ADD / EDIT ACCOUNT ======================
  void _navigateToAddEdit({Map<String, dynamic>? account}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditAccountPage(existingAccount: account),
      ),
    );

    // Refresh list if add or edit was successful
    if (result == true && mounted) {
      _fetchAllAccounts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Bank Accounts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchAllAccounts,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddEdit(),
        icon: const Icon(Icons.add),
        label: const Text('Add New Account'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 60, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Error: $_errorMessage', textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _fetchAllAccounts,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _accounts.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.account_balance_outlined, size: 80, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No bank accounts found', style: TextStyle(fontSize: 18)),
                          Text('Tap "+" to add your first account'),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _fetchAllAccounts,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _accounts.length,
                        itemBuilder: (context, index) {
                          final account = _accounts[index];
                          final status = (account['status'] ?? 'inactive').toString().toLowerCase();
                          final isActive = status == 'active';

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 3,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              account['accountName'] ?? 'Unnamed Account',
                                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              "A/c: ${account['accountNumber'] ?? 'N/A'}",
                                              style: TextStyle(fontSize: 15, color: Colors.grey[700]),
                                            ),
                                            if (account['bankName'] != null)
                                              Text(
                                                "${account['bankName']} ${account['branchName'] != null ? '• ${account['branchName']}' : ''}",
                                                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                                              ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: isActive ? Colors.green.shade100 : Colors.red.shade100,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          isActive ? 'ACTIVE' : 'INACTIVE',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: isActive ? Colors.green.shade800 : Colors.red.shade800,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      // Toggle Status
                                      TextButton.icon(
                                        icon: Icon(
                                          isActive ? Icons.pause_circle_outlined : Icons.play_circle_outlined,
                                          color: isActive ? Colors.orange : Colors.green,
                                        ),
                                        label: Text(
                                          isActive ? 'Deactivate' : 'Activate',
                                          style: TextStyle(color: isActive ? Colors.orange : Colors.green),
                                        ),
                                        onPressed: () => _toggleStatus(account),
                                      ),

                                      const SizedBox(width: 12),

                           
                               

                                      // Delete
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        tooltip: 'Delete Account',
                                        onPressed: () => _deleteAccount(account),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}