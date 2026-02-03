// ---------------------------------------------------------------
// FULL FIXED WORKING CODE (WITH VISIBLE BOTTOM NAV + PDF DOWNLOAD)
// ---------------------------------------------------------------

import 'dart:convert';
import 'package:factory_app/presentation/activity/EmployeeAttendancePage.dart';
import 'package:factory_app/presentation/dashboard/master/Employee/ViewAttendance/EmployeeAttendanceCalendarPage.dart';
import 'package:factory_app/presentation/login/login_controller.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../state/auth_provider.dart';
import '../activity/checkinScreenPage.dart';
import 'package:intl/intl.dart';

// ---------------- Main ---------------- //
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider()..checkLoginStatus(),
      child: const RootAppLoader(),
    ),
  );
}

class RootAppLoader extends StatelessWidget {
  const RootAppLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        // Still loading data?
        if (auth.isLoading) {
          return const MaterialApp(
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        // Not logged in?
        if (!auth.isLoggedIn) {
          return const MaterialApp(
            home: Scaffold(body: Center(child: Text("Please login first"))),
          );
        }

        // ✔ Logged in → pass dynamic values into the main app
        return PeelingDashboardApp(
          tenantName: auth.tenantName ?? "Tenant",
          tenantId: auth.tenantId ?? 1,
          employeeId: auth.employeeId ?? 1,
        );
      },
    );
  }
}

// ---------------- Dashboard App ---------------- //
class PeelingDashboardApp extends StatelessWidget {
  final String tenantName;
  final int tenantId;
  final int employeeId;

  const PeelingDashboardApp({
    super.key,
    required this.tenantName,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: tenantName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false, // 🔥 FIXED BOTTOM NAV BAR VISIBILITY ISSUE
        primarySwatch: Colors.blue,
      ),
      home: DashboardPage(
        tenantName: tenantName,
        tenantId: tenantId,
        employeeId: employeeId,
      ),
    );
  }
}

// ---------------- Dashboard Page ---------------- //
class DashboardPage extends StatefulWidget {
  final String tenantName;
  final int tenantId;
  final int employeeId;

  const DashboardPage({
    super.key,
    required this.tenantName,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  List<Map<String, dynamic>> tasksList = [];

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = <Widget>[
      CheckInPage(),
      TasksPage(tenantId: widget.tenantId, employeeId: widget.employeeId),

      ViewTasksPage(tenantId: widget.tenantId, employeeId: widget.employeeId),

      MorePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.tenantName} Dashboard'),
        centerTitle: true,
      ),

      body: _pages[_selectedIndex],

      // ---------------------------------------------------------------
      // FIXED BOTTOM NAVIGATION BAR (VISIBLE + CLEAR + NO OVERLAY)
      // ---------------------------------------------------------------
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        elevation: 12,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.black54,
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.login), label: 'Check-in'),
          BottomNavigationBarItem(icon: Icon(Icons.task), label: 'Tasks'),
          BottomNavigationBarItem(icon: Icon(Icons.view_list), label: 'View'),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
      ),
    );
  }
}

// ---------------- CheckIn Page ---------------- //

