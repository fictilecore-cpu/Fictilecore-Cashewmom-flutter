import 'dart:async';
import 'package:cashewmom/presentation/activity/ErrorSupportPage.dart';
import 'package:cashewmom/presentation/dashboard/AllDepartmentAccess.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'state/auth_provider.dart';
import 'presentation/login/login_page.dart';
import 'presentation/home/home_page.dart';

/* Dashboards */
import 'presentation/dashboard/EmployeeDashoard/overviewpage/calibration_dashboard.dart';
import 'presentation/dashboard/EmployeeDashoard/overviewpage/borma_dashboard.dart';
import 'presentation/dashboard/EmployeeDashoard/overviewpage/grading_dashboard.dart';
import 'presentation/dashboard/EmployeeDashoard/overviewpage/peeling_dashboard.dart';
import 'presentation/dashboard/EmployeeDashoard/overviewpage/roasting_dashboard.dart';
import 'presentation/dashboard/EmployeeDashoard/overviewpage/shelling_dashboard.dart';
import 'presentation/dashboard/masterDashboard/master_dashboard.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    final authProvider = AuthProvider();
    final isLoggedIn = await authProvider.tryAutoLogin();

    runApp(
      MyApp(
        authProvider: authProvider,
        isLoggedIn: isLoggedIn,
      ),
    );
  }, (error, stack) {
    // In production: send to Crashlytics, Sentry, or your backend
    debugPrint('🔥 Uncaught async error: $error');
    debugPrintStack(stackTrace: stack);
  });
}

class MyApp extends StatelessWidget {
  final AuthProvider authProvider;
  final bool isLoggedIn;

  const MyApp({
    super.key,
    required this.authProvider,
    required this.isLoggedIn,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,

        // Global Flutter error boundary
        builder: (context, child) {
          ErrorWidget.builder = (FlutterErrorDetails details) {
            // You can log details.exceptionAsString() here too
            return const ErrorSupportPage();
          };
          return child ?? const SizedBox(); // safer than child!
        },

        theme: ThemeData(
          useMaterial3: false,
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: Colors.black,
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.white70,
            elevation: 12,
          ),
          primarySwatch: Colors.blue,
        ),

        home: isLoggedIn
            ? _buildHomeByRole(authProvider)
            : const LoginPage(),
      ),
    );
  }

  Widget _buildHomeByRole(AuthProvider auth) {
    final role = auth.userRole?.toLowerCase() ?? '';
    final tenantName = auth.userData?['tenant_name'] as String? ?? 'Dashboard';
    final tenantId = auth.userData?['tenant_id'] as int?;
    final employeeId = auth.userData?['employee_id'] as int?;

    // Safety check: if critical data missing → error page
    if (tenantId == null || employeeId == null) {
      return const ErrorSupportPage();
    }

    switch (role) {
      case 'calibration':
        return CalibrationDashboardApp(
          tenantName: tenantName,
          tenantId: tenantId,
          employeeId: employeeId,
        );

      case 'borma':
        return BormaDashboardApp(
          tenantName: tenantName,
          tenantId: tenantId,
          employeeId: employeeId,
        );

      case 'grading':
        return GradingDashboardApp(
          tenantName: tenantName,
          tenantId: tenantId,
          employeeId: employeeId,
        );

      case 'peeling':
        return PeelingDashboardApp(
          tenantName: tenantName,
          tenantId: tenantId,
          employeeId: employeeId,
        );

      case 'roasting':
        return RoastingDashboardApp(
          tenantName: tenantName,
          tenantId: tenantId,
          employeeId: employeeId,
        );

      case 'shelling':
        return ShellingDashboardApp(
          tenantName: tenantName,
          tenantId: tenantId,
          employeeId: employeeId,
        );

      case 'master':
        return MasterDashboardApp(
          tenantName: tenantName,
          tenantId: tenantId,
          employeeId: employeeId,
        );
        case 'allaccess':
        return AlldepartmentAccessApp(
             tenantName: tenantName,
          tenantId: tenantId,
          employeeId: employeeId,
        );

      default:
        // Unknown role → fallback
        return const HomePage();
        // or better: return const AccessDeniedPage();
    }
  }
}