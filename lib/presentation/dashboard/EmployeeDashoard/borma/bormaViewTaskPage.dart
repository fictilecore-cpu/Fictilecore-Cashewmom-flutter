import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class ViewTasksPage extends StatefulWidget {
  final int tenantId;
  final int employeeId;

  const ViewTasksPage({
    super.key,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  State<ViewTasksPage> createState() => _ViewTasksPageState();
}

class _ViewTasksPageState extends State<ViewTasksPage> {
  List<Map<String, dynamic>> tasks = [];
  bool isLoading = true;
  String? errorMessage;
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    fetchBormaReports();
  }

  Future<void> fetchBormaReports() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final uri = Uri.parse(
      'https://fictilecore.com/api/borma-reports/ViewEmplyeeUpdates',
    ).replace(queryParameters: {
      'tenantId': widget.tenantId.toString(),
      'employeeId': widget.employeeId.toString(),
      if (selectedDate != null)
        'date': DateFormat('yyyy-MM-dd').format(selectedDate!),
    });

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        final mapped = data.map<Map<String, dynamic>>((r) {
          return {
            'date': r['date']?.toString(),
            'lotMark': r['lotMark']?.toString(),
            'origin': r['origin']?.toString(),
            'sizeRange': r['sizeRange']?.toString(),
            'employeeName': r['employeeName']?.toString(),
            'afterBormaKernelMoisture': r['afterBormaKernelMoisture']?.toString(),
            'bormaTimeDuration': r['bormaTimeDuration']?.toString(),
            'bormaTemperature': r['bormaTemperature']?.toString(),
            'afterBormaWholes': r['afterBormaWholes'],
            'afterBormaBrokens': r['afterBormaBrokens'],
            'shortWholes': r['shortWholes'],
            'shortBrokens': r['shortBrokens'],
            'wholesTotalPercent': _safeDouble(r['wholesTotalPercent']),
            'wholeShortPercent': _safeDouble(r['wholeShortPercent']),
            'brokenTotalPercent': _safeDouble(r['brokenTotalPercent']),
            'brokenShortPercent': _safeDouble(r['brokenShortPercent']),
            'note': r['note']?.toString(),
          };
        }).toList();

        // Sort newest first
        mapped.sort((a, b) {
          final da = DateTime.tryParse(a['date'] ?? '1970-01-01') ?? DateTime(1970);
          final db = DateTime.tryParse(b['date'] ?? '1970-01-01') ?? DateTime(1970);
          return db.compareTo(da);
        });

        if (mounted) {
          setState(() {
            tasks = mapped;
            isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            isLoading = false;
            errorMessage = 'Server error: ${response.statusCode}';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
          errorMessage = 'Failed to load data\n$e';
        });
      }
    }
  }

  double? _safeDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted && picked != selectedDate) {
      setState(() => selectedDate = picked);
      await fetchBormaReports();
    }
  }

  void _clearFilter() {
    if (mounted) {
      setState(() => selectedDate = null);
      fetchBormaReports();
    }
  }

  Color _getPercentColor(double? value) {
    if (value == null) return Colors.grey.shade700;
    if (value >= 85) return Colors.teal.shade700;
    if (value >= 75) return Colors.green.shade700;
    if (value >= 60) return Colors.orange.shade800;
    return Colors.red.shade700;
  }

  Widget _buildPercentBadge(double? value) {
    final color = _getPercentColor(value);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        value == null ? '–' : '${value.toStringAsFixed(1)}%',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final showTable = screenWidth >= 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Borma Reports'),
        elevation: 0,
        scrolledUnderElevation: 2,
        actions: [
          if (selectedDate != null)
            IconButton(
              icon: const Icon(Icons.filter_alt_off_rounded),
              tooltip: 'Clear date filter',
              onPressed: _clearFilter,
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: FilledButton.icon(
              icon: const Icon(Icons.calendar_today_rounded, size: 18),
              label: Text(
                selectedDate == null
                    ? 'Filter Date'
                    : DateFormat('dd MMM yyyy').format(selectedDate!),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                visualDensity: VisualDensity.compact,
              ),
              onPressed: _pickDate,
            ),
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: fetchBormaReports,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.error_outline_rounded,
                              size: 64, color: Colors.red.shade400),
                          const SizedBox(height: 16),
                          Text('Error', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 8),
                          Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 24),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                            onPressed: fetchBormaReports,
                          ),
                        ],
                      ),
                    ),
                  )
                : tasks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.playlist_remove_rounded,
                                size: 80, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text(
                              'No reports found',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.grey.shade700,
                              ),
                            ),
                            if (selectedDate != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                'for selected date',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      )
                    : showTable
                        ? SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: _buildDataTable(theme),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: tasks.length,
                            itemBuilder: (context, index) {
                              return _buildReportCard(tasks[index], theme);
                            },
                          ),
      ),
    );
  }

  Widget _buildDataTable(ThemeData theme) {
    return DataTable(
      headingRowColor: MaterialStateProperty.all(theme.colorScheme.surfaceVariant),
      dataRowColor: MaterialStateProperty.resolveWith((states) {
        return states.contains(MaterialState.selected)
            ? theme.colorScheme.primary.withOpacity(0.08)
            : null;
      }),
      columnSpacing: 16,
      horizontalMargin: 16,
      columns: const [
        DataColumn(label: Text('Date')),
        DataColumn(label: Text('Lot')),
        DataColumn(label: Text('Origin')),
        DataColumn(label: Text('Size')),
        DataColumn(label: Text('Moisture')),
        DataColumn(label: Text('Duration')),
        DataColumn(label: Text('Temp')),
        DataColumn(label: Text('Wholes')),
        DataColumn(label: Text('Whole %')),
        DataColumn(label: Text('Brokens')),
        DataColumn(label: Text('Broken %')),
        DataColumn(label: Text('Short W')),
        DataColumn(label: Text('W Short %')),
        DataColumn(label: Text('Short B')),
        DataColumn(label: Text('B Short %')),
        DataColumn(label: Text('Employee')),
      ],
      rows: tasks.map((t) {
        final dateStr = t['date'] != null && t['date'].isNotEmpty
            ? DateFormat('dd/MM/yyyy').format(DateTime.parse(t['date']))
            : '—';

        return DataRow(cells: [
          DataCell(Text(dateStr)),
          DataCell(Text(t['lotMark'] ?? '—')),
          DataCell(Text(t['origin'] ?? '—')),
          DataCell(Text(t['sizeRange'] ?? '—')),
          DataCell(Text(t['afterBormaKernelMoisture'] ?? '—')),
          DataCell(Text(t['bormaTimeDuration'] ?? '—')),
          DataCell(Text(t['bormaTemperature'] ?? '—')),
          DataCell(Text(t['afterBormaWholes']?.toString() ?? '—')),
          DataCell(_buildPercentBadge(t['wholesTotalPercent'])),
          DataCell(Text(t['afterBormaBrokens']?.toString() ?? '—')),
          DataCell(_buildPercentBadge(t['brokenTotalPercent'])),
          DataCell(Text(t['shortWholes']?.toString() ?? '—')),
          DataCell(_buildPercentBadge(t['wholeShortPercent'])),
          DataCell(Text(t['shortBrokens']?.toString() ?? '—')),
          DataCell(_buildPercentBadge(t['brokenShortPercent'])),
          DataCell(Text(t['employeeName'] ?? '—')),
        ]);
      }).toList(),
    );
  }

  Widget _buildReportCard(Map<String, dynamic> t, ThemeData theme) {
    final dateStr = t['date'] != null && t['date'].isNotEmpty
        ? DateFormat('dd MMM yyyy').format(DateTime.parse(t['date']))
        : '—';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateStr,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      t['lotMark'] ?? '—',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (t['employeeName'] != null)
                  Text(
                    t['employeeName'],
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade700,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 24,
              runSpacing: 12,
              children: [
                _InfoItem('Origin', t['origin']),
                _InfoItem('Size', t['sizeRange']),
                _InfoItem('Moisture', t['afterBormaKernelMoisture']),
                _InfoItem('Duration', t['bormaTimeDuration']),
                _InfoItem('Temp', t['bormaTemperature']),
              ],
            ),
            const Divider(height: 24),
            Wrap(
              spacing: 24,
              runSpacing: 16,
              children: [
                _PercentItem('Wholes', t['afterBormaWholes'], t['wholesTotalPercent']),
                _PercentItem('Brokens', t['afterBormaBrokens'], t['brokenTotalPercent']),
                _PercentItem('Short W', t['shortWholes'], t['wholeShortPercent']),
                _PercentItem('Short B', t['shortBrokens'], t['brokenShortPercent']),
              ],
            ),
            if (t['note']?.isNotEmpty == true) ...[
              const Divider(height: 24),
              Text(
                'Note: ${t['note']}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _InfoItem(String label, dynamic value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 4),
        Text(
          value?.toString() ?? '—',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _PercentItem(String label, dynamic amount, double? percent) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              amount?.toString() ?? '—',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(width: 8),
            _buildPercentBadge(percent),
          ],
        ),
      ],
    );
  }
}