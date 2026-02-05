// ---------------------------------------------------------------
// FULL FIXED WORKING CODE (WITH VISIBLE BOTTOM NAV + PDF DOWNLOAD)
// ---------------------------------------------------------------

import 'dart:convert';
import 'package:factory_app/core/services/api_service.dart';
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
        return RoastingDashboardApp(
          tenantName: auth.tenantName ?? "Tenant",
          tenantId: auth.tenantId ?? 1,
          employeeId: auth.employeeId ?? 1,
        );
      },
    );
  }
}

// ---------------- Dashboard App ---------------- //
class RoastingDashboardApp extends StatelessWidget {
  final String tenantName;
  final int tenantId;
  final int employeeId;

  const RoastingDashboardApp({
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
                    title: "Coming Soon ....",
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
  State<TasksPage> createState() => _PendingCalibrationPageState();
}

class _PendingCalibrationPageState extends State<TasksPage> {
  final ApiService apiService = ApiService();
  final ScrollController _horizontalCtrl = ScrollController();

  bool isLoading = true;
  List<dynamic> reports = [];

  final List<String> cuttingLineOptions = [
    "Cutting Line AB",
    "Cutting Line CD",
    "Cutting Line A+",
    "Cutting Line A",
    "Cutting Line B+",
    "Cutting Line B",
    "Cutting Line C+",
    "Cutting Line C",
    "Cutting Line D+",
    "Cutting Line D",
  ];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  @override
  void dispose() {
    _horizontalCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadReports() async {
    final data = await apiService.fetchPendingCalibrationReports(
      tenantId: widget.tenantId,
    );

    if (!mounted) return;

    setState(() {
      reports = data ?? [];
      isLoading = false;
    });
  }

  // ---------------------------------------------------
  // UPDATE DIALOG (FIXED)
  // ---------------------------------------------------
  void _openUpdateDialog(Map<String, dynamic> report) {
    final cookingTimeCtrl = TextEditingController();
    final dryMoistureCtrl = TextEditingController();
    final roasterCtrl = TextEditingController();
    final tempVnCtrl = TextEditingController();
    final roastDurationCtrl = TextEditingController();
    final soakingMoistureCtrl = TextEditingController();
    final moistureAfterCtrl = TextEditingController();
    final totalRoastedCtrl = TextEditingController();

    String selectedCuttingLine = cuttingLineOptions.first;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Roasting – Base Details"),

              // ✅ HEIGHT CONSTRAINT FIX
              content: SizedBox(
                width: double.maxFinite,
                height: MediaQuery.of(context).size.height * 0.75,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _readOnlyRow("Date", report["date"]),
                      _readOnlyRow("Lot Mark", report["lotMark"]),
                      _readOnlyRow("Origin", report["origin"]),
                      _readOnlyRow("Per Bag Weight", report["perBagWeight"]),
                      _readOnlyRow("Size Range", report["sizeRange"]),
                      _readOnlyRow("No Of Bags", report["noOfBags"]),
                      _readOnlyRow("Production Qty", report["productionQty"]),
                      _readOnlyRow("Percentage", report["percentage"]),
                      _readOnlyRow("Count / Kg", report["countPerKg"]),

                      const Divider(height: 24),

                      _input("Cooking Time", cookingTimeCtrl),
                      _numberInput("Dry RCN Moisture", dryMoistureCtrl),
                      _input("Roaster Name", roasterCtrl),
                      _numberInput("Temp for VN Machine", tempVnCtrl),
                      _input("Roasting Duration", roastDurationCtrl),
                      _numberInput("Soaking Moisture", soakingMoistureCtrl),
                      _numberInput("Moisture After Roasting", moistureAfterCtrl),
                      _numberInput("Total Roasted", totalRoastedCtrl),

                      const SizedBox(height: 12),

                      DropdownButtonFormField<String>(
                        value: selectedCuttingLine,
                        decoration: const InputDecoration(
                          labelText: "Cutting Line",
                          border: OutlineInputBorder(),
                        ),
                        items: cuttingLineOptions
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(e),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          setDialogState(() {
                            selectedCuttingLine = v!;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final success =
                        await apiService.submitRoastingReport(
                      tenantId: widget.tenantId,
                      employeeId: widget.employeeId,
                      report: report,
                      cookingTime: cookingTimeCtrl.text,
                      dryMoisture: dryMoistureCtrl.text,
                      roaster: roasterCtrl.text,
                      tempVn: tempVnCtrl.text,
                      roastDuration: roastDurationCtrl.text,
                      soackingMoisture: soakingMoistureCtrl.text,
                      moistureAfterRoast: moistureAfterCtrl.text,
                      totalRoasted: totalRoastedCtrl.text,
                      cuttingLine: selectedCuttingLine,
                    );

                    if (success && mounted) {
                      Navigator.of(dialogContext).pop();
                      _loadReports();
                    }
                  },
                  child: const Text("Submit"),
                ),
              ],
            );
          },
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
      return const Center(child: Text("No pending calibration reports"));
    }

    return Scrollbar(
      controller: _horizontalCtrl,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: _horizontalCtrl,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(16),
        child: DataTable(
          headingRowColor:
              MaterialStateProperty.all(Colors.grey.shade300),
          columns: const [
            DataColumn(label: Text("Date")),
            DataColumn(label: Text("Lot")),
            DataColumn(label: Text("Origin")),
            DataColumn(label: Text("Bag Wt")),
            DataColumn(label: Text("Size")),
            DataColumn(label: Text("Bags")),
            DataColumn(label: Text("Qty")),
            DataColumn(label: Text("%")),
            DataColumn(label: Text("Count/Kg")),
            DataColumn(label: Text("Action")),
          ],
          rows: reports.map((r) {
            return DataRow(
              cells: [
                DataCell(Text(r["date"] ?? "-")),
                DataCell(Text(r["lotMark"] ?? "-")),
                DataCell(Text(r["origin"] ?? "-")),
                DataCell(Text("${r["perBagWeight"] ?? "-"}")),
                DataCell(Text(r["sizeRange"] ?? "-")),
                DataCell(Text("${r["noOfBags"] ?? "-"}")),
                DataCell(Text("${r["productionQty"] ?? "-"}")),
                DataCell(Text("${r["percentage"] ?? "-"}")),
                DataCell(Text("${r["countPerKg"] ?? "-"}")),
                DataCell(
                  ElevatedButton(
                    onPressed: () => _openUpdateDialog(r),
                    child: const Text("Update"),
                  ),
                ),
              ],
            );
          }).toList(),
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

  Widget _input(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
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

// ---------------- View Tasks Page ---------------- //



class ViewTasksPage extends StatefulWidget {
  final int tenantId;
  final int employeeId;

  const ViewTasksPage({
    super.key,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  State<ViewTasksPage> createState() => _ViewTasksPageState();
}

class _ViewTasksPageState extends State<ViewTasksPage> {
  List<Map<String, dynamic>> tasks = [];
  bool isLoading = true;
  List<bool> expanded = [];
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    fetchCookingReports();
  }

  Future<void> fetchCookingReports() async {
    setState(() {
      isLoading = true;
    });

    String url = 'http://192.168.29.215:8080/api/roasting-reports/ViewEmplyeeUpdates'
        '?tenantId=${widget.tenantId}&employeeId=${widget.employeeId}';

    if (selectedDate != null) {
      url += '&date=${DateFormat('yyyy-MM-dd').format(selectedDate!)}';
    }

    try {
      final response = await http.get(Uri.parse(url));
      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        final filteredTasks = data.map<Map<String, dynamic>>((report) {
          String lot = '';
          if (report["lotMark"] != null && report["lotMark"].contains("-")) {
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
            "cookingTime": report["cookingTime"] ?? '',
            "dryRcnMoisture": report["dryRcnMoisture"] ?? '',

            // 🔥 Roasting Fields
            "roasterName": report["roasterName"] ?? '',
            "tempForVnMachine": report["tempForVnMachine"] ?? '',
            "roastingDuration": report["roastingDuration"] ?? '',
            "soackingMoisture": report["soackingMoisture"] ?? '',
            "moistureAfterRoasting": report["moistureAfterRoasting"] ?? '',
            "totalRoasted": report["totalRoasted"] ?? '',
            "cuttingLine": report["cuttingLine"] ?? '',
          };
        }).toList();

        /// sort by latest
        filteredTasks.sort((a, b) {
          final dateA = DateTime.tryParse(a["date"] ?? '') ?? DateTime(1970);
          final dateB = DateTime.tryParse(b["date"] ?? '') ?? DateTime(1970);
          return dateB.compareTo(dateA); // latest first
        });

        setState(() {
          tasks = filteredTasks;
          expanded = List.filled(tasks.length, false);
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Failed: ${response.statusCode}")));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> pickDate() async {
    DateTime now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
      await fetchCookingReports();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Roasting Reports"),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: pickDate,
            tooltip: "Filter by Date",
          ),
        ],
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : tasks.isEmpty
                ? const Center(child: Text("No reports found"))
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width),
                      child: SingleChildScrollView(
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text("ID")),
                            DataColumn(label: Text("Date")),
                            DataColumn(label: Text("Lot")),
                            DataColumn(label: Text("Origin")),
                            DataColumn(label: Text("Size")),
                            DataColumn(label: Text("Bags")),
                            DataColumn(label: Text("Prod Qty")),
                            DataColumn(label: Text("Cooking Time")),
                            DataColumn(label: Text("Roaster")),
                            DataColumn(label: Text("Total Roasted")),
                          ],
                          rows: tasks.map((task) {
                            final formattedDate = task["date"].isNotEmpty
                                ? DateFormat('dd/MM/yyyy').format(DateTime.parse(task["date"]))
                                : 'N/A';

                            return DataRow(
                              cells: [
                                DataCell(Text("${task["id"]}")),
                                DataCell(Text(formattedDate)),
                                DataCell(Text(task["lot"])),
                                DataCell(Text(task["origin"])),
                                DataCell(Text(task["size"])),
                                DataCell(Text("${task["totalBags"]}")),
                                DataCell(Text("${task["productionQty"]}")),
                                DataCell(Text(task["cookingTime"])),
                                DataCell(Text(task["roasterName"])),
                                DataCell(Text(task["totalRoasted"])),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
      ),
      backgroundColor: Colors.grey.shade100,
    );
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
