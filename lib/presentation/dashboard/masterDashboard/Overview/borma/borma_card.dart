
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/borma/borma_summary_response.dart';
import 'package:flutter/material.dart';

class BormaRoleCard extends StatelessWidget {
  final BormaSummaryResponse data;
  final IconData icon;
  final bool isTablet;
  final VoidCallback onTap;

  const BormaRoleCard({
    super.key,
    required this.data,
    required this.icon,
    required this.isTablet,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
                      /// Icon (IDENTICAL style to Shelling)
                      Icon(
                        icon,
                        color: Colors.blue,
                        size: isTablet ? 36 : 32,
                      ),

                      const SizedBox(height: 8),

                      /// Title
                      Text(
                        'Borma',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),

                      const SizedBox(height: 6),

                      /// KPI Container (same dimensions & radius)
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
                          data.totalBormaSum.toStringAsFixed(0),
                          style: TextStyle(
                            fontSize: isTablet ? 22 : 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),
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
