import 'package:cashewmom/presentation/dashboard/masterDashboard/SalesDashboard/CreateOrdeer/AccountManagementPage.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/SalesDashboard/CreateOrdeer/AddLogoPage.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/SalesDashboard/CreateOrdeer/CreateOrder.dart';
import 'package:cashewmom/presentation/dashboard/masterDashboard/SalesDashboard/CreateOrdeer/ViewInvoicesPage.dart';
import 'package:flutter/material.dart';

class SalesDashboard extends StatelessWidget {
  const SalesDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        title: const Text("CashewNets Sales"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: notifications or alerts
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Quick stats header
            _buildHeaderSummary(context),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Quick Actions",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.brown.shade800,
                          ),
                    ),
                    const SizedBox(height: 16),

                    // Main action cards – responsive width
                    LayoutBuilder(
                      builder: (context, constraints) {
                        double width = constraints.maxWidth;

                        int crossAxisCount = 2; // mobile default
                        if (width > 600) crossAxisCount = 3; // tablet
                        if (width > 1000) crossAxisCount = 4; // large screens

                        double cardWidth =
                            (width - ((crossAxisCount - 1) * 16)) / crossAxisCount;

                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            _ActionCard(
                              width: cardWidth,
                              title: "Create Order",
                              subtitle: "New sale / invoice",
                              icon: Icons.add_shopping_cart_rounded,
                              color: Colors.green.shade700,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const CreateOrderPage(),
                                  ),
                                );
                              },
                            ),
                            _ActionCard(
                              width: cardWidth,
                              title: "View Orders",
                              subtitle: "",
                              icon: Icons.list_alt_rounded,
                              color: Colors.blue.shade700,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const ViewInvoicesPage(),
                                  ),
                                );
                              },
                            ),
                            _ActionCard(
                              width: cardWidth,
                              title: "Update Account Info",
                              subtitle: "",
                              icon: Icons.manage_accounts,
                              color: Colors.orange.shade700,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const AccountManagementPage(),
                                  ),
                                );
                              },
                            ),
                            _ActionCard(
                              width: cardWidth,
                              title: "Add Your Logo",
                              subtitle: "",
                              icon: Icons.image,
                              color: Colors.purple.shade700,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AddLogoPage(),
                                  ),
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 32),
                    // Optional secondary actions or recent activity
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSummary(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.brown.shade700, Colors.brown.shade500],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Welcome back",
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white70,
                ),
          ),
          Text(
            "CashewNets Sales",
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [],
          ),
        ],
      ),
    );
  }

  Widget _ActionCard({
    required double width,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    String? badge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    Icon(icon, size: 48, color: color),
                    if (badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 11),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _MiniStatCard({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
              Text(value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18)),
            ],
          ),
        ],
      ),
    );
  }
}