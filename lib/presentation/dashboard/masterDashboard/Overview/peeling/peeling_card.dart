
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/peeling/peeling_summary_response.dart';
import 'package:flutter/material.dart';

class PeelingRoleCard extends StatelessWidget {
  final PeelingSummaryResponse data;
  final IconData icon;
  final bool isTablet;
  final VoidCallback onTap;

  const PeelingRoleCard({
    super.key,
    required this.data,
    required this.icon,
    required this.isTablet,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Sort by value DESC and remove zero values

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 20 : 14,
                    vertical: isTablet ? 16 : 12,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 🔹 Icon
                      Icon(
                        icon,
                        color: Colors.blue,
                        size: isTablet ? 36 : 32,
                      ),

                      const SizedBox(height: 8),

                      // 🔹 Title
                      const Text(
                        'Peeling',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 6),

                      // 🔹 TOTAL PEELING SUM
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          data.totalPeelingSum.toStringAsFixed(0),
                          style: TextStyle(
                            fontSize: isTablet ? 22 : 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade800,
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // 🔹 Lot-wise chips (Top 3)
                     
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