class CheckInPage extends StatelessWidget {
  const CheckInPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: true);

    final employeeName = auth.employeeName ?? "Employee";
    final role = auth.userRole ?? "Role";
    final email = auth.employeeEmail ?? "No Email";
    final phone = auth.employeePhone ?? "No Phone";

    return Scaffold(
      backgroundColor: const Color(0xfff2f3f7),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- TOP PROFILE CARD ----------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              margin: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    employeeName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    role,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.blueGrey,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.email, size: 18, color: Colors.grey),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          email,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.phone, size: 18, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(phone, style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ---------- TITLE ----------
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Text(
                "Quick Actions",
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
              ),
            ),

            const SizedBox(height: 10),

            // ---------- 4 BLOCK GRID ----------
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                padding: const EdgeInsets.all(16),
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [
                  _dashboardCard(
                    title: "Check In",
                    icon: Icons.login,
                    color: Colors.green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CheckInScreenPage(),
                        ),
                      );
                    },
                  ),

                  _dashboardCard(
                    title: "Attendance",
                    icon: Icons.event_available,
                    color: Colors.blue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const EmployeeAttendanceCalendarPage(),
                        ),
                      );
                    },
                  ),

                  _dashboardCard(
                    title: "Employees Attendance",
                    icon: Icons.dashboard,
                    color: Colors.orange,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ManagerEmployeeAttendancePage(),
                        ),
                      );
                    },
                  ),

                  _dashboardCard(
                    title: "B",
                    icon: Icons.storage,
                    color: Colors.purple,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- CARD WIDGET ----------
  Widget _dashboardCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Tasks Page (Fetch + PDF Download) ---------------- //


class TasksPage extends StatefulWidget {
  final int tenantId;
  final int employeeId;

  const TasksPage({
    super.key,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  bool isLoading = true;
  List<dynamic> reports = [];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  // ---------------------------------------------------
  // FETCH ROASTING REPORTS (PENDING)
  // ---------------------------------------------------
  Future<void> _loadReports() async {
    setState(() => isLoading = true);

    final url =
        "http://localhost:8080/api/borma-reports/tenant/${widget.tenantId}/pending";

    try {
      final res = await http.get(Uri.parse(url));

      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);

        data.sort((a, b) => (b["date"] ?? "").compareTo(a["date"] ?? ""));

        if (!mounted) return;
        setState(() {
          reports = data;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (_) {
      setState(() => isLoading = false);
    }
  }

  // ---------------------------------------------------
  // PATCH ROASTING STATUS → COMPLETED
  // ---------------------------------------------------
  Future<void> _markRoastingCompleted(int reportId) async {
    final url =
        "http://localhost:8080/api/borma-reports/tenant/${widget.tenantId}/report/$reportId";

    final res = await http.patch(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"status": "Completed"}),
    );
    if (res.statusCode != 200) {
      throw Exception("Failed to update Shelling status");
    }
  }

  // ---------------------------------------------------
  // UPDATE / SUBMIT DIALOG
  // ---------------------------------------------------
  void _openUpdateDialog(Map<String, dynamic> report) {
    final wholesCtrl = TextEditingController();
    final brokenCtrl = TextEditingController();
    final rejectionCtrl = TextEditingController();
    final uncutCtrl = TextEditingController();
    final partlyCtrl = TextEditingController();
    final totalCtrl = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Submit Shelling Output"),

          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🔒 READ-ONLY DATA
                _readOnlyRow("Lot Mark", report["lotMark"]),
                _readOnlyRow("Origin", report["origin"]),
                _readOnlyRow("Size Range", report["sizeRange"]),
                _readOnlyRow("No Of Bags", report["noOfBags"]),
                _readOnlyRow("Production Qty", report["productionQty"]),
                const Divider(height: 24),

                // ✏️ INPUTS
                _numberInput("Wholes", wholesCtrl),
                _numberInput("Broken", brokenCtrl),
                _numberInput("Rejection", rejectionCtrl),
                _numberInput("Uncut", uncutCtrl),
                _numberInput("Partly", partlyCtrl),
                _numberInput("Total", totalCtrl),
              ],
            ),
          ),

          actions: [
            // ❌ CANCEL
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancel"),
            ),

            // ✅ SUBMIT
            ElevatedButton(
              onPressed: () async {
                final payload = {
                  // ===== IDs & DATE =====
                  "id": report["id"],

                  // ===== ROASTING DATA (FROM API) =====
                  "lotMark": report["lotMark"],
                  "origin": report["origin"],
                  "perBagWeight": report["perBagWeight"],
                  "sizeRange": report["sizeRange"],
                  "noOfBags": report["noOfBags"],
                  "productionQty": report["productionQty"],
                  "totalProductionMts": report["totalProductionMts"],
                  "percentage": report["percentage"],
                  "countPerKg": report["countPerKg"],
                  "cookingTime": report["cookingTime"],
                  "dryRcnMoisture": report["dryRcnMoisture"],
                  "roasterName": report["roasterName"],
                  "tempForVnMachine": report["tempForVnMachine"],
                  "roastingDuration": report["roastingDuration"],
                  "soackingMoisture": report["soackingMoisture"],
                  "moistureAfterRoasting": report["moistureAfterRoasting"],
                  "totalRoasted": report["totalRoasted"],
                  "cuttingLine": report["cuttingLine"],

                  // ===== SHELLING DATA (USER INPUT) =====
                  "wholes": int.tryParse(wholesCtrl.text) ?? 0,
                  "broken": int.tryParse(brokenCtrl.text) ?? 0,
                  "rejection": int.tryParse(rejectionCtrl.text) ?? 0,
                  "uncut": int.tryParse(uncutCtrl.text) ?? 0,
                  "partly": int.tryParse(partlyCtrl.text) ?? 0,
                  "total": int.tryParse(totalCtrl.text) ?? 0,
                };

                try {
                  // 1️⃣ SUBMIT SHELLING
                  final postUrl =
                      "http://localhost:8080/api/peeling-reports/tenant/${widget.tenantId}/employee/${widget.employeeId}";

                  final postRes = await http.post(
                    Uri.parse(postUrl),
                    headers: {"Content-Type": "application/json"},
                    body: jsonEncode(payload),
                  );

                  if (postRes.statusCode != 200 && postRes.statusCode != 201) {
                    throw Exception("Shelling submission failed");
                  }

                  // 2️⃣ PATCH ROASTING STATUS
                  await _markRoastingCompleted(report["id"]);

                  if (!mounted) return;

                  // 3️⃣ CLOSE + REFRESH
                  Navigator.pop(dialogContext);
                  await _loadReports();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Submitted & Completed")),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              },
              child: const Text("Submit"),
            ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------
  // UI
  // ---------------------------------------------------
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (reports.isEmpty) {
      return const Center(child: Text("No reports found"));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: 1200,
        child: Column(
          children: [
            // ===== HEADER BAR =====
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blueGrey.shade700,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: const [
                  Expanded(child: _Header("Lot")),
                  Expanded(child: _Header("Origin")),
                  Expanded(child: _Header("Size")),
                  Expanded(child: _Header("Bags")),
                  Expanded(child: _Header("Qty")),
                  Expanded(child: _Header("Date")),
                  Expanded(child: _Header("Action")),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ===== TABLE ROWS =====
            ...reports.map((r) {
              final date = r["date"] != null
                  ? DateFormat('dd/MM/yyyy').format(DateTime.parse(r["date"]))
                  : "-";

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(child: Text(r["lotMark"] ?? "-")),
                      Expanded(child: Text(r["origin"] ?? "-")),
                      Expanded(child: Text(r["sizeRange"] ?? "-")),
                      Expanded(child: Text("${r["noOfBags"] ?? "-"}")),
                      Expanded(child: Text("${r["productionQty"] ?? "-"}")),
                      Expanded(child: Text(date)),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: r["status"] == "Completed"
                              ? null
                              : () => _openUpdateDialog(r),
                          child: Text(
                            r["status"] == "Completed" ? "Submitted" : "Update",
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------
  // HELPERS
  // ---------------------------------------------------
  Widget _readOnlyRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 6,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(value?.toString() ?? "-"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _numberInput(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

// ---------------------------------------------------
// HEADER WIDGET
// ---------------------------------------------------
class _Header extends StatelessWidget {
  final String title;
  const _Header(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    );
  }
}

// ---------------- View Tasks Page ---------------- //

class ViewTasksPage extends StatefulWidget {
  final int tenantId;
  final int employeeId; // kept for compatibility

  const ViewTasksPage({
    super.key,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  State<ViewTasksPage> createState() => _ViewTasksPageState();
}

class _ViewTasksPageState extends State<ViewTasksPage> {
  DateTime selectedDate = DateTime.now();
  bool isLoading = true;

  // Day summary
  double totalIssued = 0;
  double totalFinal = 0;
  double totalShort = 0;
  double totalPercent = 0;
  double totalShortPercent = 0;

  // Table rows
  List<dynamic> reports = [];

  String get formattedDate => DateFormat('yyyy-MM-dd').format(selectedDate);

  @override
  void initState() {
    super.initState();
    fetchReportsByDate();
  }

  // ---------------- SAFE DOUBLE PARSER ----------------
  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  // ---------------- API CALL ----------------
  Future<void> fetchReportsByDate() async {
    setState(() => isLoading = true);

    final url =
        "http://192.168.29.215:8080/api/peeling-reports/tenant/${widget.tenantId}/date/$formattedDate";

    try {
      final response = await http.get(Uri.parse(url));
      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          totalIssued = _toDouble(data['totalIssued']);
          totalFinal = _toDouble(data['totalFinal']);
          totalShort = _toDouble(data['totalShort']);
          totalPercent = _toDouble(data['totalPercent']);
          totalShortPercent = _toDouble(data['totalShortPercent']);
          reports = data['reports'] ?? [];
          isLoading = false;
        });
      } else {
        isLoading = false;
        _showError("Failed to load data (${response.statusCode})");
      }
    } catch (e) {
      isLoading = false;
      _showError("Error: $e");
    }
  }

  // ---------------- DATE CONTROLS ----------------
  void changeDate(int days) {
    setState(() {
      selectedDate = selectedDate.add(Duration(days: days));
    });
    fetchReportsByDate();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
      fetchReportsByDate();
    }
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Borma Daily Report"),
        centerTitle: true,
      ),
      backgroundColor: Colors.grey.shade100,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // DATE CONTROLS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () => changeDate(-1),
                      ),
                      TextButton(
                        onPressed: pickDate,
                        child: Text(
                          DateFormat('dd MMM yyyy').format(selectedDate),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () => changeDate(1),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // SUMMARY CARD
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text(
                            "Day Summary",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),

                          _summaryRow("Total Issued", totalIssued),
                          _summaryRow("Total Final", totalFinal),
                          _summaryRow("Total Short", totalShort),

                          const Divider(height: 30),

                          _summaryRow("% Final", totalPercent, isPercent: true),
                          _summaryRow(
                            "% Short",
                            totalShortPercent,
                            isPercent: true,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // TABLE
                  if (reports.isEmpty)
                    const Text("No data available for this date")
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: MaterialStateProperty.all(
                          Colors.blue.shade50,
                        ),
                        columns: const [
                          DataColumn(label: Text("Lot")),
                          DataColumn(label: Text("Issued")),
                          DataColumn(label: Text("Final")),
                          DataColumn(label: Text("Short")),
                          DataColumn(label: Text("% Final")),
                          DataColumn(label: Text("% Short")),
                          DataColumn(label: Text("Employee")),
                        ],
                        rows: reports.map((r) {
                          return DataRow(
                            cells: [
                              DataCell(Text(r['lot'] ?? r['lotMark'] ?? '-')),
                              DataCell(
                                Text(
                                  _toDouble(
                                    r['totalIssued'],
                                  ).toStringAsFixed(2),
                                ),
                              ),
                              DataCell(
                                Text(
                                  _toDouble(r['totalFinal']).toStringAsFixed(2),
                                ),
                              ),
                              DataCell(
                                Text(
                                  _toDouble(r['totalShort']).toStringAsFixed(2),
                                ),
                              ),
                              DataCell(
                                Text(
                                  _toDouble(
                                    r['totalPercent'],
                                  ).toStringAsFixed(2),
                                ),
                              ),
                              DataCell(
                                Text(
                                  _toDouble(
                                    r['totalShortPercent'],
                                  ).toStringAsFixed(2),
                                ),
                              ),
                              DataCell(Text(r['employeeName'] ?? '-')),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  // ---------------- HELPERS ----------------
  Widget _summaryRow(String label, double value, {bool isPercent = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(
            isPercent
                ? "${value.toStringAsFixed(2)} %"
                : value.toStringAsFixed(2),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

// ---------------- More Page ---------------- //

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text("More"),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildProfileCard(auth),
          const SizedBox(height: 16),

          _buildSectionTitle("Management"),
          _buildTile(
            icon: Icons.people_alt_outlined,
            title: "User Management",
            onTap: () {},
          ),
          _buildTile(
            icon: Icons.badge_outlined,
            title: "Employee Management",
            onTap: () {},
          ),
          _buildTile(
            icon: Icons.analytics_outlined,
            title: "Attendance Reports",
            onTap: () {},
          ),
          _buildTile(
            icon: Icons.task_alt_outlined,
            title: "Tasks & Reports",
            onTap: () {},
          ),

          const SizedBox(height: 24),

          _buildSectionTitle("App & Support"),
          _buildTile(
            icon: Icons.settings_outlined,
            title: "Settings",
            onTap: () {},
          ),
          _buildTile(
            icon: Icons.help_outline,
            title: "Help & Support",
            onTap: () {},
          ),
          _buildTile(
            icon: Icons.phone_outlined,
            title: "Contact Us",
            onTap: () {},
          ),
          _buildTile(
            icon: Icons.info_outline,
            title: "About App",
            onTap: () {},
          ),

          const SizedBox(height: 32),

          _buildLogoutTile(context,auth),
        ],
      ),
    );
  }

  // ---------------- Widgets ----------------

  Widget _buildProfileCard(AuthProvider auth) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 32,
            backgroundColor: Colors.blue,
            child: Icon(Icons.person, size: 36, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  auth.employeeName ?? "User Name",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  auth.userRole ?? "Role",
                  style: TextStyle(color: Colors.grey[700]),
                ),
                const SizedBox(height: 4),
                Text(
                  auth.employeeEmail ?? "",
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _buildLogoutTile(BuildContext context, AuthProvider auth) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: const Icon(Icons.logout, color: Colors.red),
        title: const Text(
          "Logout",
          style: TextStyle(color: Colors.red),
        ),
        onTap: () async {
              await auth.logout();
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
        
      ),
    );
  }
}
