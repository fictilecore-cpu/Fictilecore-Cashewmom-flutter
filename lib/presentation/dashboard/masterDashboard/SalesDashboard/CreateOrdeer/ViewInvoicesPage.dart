import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cashewmom/state/auth_provider.dart';

class Invoice {
  final String invoiceNo;
  final String customerName;
  final String customerPhone;
  final String? gstin;
  final String date;
  final double grandTotal;
  final List<Map<String, dynamic>> items;
  final double gstAmount;
  final double discount;
  final double gstRate;
  final String customerEmail;
  final String customerAddress;
  final Map<String, dynamic>? shipment;
  final String? note;

  Invoice({
    required this.invoiceNo,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    this.gstin,
    required this.date,
    required this.grandTotal,
    required this.items,
    required this.gstAmount,
    required this.discount,
    required this.gstRate,
    required this.customerAddress,
    this.shipment,
    this.note,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      invoiceNo: json['invoiceNo'] ?? '',
      customerName: json['customerName'] ?? '',
      customerPhone: json['customerPhone'] ?? '',
      gstin: json['gstin'],
      date: json['date'] ?? '',
      grandTotal: (json['grandTotal'] as num?)?.toDouble() ?? 0.0,
      items: List<Map<String, dynamic>>.from(json['items'] ?? []),
      gstAmount: (json['gstAmount'] as num?)?.toDouble() ?? 0.0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
      gstRate: (json['gstRate'] as num?)?.toDouble() ?? 18.0,
      customerEmail: json["customerEmail"] ?? '',
      customerAddress: json["customerAddress"] ?? '',
      shipment: json["shipment"],
      note: json["note"],
    );
  }
}

class ViewInvoicesPage extends StatefulWidget {
  const ViewInvoicesPage({super.key});

  @override
  State<ViewInvoicesPage> createState() => _ViewInvoicesPageState();
}

class _ViewInvoicesPageState extends State<ViewInvoicesPage> {
  List<Invoice> _invoices = [];
  bool _loading = false;
  bool _hasMore = true;
  String _searchQuery = '';
  String _sortBy = 'newest';

  int _page = 0;
  final int _size = 15;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

