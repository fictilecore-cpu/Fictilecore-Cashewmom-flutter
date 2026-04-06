import 'package:flutter/material.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Employee/AddEmployee/AddEmployeeDialog.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Employee/AssignRole/AssignRole.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Employee/deleteEmployee/deleteEmployee.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Employee/employeeList/ViewAllEmployees.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/Employee/ViewAttendance/AttendanceSummaryPage.dart';

class EmployeeManagementPage extends StatelessWidget {
  final int tenantId;
  final dynamic tenantName;

  const EmployeeManagementPage({
    super.key,
    required this.tenantId,
    required this.tenantName,
  });

  static final List<_ActionItem> actions = [
 
    _ActionItem(
      title: 'Assign Role',
      icon: Icons.assignment_ind_rounded,
      color: Colors.blue.shade600,
      action: (ctx, tenantId, tenantName) => Navigator.push(
        ctx,
        MaterialPageRoute(
          builder: (_) => AssignRolePage(tenantId: tenantId, tenantName: tenantName),
        ),
      ),
    ),
    _ActionItem(
      title: 'View Attendance',
      icon: Icons.calendar_today_rounded,
      color: Colors.teal.shade600,
      action: (ctx, tenantId, tenantName) => Navigator.push(
        ctx,
        MaterialPageRoute(
          builder: (_) => AttendanceSummaryPage(tenantId: tenantId),
        ),
      ),
    ),
    _ActionItem(
      title: 'View All Employees',
      icon: Icons.people_rounded,
      color: Colors.indigo.shade600,
      action: (ctx, tenantId, tenantName) => Navigator.push(
        ctx,
        MaterialPageRoute(
          builder: (_) => EmployeeListPage(),
        ),
      ),
    ),
    _ActionItem(
      title: 'Deactivate Employee',
      icon: Icons.person_off_rounded,
      color: Colors.red.shade600,
      action: (ctx, tenantId, tenantName) => Navigator.push(
        ctx,
        MaterialPageRoute(
          builder: (_) => EmployeeRelevePage(tenantId: tenantId, tenantName: tenantName),
        ),
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width >= 720;
    final isDesktop = size.width >= 1024;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: Text(
          'Employee Management',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEmployeeDialog(context, tenantId),
        backgroundColor: Colors.green.shade600,
        icon: const Icon(Icons.person_add),
        label: const Text("Add Employee"),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF9FAFB), Color(0xFFF0F4FF)],
          ),
        ),
        child: isDesktop
            ? _buildDesktopGrid(context, isDesktop)
            : isTablet
                ? _buildTabletGrid(context)
                : _buildMobileList(context),
      ),
    );
  }

  // Desktop: 3-column grid
  Widget _buildDesktopGrid(BuildContext context, bool isDesktop) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 380,
          mainAxisExtent: 160,
          crossAxisSpacing: 24,
          mainAxisSpacing: 24,
        ),
        itemCount: actions.length,
        itemBuilder: (ctx, index) {
          return _buildActionCard(context, actions[index], isLarge: true);
        },
      ),
    );
  }

  // Tablet: 2-column grid
  Widget _buildTabletGrid(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 340,
          mainAxisExtent: 140,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
        ),
        itemCount: actions.length,
        itemBuilder: (ctx, index) {
          return _buildActionCard(context, actions[index], isLarge: false);
        },
      ),
    );
  }

  // Mobile: vertical list
  Widget _buildMobileList(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: actions.length,
      itemBuilder: (ctx, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildActionCard(context, actions[index], isLarge: false),
        );
      },
    );
  }

  Widget _buildActionCard(BuildContext context, _ActionItem action, {required bool isLarge}) {
    return GestureDetector(
      onTap: () => action.action(context, tenantId, tenantName),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              action.color.withOpacity(0.15),
              action.color.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: action.color.withOpacity(0.3), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: action.color.withOpacity(0.18),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            splashColor: action.color.withOpacity(0.3),
            highlightColor: Colors.transparent,
            onTap: () => action.action(context, tenantId, tenantName),
            child: Padding(
              padding: EdgeInsets.all(isLarge ? 28 : 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: action.color.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      action.icon,
                      size: isLarge ? 40 : 32,
                      color: action.color,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Text(
                      action.title,
                      style: TextStyle(
                        fontSize: isLarge ? 20 : 17,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: action.color,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void _showAddEmployeeDialog(BuildContext context, int tenantId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddEmployeeDialog(tenantId: tenantId),
    );
  }
}

// Helper class for actions
class _ActionItem {
  final String title;
  final IconData icon;
  final Color color;
  final void Function(BuildContext context, int tenantId, dynamic tenantName) action;

  _ActionItem({
    required this.title,
    required this.icon,
    required this.color,
    required this.action,
  });
}