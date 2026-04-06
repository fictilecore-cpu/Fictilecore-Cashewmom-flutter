
import 'package:cashewmom/presentation/dashboard/masterDashboard/Overview/roasting/RoastingSummaryResponse.dart';
import 'package:flutter/material.dart';

class RoastingRoleCard extends StatelessWidget {
  final RoastingSummaryResponse data;
  final IconData icon;
  final bool isTablet;
  final VoidCallback onTap;

  const RoastingRoleCard({
    super.key,
    required this.data,
    required this.icon,
    required this.isTablet,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final entries = data.cuttingLineWiseTotalRoasted.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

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
                      Icon(
                        icon,
                        color: Colors.blue,
                        size: isTablet ? 36 : 32,
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Roasting',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 6),

                      /// Total roasted quantity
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
                          data.totalRoastedSum.toStringAsFixed(0),
                          style: TextStyle(
                            fontSize: isTablet ? 22 : 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade800,
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      /// Cutting line chips (limited + compact)
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: entries.take(3).map((e) {
                          final lineCode = e.key
                              .replaceAll('Cutting Line', '')
                              .trim();

                          return Chip(
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            label: Text(
                              'Line $lineCode ${e.value.toStringAsFixed(0)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 10),
                            ),
                            backgroundColor: Colors.green.shade50,
                          );
                        }).toList(),
                      ),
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
