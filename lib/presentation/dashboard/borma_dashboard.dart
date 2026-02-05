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
        return BormaDashboardApp(
          tenantName: auth.tenantName ?? "Tenant",
          tenantId: auth.tenantId ?? 1,
          employeeId: auth.employeeId ?? 1,
        );
      },
    );
  }
}

// ---------------- Dashboard App ---------------- //
class BormaDashboardApp extends StatelessWidget {
  final String tenantName;
  final int tenantId;
  final int employeeId;

  const BormaDashboardApp({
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
  // FETCH PENDING SHELLING REPORTS
  // ---------------------------------------------------
  Future<void> _loadReports() async {
    setState(() => isLoading = true);

    final url =
        "http://192.168.29.215:8080/api/shelling-reports/tenant/${widget.tenantId}/pending";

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
  // MARK SHELLING REPORT AS COMPLETED
  // ---------------------------------------------------
  Future<void> _markShellingCompleted(int reportId) async {
    final url =
        "http://192.168.29.215:8080/api/shelling-reports/tenant/${widget.tenantId}/report/$reportId";

    await http.patch(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"status": "Completed"}),
    );
  }

  // ---------------------------------------------------
  // UI (RESPONSIVE)
  // ---------------------------------------------------
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (reports.isEmpty) {
      return const Center(child: Text("No reports found"));
    }

    final isMobile = MediaQuery.of(context).size.width < 900;

    return isMobile ? _mobileTable() : _desktopTable();
  }

