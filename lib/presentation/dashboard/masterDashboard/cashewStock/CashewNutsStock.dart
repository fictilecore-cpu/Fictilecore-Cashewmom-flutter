import 'dart:convert';
import 'package:cashewmom/state/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class Stock {
  final String id;
  final String grade;
  final double availableQuantity;
  final double reservedQuantity;

  Stock({
    required this.id,
    required this.grade,
    required this.availableQuantity,
    required this.reservedQuantity,
  });

  factory Stock.fromJson(Map<String, dynamic> json) {
    return Stock(
      id: json['id'].toString(),
      grade: json['grade']?.toString() ?? 'Unknown',
      availableQuantity: (json['availableQuantity'] as num?)?.toDouble() ?? 0.0,
      reservedQuantity: (json['reservedQuantity'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class StockReportPage extends StatefulWidget {
  const StockReportPage({super.key});

  @override
  State<StockReportPage> createState() => _StockReportPageState();
}

class _StockReportPageState extends State<StockReportPage> {
  late Future<List<Stock>> _stockFuture;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _refreshStock();
  }

  void _refreshStock() {
    final tenantId = Provider.of<AuthProvider>(context, listen: false).tenantId;
    if (tenantId != null) {
      setState(() {
        _stockFuture = _fetchStock(tenantId);
      });
    } else {
      setState(() {
        _stockFuture = Future.error("Tenant ID not found");
      });
    }
  }

  Future<List<Stock>> _fetchStock(int tenantId) async {
    final url =
        'https://fictilecore.com/api/finished-stock/all?tenantId=$tenantId';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Stock.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load stock • ${response.statusCode}');
    }
  }

  Future<void> _updateStock({
    required String grade,
    required double quantity,
    required bool isAdd,
  }) async {
    final tenantId = Provider.of<AuthProvider>(context, listen: false).tenantId;
    if (tenantId == null) return;

    setState(() => _isUpdating = true);

    try {
      final endpoint = isAdd ? "add" : "sell";

      final url = Uri.parse("https://fictilecore.com/api/finished-stock/$endpoint"
          "?tenantId=$tenantId"
          "&grade=$grade"
          "&quantity=$quantity");

      final response = await http.post(url);

      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response.body)),
          );
          _refreshStock();
        }
      } else {
        throw Exception("Request failed • ${response.statusCode}");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  double _getTotalQuantity(List<Stock> stocks) {
    return stocks.fold(0.0, (sum, s) => sum + s.availableQuantity);
  }

  void _showAddStockDialog() {
  final gradeController = TextEditingController();
  final qtyController = TextEditingController();

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Add New Stock"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: gradeController,
              decoration: const InputDecoration(
                labelText: "Grade",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: qtyController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Quantity",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () async {
              final grade = gradeController.text.trim();
              final qty = double.tryParse(qtyController.text) ?? 0;

              if (grade.isEmpty || qty <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Enter valid grade and quantity")),
                );
                return;
              }

              Navigator.pop(context);

              await _updateStock(
                grade: grade,
                quantity: qty,
                isAdd: true,
              );
            },
            child: const Text("Add Stock"),
          )
        ],
      );
    },
  );
}

  void _showUpdateDialog(List<Stock> stocks) {
    String? selectedStockId;
    final qtyController = TextEditingController();
    final noteController = TextEditingController();
    bool isAdd = true; // default add mode

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Update Stock'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedStockId,
                      hint: const Text('Select Grade / Stock'),
                      isExpanded: true,
                      items: stocks.map((s) {
                        return DropdownMenuItem(
                          value: s.id,
                          child: Text(
                              '${s.grade} (${s.availableQuantity.toStringAsFixed(1)})'),
                        );
                      }).toList(),
                      onChanged: (val) =>
                          setDialogState(() => selectedStockId = val),
                      validator: (v) => v == null ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: true, label: Text('Add')),
                        ButtonSegment(value: false, label: Text('Reduce')),
                      ],
                      selected: {isAdd},
                      onSelectionChanged: (newSelection) {
                        setDialogState(() => isAdd = newSelection.first);
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: qtyController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Quantity',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(isAdd ? Icons.add : Icons.remove),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: noteController,
                      decoration: const InputDecoration(
                        labelText: 'Reason / Note (optional)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (selectedStockId == null || qtyController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Please fill required fields')),
                      );
                      return;
                    }

                    final qty = double.tryParse(qtyController.text) ?? 0.0;
                    if (qty <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Quantity must be positive')),
                      );
                      return;
                    }

                    final selectedStock =
                        stocks.firstWhere((s) => s.id == selectedStockId);

                    Navigator.pop(context);

                    await _updateStock(
                      grade: selectedStock.grade,
                      quantity: qty,
                      isAdd: isAdd,
                    );
                  },
                  child: const Text('Update Stock'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Warehouse Stock'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
        elevation: 0,
        scrolledUnderElevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: _refreshStock,
          ),
        ],
      ),
    floatingActionButton: Column(
  mainAxisAlignment: MainAxisAlignment.end,
  children: [
    FloatingActionButton.extended(
      heroTag: "add",
      onPressed: _showAddStockDialog,
      icon: const Icon(Icons.add),
      label: const Text("Add New Stock"),
    ),
    const SizedBox(height: 12),
    FloatingActionButton.extended(
      heroTag: "update",
      onPressed: () async {
        final stocks = await _stockFuture;
        if (stocks.isNotEmpty && mounted) {
          _showUpdateDialog(stocks);
        }
      },
      icon: const Icon(Icons.edit),
      label: const Text("Update Stock"),
    ),
  ],
),
      body: RefreshIndicator(
        onRefresh: () async => _refreshStock(),
        child: FutureBuilder<List<Stock>>(
          future: _stockFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline_rounded,
                          size: 64, color: Colors.red[300]),
                      const SizedBox(height: 16),
                      Text('Error loading stock',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text('${snapshot.error}', textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                        onPressed: _refreshStock,
                      ),
                    ],
                  ),
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inventory_2_outlined,
                        size: 80, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text('No stock items found',
                        style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
              );
            }

            final stocks = snapshot.data!;
            final total = _getTotalQuantity(stocks);

            return LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth > 720;

                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Card(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                Text(
                                  'Total Available Stock',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onPrimaryContainer,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  NumberFormat('#,##0.##').format(total),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onPrimaryContainer,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      sliver: wide
                          ? _buildGridView(stocks)
                          : _buildListView(stocks),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

Widget _buildListView(List<Stock> stocks) {
  return SliverPadding(
    padding: const EdgeInsets.only(bottom: 140), // space for floating buttons
    sliver: SliverList.separated(
      itemCount: stocks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final s = stocks[i];
        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: CircleAvatar(
              backgroundColor:
                  Theme.of(context).colorScheme.primary.withOpacity(0.15),
              foregroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                s.grade.substring(0, s.grade.isNotEmpty ? 1 : 0).toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(
              s.grade,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
      
            trailing: Text(
              NumberFormat('#,##0.##').format(s.availableQuantity),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: s.availableQuantity > 0
                        ? Colors.green[700]
                        : Colors.red[700],
                  ),
            ),
          ),
        );
      },
    ),
  );
}
  Widget _buildGridView(List<Stock> stocks) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 2.4,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, i) {
          final s = stocks[i];
          return Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.grade,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Available: ${NumberFormat('#,##0.##').format(s.availableQuantity)}',
                    style: TextStyle(
                        color: Colors.green[700],
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
              
                ],
              ),
            ),
          );
        },
        childCount: stocks.length,
      ),
    );
  }
}
