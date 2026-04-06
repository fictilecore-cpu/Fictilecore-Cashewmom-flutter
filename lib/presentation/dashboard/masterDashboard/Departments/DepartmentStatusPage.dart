import 'package:flutter/material.dart';
import 'package:cashewmom/presentation/dashboard/EmployeeDashoard/overviewpage/borma_dashboard.dart';
import 'package:cashewmom/presentation/dashboard/EmployeeDashoard/overviewpage/calibration_dashboard.dart';
import 'package:cashewmom/presentation/dashboard/EmployeeDashoard/overviewpage/grading_dashboard.dart';
import 'package:cashewmom/presentation/dashboard/EmployeeDashoard/overviewpage/peeling_dashboard.dart';
import 'package:cashewmom/presentation/dashboard/EmployeeDashoard/overviewpage/roasting_dashboard.dart';
import 'package:cashewmom/presentation/dashboard/EmployeeDashoard/overviewpage/shelling_dashboard.dart';

class DepartmentStatusPage extends StatelessWidget {
  final String tenantName;
  final int tenantId;
  final int employeeId;

  const DepartmentStatusPage({
    super.key,
    required this.tenantName,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width >= 720;
    final isDesktop = size.width >= 1024;

    final departments = [
      _DepartmentItem(
        name: 'Calibration',
        icon: Icons.precision_manufacturing_rounded,
        color: Colors.indigo.shade600,
        page: () => CalibrationDashboardApp(
          tenantName: tenantName,
          tenantId: tenantId,
          employeeId: employeeId,
        ),
      ),
      _DepartmentItem(
        name: 'Roasting',
        icon: Icons.local_fire_department_rounded,
        color: Colors.deepOrange.shade600,
        page: () => RoastingDashboardApp(
          tenantName: tenantName,
          tenantId: tenantId,
          employeeId: employeeId,
        ),
      ),
      _DepartmentItem(
        name: 'Shelling',
        icon: Icons.layers_clear_rounded,
        color: Colors.teal.shade600,
        page: () => ShellingDashboardApp(
          tenantName: tenantName,
          tenantId: tenantId,
          employeeId: employeeId,
        ),
      ),
      _DepartmentItem(
        name: 'Borma',
        icon: Icons.heat_pump_rounded,
        color: Colors.amber.shade700,
        page: () => BormaDashboardApp(
          tenantName: tenantName,
          tenantId: tenantId,
          employeeId: employeeId,
        ),
      ),
      _DepartmentItem(
        name: 'Peeling',
        icon: Icons.layers_rounded,
        color: Colors.purple.shade600,
        page: () => PeelingDashboardApp(
          tenantName: tenantName,
          tenantId: tenantId,
          employeeId: employeeId,
        ),
      ),
      _DepartmentItem(
        name: 'Grading',
        icon: Icons.grade_rounded,
        color: Colors.blue.shade600,
        page: () => GradingDashboardApp(
          tenantName: tenantName,
          tenantId: tenantId,
          employeeId: employeeId,
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: Text(
          'ALL Departments',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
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
            ? _buildDesktopGrid(context, departments)
            : isTablet
                ? _buildTabletGrid(context, departments)
                : _buildMobileList(context, departments),
      ),
    );
  }

  Widget _buildDesktopGrid(BuildContext context, List<_DepartmentItem> departments) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 380,
          mainAxisExtent: 180,
          crossAxisSpacing: 24,
          mainAxisSpacing: 24,
        ),
        itemCount: departments.length,
        itemBuilder: (ctx, index) {
          return _buildDepartmentCard(context, departments[index], isLarge: true);
        },
      ),
    );
  }

  Widget _buildTabletGrid(BuildContext context, List<_DepartmentItem> departments) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 340,
          mainAxisExtent: 160,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
        ),
        itemCount: departments.length,
        itemBuilder: (ctx, index) {
          return _buildDepartmentCard(context, departments[index], isLarge: false);
        },
      ),
    );
  }

  Widget _buildMobileList(BuildContext context, List<_DepartmentItem> departments) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: departments.length,
      itemBuilder: (ctx, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildDepartmentCard(context, departments[index], isLarge: false),
        );
      },
    );
  }

  Widget _buildDepartmentCard(BuildContext context, _DepartmentItem dept, {required bool isLarge}) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => dept.page()),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              dept.color.withOpacity(0.15),
              dept.color.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: dept.color.withOpacity(0.3), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: dept.color.withOpacity(0.18),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            splashColor: dept.color.withOpacity(0.3),
            highlightColor: Colors.transparent,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => dept.page()),
              );
            },
            child: Padding(
              padding: EdgeInsets.all(isLarge ? 28 : 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    dept.icon,
                    size: isLarge ? 56 : 44,
                    color: dept.color,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    dept.name,
                    style: TextStyle(
                      fontSize: isLarge ? 20 : 17,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E293B),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "View Status",
                    style: TextStyle(
                      fontSize: isLarge ? 14 : 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Helper class for department items
class _DepartmentItem {
  final String name;
  final IconData icon;
  final Color color;
  final Widget Function() page;

  _DepartmentItem({
    required this.name,
    required this.icon,
    required this.color,
    required this.page,
  });
}