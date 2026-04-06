import 'package:cashewmom/presentation/activity/EmployeeAttendancePage.dart';
import 'package:cashewmom/presentation/dashboard/EmployeeDashoard/Calibration/CalibrationMorePage.dart';
import 'package:cashewmom/presentation/dashboard/EmployeeDashoard/grading/gradingTaskPage.dart';
import 'package:cashewmom/presentation/dashboard/GradingDepartment/DailyReportBydate.dart';
import 'package:cashewmom/presentation/dashboard/GradingDepartment/employee_assigned_work_page.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Employee/ViewAttendance/EmployeeAttendanceCalendarPage.dart';

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../../../../state/auth_provider.dart';
import '../../../activity/checkinScreenPage.dart';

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
        return GradingDashboardApp(
          tenantName: auth.tenantName ?? "Tenant",
          tenantId: auth.tenantId ?? 1,
          employeeId: auth.employeeId ?? 1,
        );
      },
    );
  }
}

// ---------------- Dashboard App ---------------- //
class GradingDashboardApp extends StatelessWidget {
  final String tenantName;
  final int tenantId;
  final int employeeId;

  const GradingDashboardApp({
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
      GradingTasksPage(
          tenantId: widget.tenantId, employeeId: widget.employeeId),
      EmployeeAssignedWorkPage(
        tenantId: widget.tenantId,
        employeeId: widget.employeeId,
      ),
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

    final List<Map<String, dynamic>> cards = [
      {
        "title": "Check In",
        "icon": Icons.login,
        "color": Colors.green,
        "onTap": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CheckInScreenPage()),
          );
        }
      },
      {
        "title": "Attendance",
        "icon": Icons.event_available,
        "color": Colors.blue,
        "onTap": () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EmployeeAttendanceCalendarPage(
                employeeId: auth.employeeId ?? 0,
                employeeName: auth.employeeName ?? "Employee",
              ),
            ),
          );
        }
      },
      {
        "title": "Staff Attendance",
        "icon": Icons.dashboard,
        "color": Colors.orange,
        "onTap": () {
          Navigator.of(context).push(
            MaterialPageRoute(
                builder: (_) => const ManagerEmployeeAttendancePage()),
          );
        }
      },
      {
        "title": "Daily Report",
        "icon": Icons.dashboard,
        "color": Colors.purple,
        "onTap": () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const DailyReportTable()),
          );
        }
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xfff2f3f7),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- PROFILE CARD ----------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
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
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    role,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.blueGrey,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.email, size: 16, color: Colors.grey),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          email,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.phone, size: 16, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(phone, style: const TextStyle(fontSize: 13)),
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
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),

            const SizedBox(height: 10),

            // ---------- GRID DASHBOARD ----------
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    int crossAxisCount = 2; // 2 cards per row
                    double cardAspectRatio = 1.1;

                    return GridView.builder(
                      itemCount: cards.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: cardAspectRatio,
                      ),
                      itemBuilder: (context, index) {
                        final card = cards[index];
                        return _dashboardCard(
                          title: card["title"],
                          icon: card["icon"],
                          color: card["color"],
                          onTap: card["onTap"],
                        );
                      },
                    );
                  },
                ),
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
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withOpacity(0.15),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
