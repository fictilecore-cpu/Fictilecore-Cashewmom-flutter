import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:cashewmom/state/auth_provider.dart';

// Stock model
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
      id: json['id']?.toString() ?? '',
      grade: json['grade']?.toString() ?? 'Unknown',
      availableQuantity: (json['availableQuantity'] as num?)?.toDouble() ?? 0.0,
      reservedQuantity: (json['reservedQuantity'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class OrderItem {
  final Stock stock;
  double quantity;
  double unitPrice;
  String hsnCode;

  OrderItem({
    required this.stock,
    this.quantity = 1.0,
    this.unitPrice = 0.0,
    this.hsnCode = '',
  });

  double get lineTotal => quantity * unitPrice;
}

class CreateOrderPage extends StatefulWidget {
  const CreateOrderPage({super.key});

  @override
  State<CreateOrderPage> createState() => _CreateOrderPageState();
}

class _CreateOrderPageState extends State<CreateOrderPage> {
  final _formKey = GlobalKey<FormState>();

  final _customerName = TextEditingController();
  final _customerPhone = TextEditingController();
  final _customerEmail = TextEditingController();
  final _customerAddress = TextEditingController();
  final _gstin = TextEditingController();
  final _invoiceNo = TextEditingController();
  final _discountCtrl = TextEditingController(text: '0');

  bool _addShipping = false;

  final _shippingTransporter = TextEditingController();
  final _shippingFrom = TextEditingController();
  final _shippingTo = TextEditingController();
  final _vehicleNumber = TextEditingController();
  final _vehicleType = TextEditingController();

  final _distanceKm = TextEditingController();
  final _contact = TextEditingController();
  final _ewayBill = TextEditingController();

  List<Stock> _stockItems = [];
  List<OrderItem> _cart = [];

  bool _isRetailer = true;
  double _gstRate = 5.0;
  String? _placeOfSupply = 'Karnataka';

  bool _loadingStock = true;
  bool _saving = false;

  final List<Map<String, String>> _hsnOptions = [
    {'code': '0801', 'desc': '0801 - Cashew nuts (fresh/dried)'},
    {'code': '080132', 'desc': '080132 - Cashew kernels'},
    {'code': '2008', 'desc': '2008 - Cashew nuts prepared/preserved'},
    {'code': '0811', 'desc': '0811 - Cashew nuts frozen'},
    {'code': '1905', 'desc': '1905 - Cashew-based snacks'},
  ];

  @override
  void initState() {
    super.initState();
    _invoiceNo.text = 'INV-${DateTime.now().millisecondsSinceEpoch ~/ 1000}';
    _loadStock();
  }

  @override
  void dispose() {
    _customerName.dispose();
    _customerPhone.dispose();
    _customerEmail.dispose();
    _customerAddress.dispose();
    _gstin.dispose();
    _invoiceNo.dispose();
    _discountCtrl.dispose();

    _shippingTransporter.dispose();
    _vehicleNumber.dispose();
    _vehicleType.dispose();
    _shippingFrom.dispose();
    _shippingTo.dispose();
    _distanceKm.dispose();
    _contact.dispose();
    _ewayBill.dispose();
    super.dispose();
  }

  Future<void> _loadStock() async {
    setState(() => _loadingStock = true);
    try {
      final tenantId =
          Provider.of<AuthProvider>(context, listen: false).tenantId;
      if (tenantId == null) throw Exception('No tenant ID');

      final res = await http.get(
        Uri.parse(
            'https://fictilecore.com/api/finished-stock/all?tenantId=$tenantId'),
      );

      if (res.statusCode == 200) {
        final List<dynamic> list = jsonDecode(res.body);
        setState(() {
          _stockItems = list.map((e) => Stock.fromJson(e)).toList();
        });
      } else {
        throw Exception('Status ${res.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load stock: $e')),
        );
      }
    }
    if (mounted) setState(() => _loadingStock = false);
  }

  double get subtotal => _cart.fold(0.0, (s, i) => s + i.lineTotal);
  double get gstAmount => subtotal * _gstRate / 100;
  double get discount => double.tryParse(_discountCtrl.text.trim()) ?? 0.0;
  double get grandTotal => subtotal + gstAmount - discount;

  String? _validateGstin(String? value) {
    if (!_isRetailer) return null;
    if (value == null || value.trim().isEmpty)
      return 'GSTIN is required for retailers';
    final clean = value.trim().toUpperCase();
    if (clean.length != 15) return 'GSTIN must be 15 characters';
    final gstRegex = RegExp(
        r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}[Z]{1}[0-9A-Z]{1}$');
    if (!gstRegex.hasMatch(clean)) return 'Invalid GSTIN format';
    return null;
  }

  Future<void> _saveOrder() async {
    if (!_formKey.currentState!.validate()) return;

    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one item')),
      );
      return;
    }

    final missingHsn = _cart.any((item) => item.hsnCode.isEmpty);
    if (missingHsn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select HSN code for all items')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final tenantId = authProvider.tenantId;

      if (tenantId == null) {
        throw Exception('No tenant ID found. Please login again.');
      }

      final payload = {
        "tenantId": tenantId,
        "customerName": _customerName.text.trim(),
        "customerPhone": _customerPhone.text.trim(),
        "customerEmail": _customerEmail.text.trim(),
        "customerAddress": _customerAddress.text.trim(),
        "customerType": _isRetailer ? "RETAILER" : "INDIVIDUAL",

        // GSTIN only for retailers
        if (_isRetailer && _gstin.text.trim().isNotEmpty)
          "gstin": _gstin.text.trim().toUpperCase(),

        "placeOfSupply": _placeOfSupply,
        "gstRate": _gstRate,
        "discount": discount,

        // Invoice number (optional)
        if (_invoiceNo.text.trim().isNotEmpty)
          "invoiceNo": _invoiceNo.text.trim(),

        "items": _cart
            .map((item) => {
                  "stockId": item.stock.id,
                  "quantity": item.quantity,
                  "unitPrice": item.unitPrice,
                  "hsnCode": item.hsnCode,
                })
            .toList(),

        // Shipping Details (only if enabled)
        if (_addShipping && _shippingTo.text.trim().isNotEmpty)
          "shipment": {
            "transporterName": _shippingTransporter.text.trim(),
            "vehicleNumber": _vehicleNumber.text.trim(),
            "contact": _contact.text.trim(),
            "vehicleType": _vehicleType.text.trim(),
            "toAddress": _shippingTo.text.trim(), // Most important field
            "distanceKm": double.tryParse(_distanceKm.text.trim()) ?? 0,
            "ewayBillNo": _ewayBill.text.trim(),
            "transportMode": "Road",
            "status": "Pending"
          }
      };

      final url =
          'https://fictilecore.com/api/cashewmom/orders/tenant/$tenantId/create';

      final resp = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Order created successfully!'),
                backgroundColor: Colors.green),
          );
          Navigator.pop(context, true); // Return success
        }
      } else {
        final errorBody = jsonDecode(resp.body) as Map<String, dynamic>?;
        final errorMsg = errorBody?['message'] ??
            'Failed to create order (${resp.statusCode})';
        throw Exception(errorMsg);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 900;

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        title: const Text('Create Invoice / Order'),
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: theme.colorScheme.primaryContainer,
        foregroundColor: theme.colorScheme.onPrimaryContainer,
        actions: [
          if (!isWide)
            IconButton(
              icon: const Icon(Icons.receipt_long),
              onPressed: () => _showSummaryBottomSheet(theme),
              tooltip: 'View Summary',
            ),
        ],
      ),
      body: _loadingStock
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                            flex: 5, child: _buildFormContent(theme, size)),
                        Expanded(
                          flex: 4,
                          child: Container(
                            color: theme.colorScheme.surfaceContainer,
                            padding: const EdgeInsets.all(
                                32), // Fixed: Added proper padding
                            child: _buildSummaryPreview(theme, isWide: true),
                          ),
                        ),
                      ],
                    )
                  : _buildFormContent(theme, size),
            ),
      floatingActionButton: isWide
          ? null
          : FloatingActionButton.extended(
              onPressed: _saving ? null : _saveOrder,
              icon: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white))
                  : const Icon(Icons.save_rounded),
              label: const Text('Save Order'),
              backgroundColor: theme.colorScheme.primary,
            ),
    );
  }

  Widget _buildFormContent(ThemeData theme, Size size) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          20, 24, 20, size.width < 600 ? 140 : 60), // Fixed: Better padding
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Customer Type Toggle
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: true,
                      label: Text('Retailer',
                          style: TextStyle(fontWeight: FontWeight.w500)),
                      icon: Icon(Icons.store_outlined, size: 18),
                    ),
                    ButtonSegment(
                      value: false,
                      label: Text('Individual',
                          style: TextStyle(fontWeight: FontWeight.w500)),
                      icon: Icon(Icons.person_outline, size: 18),
                    ),
                  ],
                  selected: {_isRetailer},
                  onSelectionChanged: (v) {
                    setState(() => _isRetailer = v.first);
                  },
                  style: SegmentedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
            if (_addShipping)
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Shipping Details",
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _shippingTransporter,
                        decoration: InputDecoration(
                          labelText: "Reciever Name",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _contact,
                        decoration: InputDecoration(
                          labelText: "Contact Number",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _shippingTo,
                        decoration: InputDecoration(
                          labelText: "Shipping Address",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _vehicleNumber,
                        decoration: InputDecoration(
                          labelText: "Vehicle Number(Optional)",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _vehicleType,
                        decoration: InputDecoration(
                          labelText: "Vehicle Type(Optional)",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _distanceKm,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "Distance (KM)(Optional)",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _ewayBill,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "E-Way Bill Number(Optional)",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 32), // Improved spacing

            // Customer Details Card
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(28), // Improved padding
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.person_2_outlined,
                            color: theme.colorScheme.primary),
                        const SizedBox(width: 12),
                        Text('Customer Details',
                            style: theme.textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 28), // Better spacing after title

                    TextFormField(
                      controller: _customerName,
                      decoration: InputDecoration(
                        labelText: 'Customer Name *',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                      validator: (v) =>
                          v?.trim().isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _customerPhone,
                            decoration: InputDecoration(
                              labelText: 'Phone',
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              prefixIcon: const Icon(Icons.phone_outlined),
                            ),
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _customerEmail,
                            decoration: InputDecoration(
                              labelText: 'Email',
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              prefixIcon: const Icon(Icons.email_outlined),
                            ),
                            keyboardType: TextInputType.emailAddress,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _customerAddress,
                      decoration: InputDecoration(
                        labelText: 'Address',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.location_on_outlined),
                      ),
                      maxLines: 2,
                    ),

                    if (_isRetailer) ...[
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _gstin,
                        decoration: InputDecoration(
                          labelText: 'GSTIN *',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          hintText: '29AAACC1234C1Z5',
                          prefixIcon: const Icon(Icons.receipt_long_outlined),
                        ),
                        textCapitalization: TextCapitalization.characters,
                        validator: _validateGstin,
                      ),
                    ],

                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _invoiceNo,
                      decoration: InputDecoration(
                        labelText: 'Invoice / Order No',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.receipt_outlined),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            SwitchListTile(
              title: const Text("Add Shipping Details"),
              subtitle: const Text("Enable if order requires shipment"),
              value: _addShipping,
              onChanged: (v) {
                setState(() {
                  _addShipping = v;
                });
              },
            ),

            const SizedBox(height: 36), // Improved spacing

            // Items Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('Order Items',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w600)),
                FilledButton.icon(
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: const Text('Add Item'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _showAddItemSheet,
                ),
              ],
            ),
            const SizedBox(height: 16), // Improved spacing

            if (_cart.isEmpty)
              _buildEmptyCart(theme)
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _cart.length,
                itemBuilder: (context, index) {
                  return _buildCartItemRow(_cart[index], index, theme);
                },
              ),

            const SizedBox(height: 40), // Improved spacing

            // Totals Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTotalRow(
                      'Subtotal',
                      '₹${subtotal.toStringAsFixed(2)}',
                      theme,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'GST Rate',
                            style: theme.textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: DropdownButton<double>(
                            value: _gstRate,
                            underline: const SizedBox(),
                            items: const [0, 5, 12, 18, 28]
                                .map((r) => DropdownMenuItem(
                                      value: r.toDouble(),
                                      child: Text(
                                        '$r%',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ))
                                .toList(),
                            onChanged: (v) => setState(() => _gstRate = v!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildTotalRow(
                      'GST (${_gstRate.toStringAsFixed(1)}%)',
                      '₹${gstAmount.toStringAsFixed(2)}',
                      theme,
                    ),
                    const Divider(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Discount',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        Flexible(
                          child: TextField(
                            controller: _discountCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textAlign: TextAlign.end,
                            decoration: InputDecoration(
                              suffixText: '₹',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Grand Total',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Expanded(
                          child: FittedBox(
                            alignment: Alignment.centerRight,
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '₹${grandTotal.toStringAsFixed(2)}',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildTotalRow(String label, String amount, ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.titleMedium),
        Text(
          amount,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
        ),
      ],
    );
  }

  Widget _buildEmptyCart(ThemeData theme) {
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 90), // Slightly improved
        child: Column(
          children: [
            Icon(Icons.inventory_2_outlined,
                size: 88, color: theme.colorScheme.outline),
            const SizedBox(height: 20),
            Text(
              'No items added yet',
              style: theme.textTheme.titleLarge
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap "Add Item" to start building your order',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItemRow(OrderItem item, int index, ThemeData theme) {
    return Dismissible(
      key: ValueKey(item.stock.id + index.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
      ),
      onDismissed: (_) => setState(() => _cart.removeAt(index)),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  item.stock.grade.substring(0, 1).toUpperCase(),
                  style: TextStyle(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.stock.grade,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 16)),
                    Text(
                      '₹${item.unitPrice.toStringAsFixed(2)} × ${item.quantity.toStringAsFixed(1)}',
                      style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 13.5),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        iconSize: 22,
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () {
                          if (item.quantity > 0.5) {
                            setState(() => item.quantity -= 0.5);
                          }
                        },
                      ),
                      SizedBox(
                        width: 52,
                        child: Text(
                          item.quantity.toStringAsFixed(1),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                      IconButton(
                        iconSize: 22,
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () {
                          if (item.quantity + 0.5 <=
                              item.stock.availableQuantity) {
                            setState(() => item.quantity += 0.5);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '₹${item.lineTotal.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // _showAddItemSheet and _showSummaryBottomSheet remain unchanged (as requested)

  void _showAddItemSheet() {
    // ... (your existing code - no change)
    Stock? selectedStock;
    final qtyCtrl = TextEditingController(text: '1.0');
    final priceCtrl = TextEditingController();
    String? selectedHsn;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: EdgeInsets.fromLTRB(
                  20, 24, 20, MediaQuery.of(context).viewInsets.bottom + 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Add New Item',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 28),
                  DropdownButtonFormField<Stock>(
                    value: selectedStock,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Select Product',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                    ),
                    items: _stockItems.map((s) {
                      final used = _cart
                          .where((o) => o.stock.id == s.id)
                          .fold(0.0, (sum, o) => sum + o.quantity);
                      final remain = s.availableQuantity - used;
                      return DropdownMenuItem<Stock>(
                        value: s,
                        child: Text(
                            '${s.grade}  •  ${remain.toStringAsFixed(1)} left'),
                      );
                    }).toList(),
                    onChanged: (v) => setSheetState(() => selectedStock = v),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedHsn,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'HSN Code *',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    items: _hsnOptions.map((hsn) {
                      return DropdownMenuItem<String>(
                        value: hsn['code'],
                        child: Text(hsn['desc']!),
                      );
                    }).toList(),
                    onChanged: (v) => setSheetState(() => selectedHsn = v),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: qtyCtrl,
                          decoration: InputDecoration(
                            labelText: 'Quantity (kg)',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: priceCtrl,
                          decoration: InputDecoration(
                            labelText: 'Unit Price (₹)',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: () {
                      if (selectedStock == null || selectedHsn == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Please select product and HSN code')),
                        );
                        return;
                      }

                      final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                      final price = double.tryParse(priceCtrl.text.trim()) ?? 0;

                      if (qty <= 0 || price <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Quantity and price must be greater than 0')),
                        );
                        return;
                      }

                      final used = _cart
                          .where((o) => o.stock.id == selectedStock!.id)
                          .fold(0.0, (sum, o) => sum + o.quantity);
                      if (qty + used > selectedStock!.availableQuantity) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Not enough stock available')),
                        );
                        return;
                      }

                      setState(() {
                        _cart.add(OrderItem(
                          stock: selectedStock!,
                          quantity: qty,
                          unitPrice: price,
                          hsnCode: selectedHsn!,
                        ));
                      });
                      Navigator.pop(context);
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Add to Order',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSummaryBottomSheet(ThemeData theme) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.6,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            padding: const EdgeInsets.all(24),
            child: _buildSummaryPreview(theme, isWide: false),
          );
        },
      ),
    );
  }

  // Updated Summary Preview with Save Button on Desktop
  Widget _buildSummaryPreview(ThemeData theme, {bool isWide = false}) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'INVOICE SUMMARY',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
              if (grandTotal > 0)
                Chip(
                  label: Text(
                    '₹${grandTotal.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  backgroundColor: theme.colorScheme.primaryContainer,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 20),

          Text('Customer Information',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          _buildInfoRow(
              Icons.person,
              _customerName.text.trim().isEmpty
                  ? '—'
                  : _customerName.text.trim()),
          if (_customerPhone.text.trim().isNotEmpty)
            _buildInfoRow(Icons.phone, _customerPhone.text.trim()),
          if (_customerEmail.text.trim().isNotEmpty)
            _buildInfoRow(Icons.email, _customerEmail.text.trim()),
          if (_customerAddress.text.trim().isNotEmpty)
            _buildInfoRow(Icons.location_on, _customerAddress.text.trim()),
          if (_isRetailer && _gstin.text.trim().isNotEmpty)
            _buildInfoRow(Icons.receipt_long,
                'GSTIN: ${_gstin.text.trim().toUpperCase()}'),

          const SizedBox(height: 32),
          Text('Items (${_cart.length})',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),

          if (_cart.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                  child: Text('No items added yet',
                      style: TextStyle(color: Colors.grey))),
            )
          else
            ..._cart.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          '${item.stock.grade} × ${item.quantity.toStringAsFixed(1)}\nHSN: ${item.hsnCode}',
                          style: const TextStyle(fontSize: 15.5),
                        ),
                      ),
                      Text(
                        '₹${item.lineTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 16),
                      ),
                    ],
                  ),
                )),

          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 24),

          _buildSummaryTotalRow('Subtotal', '₹${subtotal.toStringAsFixed(2)}'),
          _buildSummaryTotalRow('GST (${_gstRate.toStringAsFixed(1)}%)',
              '₹${gstAmount.toStringAsFixed(2)}'),
          _buildSummaryTotalRow(
              'Discount', '- ₹${discount.toStringAsFixed(2)}'),
          const Divider(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Grand Total',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              Text(
                '₹${grandTotal.toStringAsFixed(2)}',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),

          // Save Order Button - Only for Desktop
          if (isWide) ...[
            const SizedBox(height: 40),
            const Divider(),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _saveOrder,
                icon: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white))
                    : const Icon(Icons.save_rounded),
                label: const Text('Save Order',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15.5))),
        ],
      ),
    );
  }

  Widget _buildSummaryTotalRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
