import 'package:cashewmom/presentation/activity/CheckinPage.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Departments/DepartmentStatusPage.dart';
import 'package:cashewmom/presentation/login/login_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/auth_provider.dart';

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
        return AlldepartmentAccessApp(
          tenantName: auth.tenantName ?? "Tenant",
          tenantId: auth.tenantId ?? 1,
          employeeId: auth.employeeId ?? 1,
        );
      },
    );
  }
}



// ---------------- Dashboard App ---------------- //
class AlldepartmentAccessApp extends StatelessWidget {
  final String tenantName;
  final int tenantId;
  final int employeeId;

  const AlldepartmentAccessApp({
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
        useMaterial3: false,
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

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = <Widget>[
      // 0️⃣ Check-in
      CheckInPage(),

      // 1️⃣ Department Status
      DepartmentStatusPage(
        tenantName: widget.tenantName,
        tenantId: widget.tenantId,
        employeeId: widget.employeeId,
      ),

      // 2️⃣ More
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
            icon: Icon(Icons.view_list),
            label: 'Departments',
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
          _buildTile(icon: Icons.people_alt_outlined, title: "User Management"),
          _buildTile(icon: Icons.badge_outlined, title: "Employee Management"),
          _buildTile(icon: Icons.analytics_outlined, title: "Attendance Reports"),
          _buildTile(icon: Icons.task_alt_outlined, title: "Tasks & Reports"),
          const SizedBox(height: 24),
          _buildSectionTitle("App & Support"),
          _buildTile(icon: Icons.settings_outlined, title: "Settings"),
          _buildTile(icon: Icons.help_outline, title: "Help & Support"),
          _buildTile(icon: Icons.phone_outlined, title: "Contact Us"),
          _buildTile(icon: Icons.info_outline, title: "About App"),
          const SizedBox(height: 32),
          _buildLogoutTile(context, auth),
        ],
      ),
    );
  }

  Widget _buildProfileCard(AuthProvider auth) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Row(
        children: [
          const CircleAvatar(radius: 32, backgroundColor: Colors.blue, child: Icon(Icons.person, size: 36, color: Colors.white)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(auth.employeeName ?? "User Name", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(auth.userRole ?? "Role", style: TextStyle(color: Colors.grey[700])),
                const SizedBox(height: 4),
                Text(auth.employeeEmail ?? "", style: TextStyle(color: Colors.grey[600], fontSize: 13)),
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
      child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey)),
    );
  }

  Widget _buildTile({required IconData icon, required String title, VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: ListTile(leading: Icon(icon, color: Colors.blue), title: Text(title), trailing: const Icon(Icons.chevron_right), onTap: onTap),
    );
  }

  Widget _buildLogoutTile(BuildContext context, AuthProvider auth) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const Icon(Icons.logout, color: Colors.red),
        title: const Text("Logout", style: TextStyle(color: Colors.red)),
        onTap: () async {
          await auth.logout();
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginPage()), (route) => false);
        },
      ),
    );
  }
}
