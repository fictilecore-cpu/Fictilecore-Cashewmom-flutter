import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class Shellingviewdata extends StatefulWidget {
  final int tenantId;
  final int employeeId;

  const Shellingviewdata({
    super.key,
    required this.tenantId,
    required this.employeeId,
  });

  @override
  State<Shellingviewdata> createState() => _ShellingviewdataState();
}

class _ShellingviewdataState extends State<Shellingviewdata> {
  List<Map<String, dynamic>> tasks = [];
  bool isLoading = true;
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    fetchShellingReports();
  }

  Future<void> fetchShellingReports() async {
    setState(() => isLoading = true);

    final DateTime dateToSend = selectedDate ?? DateTime.now();

    final uri = Uri.https(
      'fictilecore.com',
      '/api/shelling-reports/ViewEmplyeeUpdates',
      {
        'tenantId': widget.tenantId.toString(),
        'employeeId': widget.employeeId.toString(),
        'date': DateFormat('yyyy-MM-dd').format(dateToSend),
      },
    );

    try {
      final response = await http.get(uri);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        final mapped = data.map<Map<String, dynamic>>((r) {
          return {
            "id": r["id"],
            "date": r["date"] ?? '',
            "lotMark": r["lotMark"] ?? '',
            "origin": r["origin"] ?? '',
            "sizeRange": r["sizeRange"] ?? '',
            "status": r["status"] ?? '',

            "wholes": r["wholes"] ?? 0,
            "wholesCent": (r["wholesCent"] ?? 0).toDouble(),

            "broken": r["broken"] ?? 0,
            "brokenCent": (r["brokenCent"] ?? 0).toDouble(),

            "rejection": r["rejection"] ?? 0,
            "rejectionCent": (r["rejectionCent"] ?? 0).toDouble(),

            "uncut": r["uncut"] ?? 0,
            "uncutCent": (r["uncutCent"] ?? 0).toDouble(),

            "partly": r["partly"] ?? 0,
            "partlyCent": (r["partlyCent"] ?? 0).toDouble(),

            "shell": r["shell"] ?? 0,

            "shellingLine": r["shellingLine"] ?? '',
            "uncutStatus": r["uncutStatus"] ?? '',
            "note": r["note"] ?? '',
          };
        }).toList();

        mapped.sort((a, b) {
          final da = DateTime.tryParse(a["date"]) ?? DateTime(1970);
          final db = DateTime.tryParse(b["date"]) ?? DateTime(1970);
          return db.compareTo(da);
        });

        setState(() {
          tasks = mapped;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> pickDate() async {
    DateTime now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
      await fetchShellingReports();
    }
  }

Widget valueRow(String label, dynamic value, double percent) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text("$value"),
        ),
        Expanded(
          flex: 3,
          child: Text("${percent.toStringAsFixed(2)} %"),
        ),
      ],
    ),
  );
}

Widget buildReportCard(Map<String, dynamic> t) {
  final date = t["date"].toString().isNotEmpty
      ? DateFormat('dd/MM/yyyy').format(DateTime.parse(t["date"]))
      : "N/A";

  return Card(
    elevation: 2,
    margin: const EdgeInsets.symmetric(vertical: 6),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// DATE + STATUS
          Row(
            children: [
              Expanded(
                child: Text(
                  date,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
              Text(
                t["status"],
                style: TextStyle(
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Text(
            "Lot: ${t["lotMark"]}",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),

          Text(
            "Origin: ${t["origin"]} | Size: ${t["sizeRange"]}",
            style: const TextStyle(fontSize: 13),
          ),

          const Divider(height: 18),

          valueRow("Wholes", t["wholes"], t["wholesCent"]),
          valueRow("Broken", t["broken"], t["brokenCent"]),
          valueRow("Rejection", t["rejection"], t["rejectionCent"]),
          valueRow("Uncut", t["uncut"], t["uncutCent"]),
          valueRow("Partly", t["partly"], t["partlyCent"]),

          const SizedBox(height: 6),

          Text(
            "Shell: ${t["shell"]}",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(child: Text("Line: ${t["shellingLine"]}")),
              Expanded(child: Text("Uncut Status: ${t["uncutStatus"]}")),
            ],
          ),

          if (t["note"].toString().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                "Note: ${t["note"]}",
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ]
        ],
      ),
    ),
  );
}


@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.grey.shade100,
    appBar: AppBar(
      title: const Text("Shelling Reports"),
      actions: [
        IconButton(
          icon: const Icon(Icons.date_range),
          onPressed: pickDate,
        ),
      ],
    ),
    body: Column(
      children: [

        /// DATE INDICATOR
        if (selectedDate != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            color: Colors.blue.shade50,
            child: Text(
              "Showing reports for ${DateFormat('dd MMM yyyy').format(selectedDate!)}",
              textAlign: TextAlign.center,
            ),
          ),

        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : tasks.isEmpty
                  ? const Center(child: Text("No reports found"))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        return buildReportCard(tasks[index]);
                      },
                    ),
        ),
      ],
    ),
  );
}
}