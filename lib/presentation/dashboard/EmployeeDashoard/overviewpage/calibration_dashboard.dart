import 'package:cashewmom/presentation/activity/CheckinPage.dart';
import 'package:cashewmom/presentation/dashboard/EmployeeDashoard/Calibration/CalibrationTaskPage.dart';
import 'package:cashewmom/presentation/dashboard/EmployeeDashoard/Calibration/CalibrationUpdateTaskPage.dart';
import 'package:cashewmom/presentation/dashboard/EmployeeDashoard/Calibration/CalibrationViewTaskPage.dart';
import 'package:cashewmom/presentation/dashboard/EmployeeDashoard/Calibration/CalibrationMorePage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../state/auth_provider.dart';

// ---------------- Main ---------------- /
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: const CalibrationDashboardRoot(),
    ),
  );
}

class CalibrationDashboardRoot extends StatelessWidget {
  const CalibrationDashboardRoot({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    // ❗ If employee not logged in, send to login page
    if (auth.employeeId == null || auth.tenantId == null) {
      return MaterialApp(home: Center(child: Text("Login required")));
    }

    // ✅ Now pass dynamic values
    return CalibrationDashboardApp(
      tenantName: auth.tenantName ?? "Tenant",
      tenantId: auth.tenantId!,
      employeeId: auth.employeeId!,
    );
  }
}

// ---------------- Dashboard App ---------------- //
class CalibrationDashboardApp extends StatelessWidget {
  final String tenantName;
  final int tenantId;
  final int employeeId;

  const CalibrationDashboardApp({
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
      // 0️⃣ Check-in
      CheckInPage(),

      // 1️⃣ Update
      UpdateTasksPage(
        tasksList: tasksList,
        onTasksUpdated: (newTasks) =>
            setState(() => tasksList = newTasks),
      ),

      // 2️⃣ View
      ViewTasksPage(
        tasks: tasksList,
        tenantId: widget.tenantId,
        employeeId: widget.employeeId,
        onTasksUpdated: (updated) =>
            setState(() => tasksList = updated),
      ),

      // 3️⃣ Status
      CalibrationTasksPage(tenantId: widget.tenantId, employeeId: widget.employeeId,),

      // 4️⃣ More
      MorePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.tenantName} Dashboard'),
        centerTitle: true,
      ),

      body: _pages[_selectedIndex],

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        elevation: 12,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.black54,
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.login),
            label: 'Check-in',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.update),
            label: 'Update',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.view_list),
            label: 'View',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task_alt),
            label: 'Status',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.more_horiz),
            label: 'More',
          ),
        ],
      ),
    );
  }
}

// ---------------- CheckIn Page ---------------- //