 pw.Widget _pdfBankRow(
    String label, String value, pw.Font boldFont, pw.Font normalFont) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 8), // slightly more spacing
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: 40, // increase width to accommodate longer labels
          child: pw.Text("$label:",
              style: pw.TextStyle(font: boldFont, fontSize: 9)),
        ),
        pw.Expanded(
          child: pw.Text(value,
              style: pw.TextStyle(font: normalFont, fontSize: 9)),
        ),
      ],
    ),
  );
}

  @override
  void initState() {
    super.initState();
    _fetchInvoices(isInitial: true);
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChanged);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 300 &&
        !_loading &&
        _hasMore) {
      _fetchInvoices();
    }
  }

  void _onSearchChanged() {
    setState(() => _searchQuery = _searchController.text.trim());
    _resetAndFetch();
  }

  Future<void> _resetAndFetch() async {
    setState(() {
      _page = 0;
      _invoices.clear();
      _hasMore = true;
    });
    await _fetchInvoices(isInitial: true);
  }

  Future<void> _fetchInvoices({bool isInitial = false}) async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);

    try {
      final tenantId =
          Provider.of<AuthProvider>(context, listen: false).tenantId;
      final url =
          'https://fictilecore.com/api/cashewmom/orders/tenant/$tenantId'
          '?page=$_page&size=$_size&search=$_searchQuery&sort=$_sortBy';

      final res = await http.get(Uri.parse(url));

      if (res.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(res.body);
        final List<Invoice> newInvoices =
            (data['content'] as List).map((e) => Invoice.fromJson(e)).toList();

        setState(() {
          if (isInitial) _invoices.clear();
          _invoices.addAll(newInvoices);
          _page++;
          _hasMore = newInvoices.length == _size;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Error: $e"),
              action: SnackBarAction(
                  label: "Retry",
                  onPressed: () => _fetchInvoices(isInitial: isInitial))),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _refresh() async => await _resetAndFetch();

  Future<List<dynamic>?> fetchActiveAccounts(int tenantId) async {
    try {
      final response = await http.get(Uri.parse(
          "https://fictilecore.com/api/tenants/$tenantId/accounts/active"));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) return decoded;
        if (decoded is Map && decoded['content'] != null)
          return decoded['content'] as List?;
      }
    } catch (e) {
      debugPrint("Active accounts fetch error: $e");
    }
    return null;
  }

  // ==================== UPDATED PDF WITH CONDITIONAL BANK BOX ====================
  Future<Uint8List> _generatePDF(Invoice invoice) async {
    final pdf = pw.Document();

    final regular =
        pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Regular.ttf'));
    final bold =
        pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Bold.ttf'));

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final tenantId = auth.tenantId;

    final List<dynamic>? activeAccounts =
        tenantId != null ? await fetchActiveAccounts(tenantId) : null;
    final Map<String, dynamic>? account =
        activeAccounts != null && activeAccounts.isNotEmpty
            ? activeAccounts[0] as Map<String, dynamic>
            : null;

    final tenantName = auth.tenantName ?? "CashewMom";
    final tenantAddress = auth.tenantAddress ?? "";
    final gstNumber = auth.gstNumber;
    final contact = auth.contact;
    final email = auth.email;

    pw.ImageProvider? logoImage;
    final logoUrl = auth.tenantLogoUrl;
    if (logoUrl != null && logoUrl.isNotEmpty) {
      try {
        logoImage = await networkImage(logoUrl);
      } catch (e) {
        debugPrint("Logo load failed: $e");
      }
    }

    final cgst = invoice.gstAmount / 2;
    final sgst = invoice.gstAmount / 2;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 35),
        footer: (ctx) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text("Page ${ctx.pageNumber} of ${ctx.pagesCount}",
              style: pw.TextStyle(
                  font: regular, fontSize: 9, color: PdfColors.grey600)),
        ),
        build: (ctx) => [
          // ==================== TOP SECTION ====================
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (logoImage != null)
                pw.Image(logoImage,
                    width: 110, height: 70, fit: pw.BoxFit.contain)
              else
                pw.Container(
                  width: 110,
                  height: 70,
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Center(
                      child: pw.Text("LOGO",
                          style: pw.TextStyle(
                              font: bold,
                              fontSize: 16,
                              color: PdfColors.grey500))),
                ),
              pw.SizedBox(width: 25),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(tenantName,
                        style: pw.TextStyle(font: bold, fontSize: 24)),
                    pw.SizedBox(height: 6),
                    pw.Text(tenantAddress,
                        style: pw.TextStyle(font: regular, fontSize: 10),
                        textAlign: pw.TextAlign.right),
                    if (gstNumber != null)
                      pw.Text("GSTIN: $gstNumber",
                          style: pw.TextStyle(font: regular, fontSize: 10)),
                    if (contact != null)
                      pw.Text("Phone: $contact",
                          style: pw.TextStyle(font: regular, fontSize: 10)),
                    if (email != null)
                      pw.Text("Email: $email",
                          style: pw.TextStyle(font: regular, fontSize: 10)),
                  ],
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 15),
          pw.Divider(thickness: 1.5, color: PdfColors.blueGrey800),
          pw.SizedBox(height: 20),

          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text("TAX INVOICE",
                  style: pw.TextStyle(
                      font: bold, fontSize: 28, color: PdfColors.blueGrey900)),
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    _pdfKeyValue(
                        "Invoice No", invoice.invoiceNo, bold, regular),
                    _pdfKeyValue(
                        "Date",
                        DateFormat('dd MMM yyyy')
                            .format(DateTime.parse(invoice.date)),
                        bold,
                        regular),
                  ],
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 25),

          // Bill To + Shipment
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(14),
                  decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey400),
                      borderRadius: pw.BorderRadius.circular(8)),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text("Bill To",
                          style: pw.TextStyle(
                              font: bold,
                              fontSize: 15,
                              color: PdfColors.blueGrey800)),
                      pw.SizedBox(height: 8),
                      pw.Text(invoice.customerName,
                          style: pw.TextStyle(font: bold, fontSize: 13)),
                      pw.Text(invoice.customerAddress,
                          style: pw.TextStyle(fontSize: 10)),
                      pw.Text(invoice.customerEmail,
                          style: pw.TextStyle(fontSize: 10)),
                      pw.Text(invoice.customerPhone,
                          style: pw.TextStyle(fontSize: 10)),
                      if (invoice.gstin != null)
                        pw.Text("GSTIN: ${invoice.gstin}",
                            style: pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(width: 16),
              if (invoice.shipment != null)
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(14),
                    decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.grey400),
                        borderRadius: pw.BorderRadius.circular(8)),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("Shipment Details",
                            style: pw.TextStyle(
                                font: bold,
                                fontSize: 15,
                                color: PdfColors.blueGrey800)),
                        pw.SizedBox(height: 8),
                        pw.Text(
                            "Name : ${invoice.shipment!["transporterName"] ?? '-'}",
                            style: pw.TextStyle(fontSize: 10)),
                        pw.Text(
                            "Address : ${invoice.shipment!["toAddress"] ?? '-'}",
                            style: pw.TextStyle(fontSize: 10)),
                        pw.Text(
                            "Contact : ${invoice.shipment!["contact"] ?? '-'}",
                            style: pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          pw.SizedBox(height: 25),

          // ==================== ITEMS TABLE ====================
          pw.Text("Items", style: pw.TextStyle(font: bold, fontSize: 16)),
          pw.SizedBox(height: 8),

          pw.Table.fromTextArray(
            border: pw.TableBorder.all(color: PdfColors.grey500, width: 0.7),
            headerDecoration:
                const pw.BoxDecoration(color: PdfColors.blueGrey100),
            headerStyle: pw.TextStyle(font: bold, fontSize: 10),
            cellStyle: pw.TextStyle(font: regular, fontSize: 9),
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            cellAlignment: pw.Alignment.centerLeft,
            headerAlignment: pw.Alignment.centerLeft,
            headers: const [
              "Description",
              "HSN/SAC",
              "Qty",
              "Rate (₹)",
              "Taxable Value (₹)",
              "GST Rate",
              "GST Amt (₹)",
              "Amount (₹)"
            ],
            data: invoice.items.map((item) {
              final qty = (item["quantity"] as num).toDouble();
              final rate = (item["unitPrice"] as num).toDouble();
              final taxable = rate * qty;
              final gstAmt = taxable * (invoice.gstRate / 100);

              return [
                item["grade"] ?? "Cashew Product",
                item["hsnCode"] ?? "-",
                qty.toStringAsFixed(0),
                rate.toStringAsFixed(2),
                taxable.toStringAsFixed(2),
                "${invoice.gstRate}%",
                gstAmt.toStringAsFixed(2),
                (taxable + gstAmt).toStringAsFixed(2),
              ];
            }).toList(),
          ),

          pw.SizedBox(height: 25),

          // ==================== BOTTOM SECTION: Conditional Bank + Totals ====================
          if (account != null)
            // When Bank Details Exist → Bank (Left) | Totals (Right)
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Bank Details - LEFT
                pw.Expanded(
                  flex: 2,
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(
                        12), // increase internal spacing
                    margin: const pw.EdgeInsets.only(
                        top: 8), // optional, prevents touching above content
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey400),
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("Bank Details",
                            style: pw.TextStyle(
                                font: bold,
                                fontSize: 11, // slightly larger for readability
                                color: PdfColors.blueGrey800)),
                        pw.SizedBox(height: 10),
                        _pdfBankRow("Name", account['accountName'] ?? '-', bold,
                            regular),
                        _pdfBankRow("A/C", account['accountNumber'] ?? '-',
                            bold, regular),
                        _pdfBankRow(
                            "IFSC", account['ifscCode'] ?? '-', bold, regular),
                        _pdfBankRow(
                            "Bank", account['bankName'] ?? '-', bold, regular),
                        _pdfBankRow("Branch", account['branchName'] ?? '-',
                            bold, regular),
                      ],
                    ),
                  ),
                ),

                pw.SizedBox(width: 20),

                // Totals - RIGHT
                pw.Expanded(
                  flex: 3,
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(14),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey400),
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Column(
                      children: [
                        _pdfAmountRow("Subtotal",
                            invoice.grandTotal + invoice.discount, regular),
                        _pdfAmountRow(
                            "CGST (${invoice.gstRate / 2}%)", cgst, regular),
                        _pdfAmountRow(
                            "SGST (${invoice.gstRate / 2}%)", sgst, regular),
                        if (invoice.discount > 0)
                          _pdfAmountRow("Discount", -invoice.discount, regular),
                        pw.Divider(thickness: 1.2),
                        _pdfAmountRow("Grand Total", invoice.grandTotal, bold,
                            isBold: true),
                      ],
                    ),
                  ),
                ),
              ],
            )
          else
            // When NO Bank Details → Only Totals Box (Full Width)
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                children: [
                  _pdfAmountRow("Subtotal",
                      invoice.grandTotal + invoice.discount, regular),
                  _pdfAmountRow(
                      "CGST (${invoice.gstRate / 2}%)", cgst, regular),
                  _pdfAmountRow(
                      "SGST (${invoice.gstRate / 2}%)", sgst, regular),
                  if (invoice.discount > 0)
                    _pdfAmountRow("Discount", -invoice.discount, regular),
                  pw.Divider(thickness: 1.2),
                  _pdfAmountRow("Grand Total", invoice.grandTotal, bold,
                      isBold: true),
                ],
              ),
            ),

          pw.SizedBox(height: 15),

          // Note
          if (invoice.note != null && invoice.note!.isNotEmpty)
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300)),
              child: pw.Text("Note: ${invoice.note}",
                  style: pw.TextStyle(
                      font: regular,
                      fontSize: 10,
                      fontStyle: pw.FontStyle.italic)),
            ),

          pw.SizedBox(height: 25),

          // Signature
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Column(
              children: [
                pw.Container(
                  width: 200,
                  height: 50,
                  decoration: pw.BoxDecoration(
                      border: pw.Border(bottom: pw.BorderSide(width: 1.5))),
                ),
                pw.SizedBox(height: 8),
                pw.Text("Authorized Signatory",
                    style: pw.TextStyle(font: bold, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  pw.Widget _pdfKeyValue(
      String key, String value, pw.Font boldFont, pw.Font normalFont) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(key, style: pw.TextStyle(font: boldFont, fontSize: 11)),
          pw.Text(value, style: pw.TextStyle(font: normalFont, fontSize: 11)),
        ],
      ),
    );
  }

  pw.Widget _pdfAmountRow(String label, double amount, pw.Font font,
      {bool isBold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: pw.TextStyle(
                  font: font, fontWeight: isBold ? pw.FontWeight.bold : null)),
          pw.Text(
            "₹ ${amount.toStringAsFixed(2)}",
            style: pw.TextStyle(
              font: font,
              fontWeight: isBold ? pw.FontWeight.bold : null,
              color: amount < 0 ? PdfColors.red600 : null,
            ),
          ),
        ],
      ),
    );
  }

  // PDF Actions
  Future<void> _downloadPDF(Invoice invoice) async {
    final bytes = await _generatePDF(invoice);
    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/${invoice.invoiceNo}.pdf");
    await file.writeAsBytes(bytes);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("PDF saved successfully")));
    }
  }

  Future<void> _sharePDF(Invoice invoice) async {
    final bytes = await _generatePDF(invoice);
    await Share.shareXFiles([
      XFile.fromData(bytes,
          mimeType: 'application/pdf', name: '${invoice.invoiceNo}.pdf')
    ]);
  }

  void _openPDFPreview(Invoice invoice) async {
    final bytes = await _generatePDF(invoice);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text("Invoice ${invoice.invoiceNo}")),
          body: PdfPreview(build: (format) => bytes),
        ),
      ),
    );
  }

  Widget _buildInvoiceCard(Invoice inv, ThemeData theme) {
    final date = DateTime.parse(inv.date);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openPDFPreview(inv),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(inv.invoiceNo.substring(0, 1).toUpperCase(),
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onPrimaryContainer)),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(inv.invoiceNo,
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w600)),
                          Text(DateFormat('dd MMM yyyy').format(date),
                              style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ],
                  ),
                  Text("₹${inv.grandTotal.toStringAsFixed(0)}",
                      style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary)),
                ],
              ),
              const SizedBox(height: 12),
              Text(inv.customerName, style: const TextStyle(fontSize: 15.5)),
              if (inv.gstin != null)
                Text("GSTIN: ${inv.gstin}",
                    style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 13)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton.filledTonal(
                      icon: const Icon(Icons.visibility),
                      onPressed: () => _openPDFPreview(inv)),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                      icon: const Icon(Icons.download),
                      onPressed: () => _downloadPDF(inv)),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                      icon: const Icon(Icons.share),
                      onPressed: () => _sharePDF(inv)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
          title: const Text("Invoices",
              style: TextStyle(fontWeight: FontWeight.w600))),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: "Search invoice or customer...",
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none),
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        "newest",
                        "oldest",
                        "amount_high",
                        "amount_low"
                      ].map((sort) {
                        final label = {
                          "newest": "Newest",
                          "oldest": "Oldest",
                          "amount_high": "High Amount",
                          "amount_low": "Low Amount"
                        }[sort]!;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(label),
                            selected: _sortBy == sort,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() => _sortBy = sort);
                                _resetAndFetch();
                              }
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _invoices.isEmpty && !_loading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long_outlined,
                              size: 80, color: theme.colorScheme.outline),
                          const SizedBox(height: 16),
                          Text("No invoices found",
                              style: theme.textTheme.titleLarge),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount:
                          _invoices.length + (_hasMore || _loading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _invoices.length) {
                          return _loading
                              ? const Center(
                                  child: Padding(
                                      padding: EdgeInsets.all(20),
                                      child: CircularProgressIndicator()))
                              : const SizedBox();
                        }
                        return _buildInvoiceCard(_invoices[index], theme);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}

extension on AuthProvider {
  String? get tenantLogoUrl {
    // Replace with your backend logo endpoint
    if (tenantId != null) {
      return "https://fictilecore.com/api/tenants/$tenantId/logo";
    }
    return null;
  }
}