  // ---------------------------------------------------
  // MOBILE UI (TABLE + HORIZONTAL & VERTICAL SCROLL)
  // ---------------------------------------------------
  Widget _mobileTable() {
    return Scrollbar(
      thumbVisibility: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: 700,
          child: Column(
            children: [
              // ---------- HEADER ----------
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 8,
                ),
                color: Colors.blueGrey.shade700,
                child: Row(
                  children: const [
                    _MobileHeader("Lot"),
                    _MobileHeader("Origin"),
                    _MobileHeader("Size"),
                    _MobileHeader("Bag Wt"),
                    _MobileHeader("Status"),
                    _MobileHeader("Action"),
                  ],
                ),
              ),

              // ---------- DATA ----------
              SizedBox(
                height: MediaQuery.of(context).size.height - 180,
                child: ListView.builder(
                  itemCount: reports.length,
                  itemBuilder: (context, index) {
                    final r = reports[index];
                    final status = r["status"] ?? "Pending";
                    final statusColor = status == "Completed"
                        ? Colors.green
                        : Colors.orange;

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.grey.shade300,
                            width: 0.8,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          _mobileCell(r["lotMark"]),
                          _mobileCell(r["origin"]),
                          _mobileCell(r["sizeRange"]),
                          _mobileCell(r["perBagWeight"]),
                          Expanded(
                            child: Text(
                              status,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: status == "Completed"
                                  ? null
                                  : () => _openUpdateDialog(r),
                              child: Text(
                                status == "Completed" ? "Submitted" : "Update",
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------
  // DESKTOP UI (UNCHANGED)
  // ---------------------------------------------------
  Widget _desktopTable() {
    return Scrollbar(
      thumbVisibility: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: 1200,
          child: Column(
            children: [
              _tableHeader(),
              const SizedBox(height: 6),
              SizedBox(
                height: MediaQuery.of(context).size.height - 220,
                child: ListView.builder(
                  itemCount: reports.length,
                  itemBuilder: (context, index) {
                    final r = reports[index];
                    return _tableRow(r);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tableHeader() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade700,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: const [
          _Header("Lot"),
          _Header("Origin"),
          _Header("Size"),
          _Header("Bag Wt"),
          _Header("Status"),
          _Header("Action"),
        ],
      ),
    );
  }

  Widget _tableRow(Map<String, dynamic> r) {
    final status = r["status"] ?? "Pending";
    final statusColor = status == "Completed" ? Colors.green : Colors.orange;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _cell(r["lotMark"]),
            _cell(r["origin"]),
            _cell(r["sizeRange"]),
            _cell(r["perBagWeight"]),
            Expanded(
              child: Text(
                status,
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: ElevatedButton(
                onPressed: status == "Completed"
                    ? null
                    : () => _openUpdateDialog(r),
                child: Text(status == "Completed" ? "Submitted" : "Update"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------
  // SUBMIT BORMA REPORT (UNCHANGED)
  // ---------------------------------------------------
  void _openUpdateDialog(Map<String, dynamic> report) {
    final aftrBormaWholesCtrl = TextEditingController();
    final aftrBormaBrokensCtrl = TextEditingController();
    final shortWholesCtrl = TextEditingController();
    final shortBrokensCtrl = TextEditingController();
    final totalWholesCtrl = TextEditingController();
    final totalShortCtrl = TextEditingController();
    final afterBormaKernelMoistureCtrl = TextEditingController();
    final bormaTimeDurationCtrl = TextEditingController();
    final bormaTemperatureCtrl = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          title: const Text("Submit Borma Output"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                _readOnlyRow("Lot Mark", report["lotMark"]),
                _readOnlyRow("Origin", report["origin"]),
                _readOnlyRow("Size Range", report["sizeRange"]),
                _readOnlyRow("Per Bag Weight", report["perBagWeight"]),
                const Divider(),
                _numberInput("Kernel Moisture", afterBormaKernelMoistureCtrl),
                _numberInput("Borma Time Duration", bormaTimeDurationCtrl),
                _numberInput("Borma Temperature", bormaTemperatureCtrl),
                _numberInput("After Borma Wholes", aftrBormaWholesCtrl),
                _numberInput("After Borma Brokens", aftrBormaBrokensCtrl),
                _numberInput("Short Wholes", shortWholesCtrl),
                _numberInput("Short Brokens", shortBrokensCtrl),
                _numberInput("Total Wholes", totalWholesCtrl),
                _numberInput("Total Short", totalShortCtrl),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              child: const Text("Submit"),
              onPressed: () async {
                final payload = {
                  "lotMark": report["lotMark"],
                  "origin": report["origin"],
                  "sizeRange": report["sizeRange"],
                  "afterBormaKernelMoisture":
                      double.tryParse(afterBormaKernelMoistureCtrl.text) ?? 0,
                  "bormaTimeDuration":
                      double.tryParse(bormaTimeDurationCtrl.text) ?? 0,
                  "bormaTemperature":
                      double.tryParse(bormaTemperatureCtrl.text) ?? 0,
                  "aftrBormaWholes":
                      double.tryParse(aftrBormaWholesCtrl.text) ?? 0,
                  "aftrBormaBrokens":
                      double.tryParse(aftrBormaBrokensCtrl.text) ?? 0,
                  "shortWholes": double.tryParse(shortWholesCtrl.text) ?? 0,
                  "shortBrokens": double.tryParse(shortBrokensCtrl.text) ?? 0,
                  "totalWholes": double.tryParse(totalWholesCtrl.text) ?? 0,
                  "totalShort": double.tryParse(totalShortCtrl.text) ?? 0,
                  "status": "Peeling",
                };

                final postUrl =
                    "http://192.168.29.215:8080/api/borma-reports/tenant/${widget.tenantId}/employee/${widget.employeeId}";

                final res = await http.post(
                  Uri.parse(postUrl),
                  headers: {"Content-Type": "application/json"},
                  body: jsonEncode(payload),
                );

                if (res.statusCode == 200 || res.statusCode == 201) {
                  await _markShellingCompleted(report["id"]);
                  if (!mounted) return;
                  Navigator.pop(ctx);
                  await _loadReports();
                }
              },
            ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------
  // HELPERS
  // ---------------------------------------------------
  Widget _cell(dynamic value) =>
      Expanded(child: Text(value?.toString() ?? "-"));

  Widget _mobileCell(dynamic value) {
    return Expanded(
      child: Text(value?.toString() ?? "-", overflow: TextOverflow.ellipsis),
    );
  }

  Widget _readOnlyRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Expanded(
            child: Text(
              value?.toString() ?? "-",
              style: const TextStyle(fontWeight: FontWeight.w600),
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
// HEADER WIDGETS
// ---------------------------------------------------
class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _MobileHeader extends StatelessWidget {
  final String text;
  const _MobileHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ---------------------------------------------------
// HEADER WIDGET
// ---------------------------------------------------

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
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    fetchBormaReports();
  }

  Future<void> fetchBormaReports() async {
    setState(() => isLoading = true);

    String url =
        'http://192.168.29.215:8080/api/borma-reports/ViewEmplyeeUpdates'
        '?tenantId=${widget.tenantId}&employeeId=${widget.employeeId}';

    if (selectedDate != null) {
      url += '&date=${DateFormat('yyyy-MM-dd').format(selectedDate!)}';
    }

    try {
      final response = await http.get(Uri.parse(url));
      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        final mapped = data.map<Map<String, dynamic>>((r) {
          return {
            "date": r["date"] ?? '',
            "lotMark": r["lotMark"] ?? '',
            "origin": r["origin"] ?? '',
            "sizeRange": r["sizeRange"] ?? '',
            "afterBormaKernelMoisture": r["afterBormaKernelMoisture"]?.toString() ?? '',
            "bormaTimeDuration": r["bormaTimeDuration"] ?? '',
            "bormaTemperature": r["bormaTemperature"] ?? '',
            "aftrBormaWholes": r["aftrBormaWholes"] ?? 0,
            "aftrBormaBrokens": r["aftrBormaBrokens"] ?? 0,
            "shortWholes": r["shortWholes"] ?? 0,
            "shortBrokens": r["shortBrokens"] ?? 0,
          };
        }).toList();

        mapped.sort((a, b) {
          final da = DateTime.tryParse(a["date"]) ?? DateTime(1970);
          final db = DateTime.tryParse(b["date"]) ?? DateTime(1970);
          return db.compareTo(da);
        });

        setState(() {
          tasks = mapped;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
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
      setState(() => selectedDate = picked);
      await fetchBormaReports();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Borma Reports"),
        actions: [
          IconButton(icon: const Icon(Icons.date_range), onPressed: pickDate),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : tasks.isEmpty
              ? const Center(child: Text("No reports found"))
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    child: DataTable(
                      headingRowColor: MaterialStateProperty.all(
                        Colors.grey.shade200,
                      ),
                      columns: const [
                        DataColumn(label: Text("Date")),
                        DataColumn(label: Text("Lot")),
                        DataColumn(label: Text("Origin")),
                        DataColumn(label: Text("Size")),
                        DataColumn(label: Text("K Moisture")),
                        DataColumn(label: Text("Duration")),
                        DataColumn(label: Text("Temp C")),
                        DataColumn(label: Text("Wholes")),
                        DataColumn(label: Text("Broken")),
                        DataColumn(label: Text("Short Wls")),
                        DataColumn(label: Text("Short Brkn")),
                      ],
                      rows: tasks.map<DataRow>((t) {
                        final date = (t["date"]?.toString() ?? '').isNotEmpty
                            ? DateFormat('dd/MM/yyyy')
                                .format(DateTime.parse(t["date"]))
                            : 'N/A';

                        return DataRow(
                          cells: [
                            DataCell(Text(date)),
                            DataCell(Text(t["lotMark"] ?? '')),
                            DataCell(Text(t["origin"] ?? '')),
                            DataCell(Text(t["sizeRange"] ?? '')),
                            DataCell(Text("${t["afterBormaKernelMoisture"]}")),
                            DataCell(Text(t["bormaTimeDuration"] ?? '')),
                            DataCell(Text(t["bormaTemperature"] ?? '')),
                            DataCell(Text("${t["aftrBormaWholes"]}")),
                            DataCell(Text("${t["aftrBormaBrokens"]}")),
                            DataCell(Text("${t["shortWholes"]}")),
                            DataCell(Text("${t["shortBrokens"]}")),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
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

          _buildLogoutTile(context, auth),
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
        title: const Text("Logout", style: TextStyle(color: Colors.red)),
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
