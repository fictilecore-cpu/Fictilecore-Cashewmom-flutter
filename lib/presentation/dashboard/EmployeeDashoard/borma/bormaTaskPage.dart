import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class TasksPage extends StatefulWidget {
  final int tenantId;
  final int employeeId;

  const TasksPage({
    super.key,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  bool isLoading = true;
  List<dynamic> reports = [];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  // ---------------------------------------------------
  // FETCH REPORTS
  // ---------------------------------------------------
  Future<void> _loadReports() async {
    setState(() => isLoading = true);

    final url =
        "https://fictilecore.com/api/shelling-reports/tenant/${widget.tenantId}/pending";

    try {
      final res = await http.get(Uri.parse(url));
      if (!mounted) return;

      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        data.sort((a, b) => (b["date"] ?? "").compareTo(a["date"] ?? ""));
        setState(() {
          reports = data;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (_) {
      setState(() => isLoading = false);
    }
  }

  // ---------------------------------------------------
  // PATCH STATUS = COMPLETED
  // ---------------------------------------------------
  Future<void> _markShellingCompleted(int reportId) async {
    final url =
        "https://fictilecore.com/api/shelling-reports/tenant/${widget.tenantId}/report/$reportId";

    await http.patch(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"status": "Completed"}),
    );
  }

  // ---------------------------------------------------
  // CLOSE TASK CONFIRMATION
  // ---------------------------------------------------
  Future<void> _confirmCloseTask(Map<String, dynamic> report) async {
    final confirm = await showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Close Task"),
        content: const Text("Are you sure you want to close this task?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text("Cancel")),
          ElevatedButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text("Close")),
        ],
      ),
    );

    if (confirm == true) {
      await _markShellingCompleted(report["id"]);
      _loadReports();
    }
  }

  // ---------------------------------------------------
  // UI
  // ---------------------------------------------------
@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.grey.shade100,
    appBar: AppBar(
      title: const Text("Shelling Tasks"),
      elevation: 1,
    ),
    body: isLoading
        ? const Center(child: CircularProgressIndicator())
        : reports.isEmpty
            ? const Center(child: Text("No pending tasks"))
            : RefreshIndicator(
                onRefresh: _loadReports,
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: reports.length,
                  itemBuilder: (context, index) {
                    final r = reports[index];
                    return _taskCard(r);
                  },
                ),
              ),
  );
}

Widget _taskCard(Map<String, dynamic> r) {
  return Card(
    margin: const EdgeInsets.only(bottom: 12),
    elevation: 2,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [
              Expanded(
                child: Text(
                  "Lot: ${r["lotMark"] ?? "-"}",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              _actionMenu(r),
            ],
          ),

          const SizedBox(height: 6),

          _infoRow("Origin", r["origin"]),
          _infoRow("Size", r["sizeRange"]),

          const Divider(height: 20),

          _infoRow("Wholes", r["wholes"]),
          _infoRow("Broken", r["broken"]),
          _infoRow("Rejection", r["rejection"]),
          _infoRow("Uncut", r["uncut"]),
          _infoRow("Partly", r["partly"]),

          if (r["updatedBy"] != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                "Updated By: ${r["updatedBy"]}",
                style: const TextStyle(
                    fontSize: 12, fontStyle: FontStyle.italic),
              ),
            ),
        ],
      ),
    ),
  );
}
Widget _infoRow(String label, dynamic value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(label,
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        Expanded(
          flex: 4,
          child: Text(value?.toString() ?? "-"),
        ),
      ],
    ),
  );
}
  // ---------------------------------------------------
  // MOBILE TABLE
  // ---------------------------------------------------
  Widget _mobileTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: 750,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              color: Colors.blueGrey.shade700,
              child: const Row(
                children: [
                  _MobileHeader("Lot"),
                  _MobileHeader("Origin"),
                  _MobileHeader("Size"),
                  _MobileHeader("Wholes"),
                  _MobileHeader("Broken"),
                  _MobileHeader("Rejection"),
                  _MobileHeader("Uncut"),
                  _MobileHeader("Partly"),
                  _MobileHeader("Updated By"),
                  _MobileHeader("Action"),
                ],
              ),
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height - 180,
              child: ListView.builder(
                itemCount: reports.length,
                itemBuilder: (context, index) {
                  final r = reports[index];

                  return Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 8),
                    child: Row(
                      children: [
                        _mobileCell(r["lotMark"]),
                        _mobileCell(r["origin"]),
                        _mobileCell(r["sizeRange"]),
                        _mobileCell(r["wholes"]),
                        _mobileCell(r["broken"]),
                        _mobileCell(r["rejection"]),
                        _mobileCell(r["uncut"]),
                        _mobileCell(r["partly"]),
                        _mobileCell(r["updatedBy"]),
                        Expanded(child: _actionMenu(r)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------
  // DESKTOP TABLE
  // ---------------------------------------------------
  Widget _desktopTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: 1200,
        child: Column(
          children: [
            _tableHeader(),
            const SizedBox(height: 6),
            SizedBox(
              height: MediaQuery.of(context).size.height - 220,
              child: ListView.builder(
                itemCount: reports.length,
                itemBuilder: (context, index) {
                  return _tableRow(reports[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tableHeader() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.blueGrey.shade700,
      child: const Row(
        children: [
          _Header("Lot"),
          _Header("Origin"),
          _Header("Size"),
          _Header("Wholes"),
          _Header("Broken"),
          _Header("Rejection"),
          _Header("Action"),
        ],
      ),
    );
  }

  Widget _tableRow(Map<String, dynamic> r) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _cell(r["lotMark"]),
            _cell(r["origin"]),
            _cell(r["sizeRange"]),
            _cell(r["wholes"]),
            _cell(r["broken"]),
            _cell(r["rejection"]),
            Expanded(child: _actionMenu(r)),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------
  // ACTION MENU
  // ---------------------------------------------------
Widget _actionMenu(Map<String, dynamic> report) {
  return PopupMenuButton<String>(
    onSelected: (value) async {
      if (value == "update") {
        _openUpdateDialog(report);
      } else if (value == "close") {
        _confirmCloseTask(report);
      }
    },
    itemBuilder: (context) => const [
      PopupMenuItem(value: "update", child: Text("Update Task")),
      PopupMenuItem(value: "close", child: Text("Close Task")),
    ],
    icon: const Icon(Icons.more_vert),
  );
}
  // ---------------------------------------------------
  // UPDATE DIALOG
  // ---------------------------------------------------
  void _openUpdateDialog(Map<String, dynamic> report) {
    final aftrBormaWholesCtrl = TextEditingController();
    final aftrBormaBrokensCtrl = TextEditingController();
    final shortWholesCtrl = TextEditingController();
    final shortBrokensCtrl = TextEditingController();
    final moistureCtrl = TextEditingController();
    final durationCtrl = TextEditingController();
    final tempCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text("Submit Borma Output"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                _readOnlyRow("Lot Mark", report["lotMark"]),
                _readOnlyRow("Origin", report["origin"]),
                _readOnlyRow("Size Range", report["sizeRange"]),
                _readOnlyRow("Wholes", report["wholes"]),
                _readOnlyRow("Brokens", report["broken"]),
                _readOnlyRow("Rejection", report["rejection"]),
                const Divider(),
                _numberInput("Kernel Moisture", moistureCtrl),
                _numberInput("Borma Time Duration", durationCtrl),
                _numberInput("Borma Temperature", tempCtrl),
                _numberInput("After Borma Wholes", aftrBormaWholesCtrl),
                _numberInput("After Borma Brokens", aftrBormaBrokensCtrl),
                _numberInput("Short Wholes", shortWholesCtrl),
                _numberInput("Short Brokens", shortBrokensCtrl),
                _textInput("Comment / Note", noteCtrl),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("Cancel")),
            ElevatedButton(
              child: const Text("Submit"),
              onPressed: () async {
                final payload = {
                  "lotMark": report["lotMark"],
                  "origin": report["origin"],
                  "sizeRange": report["sizeRange"],
                  "recievedWholes":report["wholes"],
                  "recievedBrokens":report["broken"],
                  "afterBormaKernelMoisture": moistureCtrl.text,
                  "bormaTimeDuration": durationCtrl.text,
                  "bormaTemperature": tempCtrl.text,
                  "aftrBormaWholes":
                      double.tryParse(aftrBormaWholesCtrl.text) ?? 0,
                  "aftrBormaBrokens":
                      double.tryParse(aftrBormaBrokensCtrl.text) ?? 0,
                  "shortWholes": double.tryParse(shortWholesCtrl.text) ?? 0,
                  "shortBrokens": double.tryParse(shortBrokensCtrl.text) ?? 0,
                  "note": noteCtrl.text.trim(),
                  "status": "Pending"
                };

                final url =
                    "https://fictilecore.com/api/borma-reports/tenant/${widget.tenantId}/employee/${widget.employeeId}";

                final res = await http.post(
                  Uri.parse(url),
                  headers: {"Content-Type": "application/json"},
                  body: jsonEncode(payload),
                );

                if (res.statusCode == 200 || res.statusCode == 201) {
                  if (!mounted) return;
                  Navigator.pop(ctx);
                  _loadReports();
                }
              },
            ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------
  // HELPERS
  // ---------------------------------------------------
  Widget _cell(dynamic value) =>
      Expanded(child: Text(value?.toString() ?? "-"));

  Widget _mobileCell(dynamic value) =>
      Expanded(child: Text(value?.toString() ?? "-"));

  Widget _readOnlyRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Expanded(
            child: Text(value?.toString() ?? "-",
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _numberInput(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        decoration:
            InputDecoration(labelText: label, border: OutlineInputBorder()),
      ),
    );
  }

  Widget _textInput(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        maxLines: 3,
        decoration:
            InputDecoration(labelText: label, border: OutlineInputBorder()),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);

  @override
  Widget build(BuildContext context) {
    return Expanded(
        child: Text(text,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)));
  }
}

class _MobileHeader extends StatelessWidget {
  final String text;
  const _MobileHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Expanded(
        child: Text(text,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)));
  }
}