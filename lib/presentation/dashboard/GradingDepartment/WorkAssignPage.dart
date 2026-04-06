import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class WorkAssignPage extends StatefulWidget {
  final int tenantId;
  final Map<String, dynamic> reportData;

  const WorkAssignPage({
    super.key,
    required this.tenantId,
    required this.reportData,
  });

  @override
  State<WorkAssignPage> createState() => _WorkAssignPageState();
}

// ------------------------------------------------------------
// MODEL
// ------------------------------------------------------------
class EmployeeAssignment {
  final int id;
  final String name;

  bool assigned;
  int? assignmentId;

  final TextEditingController wholesCtrl;
  final TextEditingController brokenCtrl;

  EmployeeAssignment({
    required this.id,
    required this.name,
    this.assigned = false,
    this.assignmentId,
    double? wholes,
    double? brokens,
  }) : wholesCtrl = TextEditingController(text: wholes?.toString() ?? ''),
       brokenCtrl = TextEditingController(text: brokens?.toString() ?? '');
}

// ------------------------------------------------------------
// STATE
// ------------------------------------------------------------
class _WorkAssignPageState extends State<WorkAssignPage> {
  List<EmployeeAssignment> employees = [];
  bool loading = true;

  late final String lotMark;
  late final String date;
  late final String sizeRange;
  late final String origin;

  @override
  void initState() {
    super.initState();

    lotMark = widget.reportData["lotMark"]?.toString() ?? "";
    date = widget.reportData["date"]?.toString() ?? "";
    sizeRange = widget.reportData["sizeRange"]?.toString() ?? "";
    origin = widget.reportData["origin"]?.toString() ?? "";

    if (lotMark.isEmpty) {
      setState(() {
        loading = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Lot number is missing")),
        );
      });
      return;
    }

    _loadEmployees();
  }

  @override
  void dispose() {
    for (final e in employees) {
      e.wholesCtrl.dispose();
      e.brokenCtrl.dispose();
    }
    super.dispose();
  }

  // ------------------------------------------------------------
  // LOAD EMPLOYEES + ASSIGNMENT STATUS
  // ------------------------------------------------------------
  Future<void> _loadEmployees() async {
    final tenantId = widget.tenantId;
    final encodedSizeRange = Uri.encodeComponent(sizeRange);

    final empRes = await http.get(
      Uri.parse(
        "https://fictilecore.com/api/employees/tenant/$tenantId/role/grading_staff",
      ),
    );

    final List empList = jsonDecode(empRes.body);
    final List<EmployeeAssignment> temp = [];

    for (final e in empList) {
      final int employeeId = e["id"] as int;
      final String employeeName = e["name"]?.toString() ?? "Unnamed";

      final statusRes = await http.get(
        Uri.parse(
          "https://fictilecore.com/api/grading/assignment/status/"
          "tenant/$tenantId/lotMark/$lotMark/sizeRange/$encodedSizeRange/employee/$employeeId",
        ),
      );

      final statusJson = jsonDecode(statusRes.body);

      if (statusJson["assigned"] == true &&
          statusJson["data"] != null &&
          statusJson["data"].isNotEmpty) {
        final data = statusJson["data"][0];

        temp.add(
          EmployeeAssignment(
            id: employeeId,
            name: employeeName,
            assigned: true,
            assignmentId: data["id"],
            wholes: (data["wholesQty"] ?? 0).toDouble(),
            brokens: (data["brokenQty"] ?? 0).toDouble(),
          ),
        );
      } else {
        temp.add(EmployeeAssignment(id: employeeId, name: employeeName));
      }
    }

    setState(() {
      employees = temp;
      loading = false;
    });
  }

  // ------------------------------------------------------------
  // ASSIGN / RE-ASSIGN
  // ------------------------------------------------------------
  Future<void> _submit(EmployeeAssignment emp) async {
    final wholes = double.tryParse(emp.wholesCtrl.text) ?? 0;
    final brokens = double.tryParse(emp.brokenCtrl.text) ?? 0;

    if (wholes == 0 && brokens == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter quantities")),
      );
      return;
    }

    try {
      http.Response res;

      if (emp.assigned) {
        res = await http.patch(
          Uri.parse(
            "https://fictilecore.com/api/grading/assignment/${emp.assignmentId}",
          ),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "wholesQty": wholes,
            "brokenQty": brokens,
          }),
        );
      } else {
        res = await http.post(
          Uri.parse(
            "https://fictilecore.com/api/grading/assignment/"
            "tenant/${widget.tenantId}/employee/${emp.id}",
          ),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "date": date,
            "lotMark": lotMark,
            "sizeRange": sizeRange,
            "wholesQty": wholes,
            "brokenQty": brokens,
            "origin": origin,
          }),
        );
      }

      if (res.statusCode != 200 && res.statusCode != 201) {
        throw Exception("Server rejected the request");
      }

      emp.assigned = true;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            emp.assigned ? "Re-assigned successfully" : "Assigned successfully",
          ),
        ),
      );

      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed: ${e.toString()}")),
      );
    }
  }

  // ------------------------------------------------------------
  // UI
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Work Assignment"),
        backgroundColor: Colors.teal.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _contextHeader(),
            const SizedBox(height: 12),
            Expanded(child: _employeeTable()),
          ],
        ),
      ),
    );
  }

  Widget _contextHeader() {
    return Row(
      children: [
        _contextCard("Date", date),
        const SizedBox(width: 12),
        _contextCard("Lot", lotMark),
      ],
    );
  }

  Widget _contextCard(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value.isEmpty ? "-" : value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _employeeTable() {
    return ListView.separated(
      itemCount: employees.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _employeeCard(employees[index]);
      },
    );
  }

  Widget _employeeCard(EmployeeAssignment emp) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            emp.name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),

          Text(
            "Wholes (Kg)",
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          _qtyInput(emp.wholesCtrl),

          const SizedBox(height: 8),

          Text(
            "Brokens (Kg)",
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          _qtyInput(emp.brokenCtrl),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _submit(emp),
              style: ElevatedButton.styleFrom(
                backgroundColor: emp.assigned ? Colors.orange : Colors.green,
              ),
              child: Text(emp.assigned ? "Re-Assign" : "Assign"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyInput(TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SizedBox(
        height: 40,
        child: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: "0.00",
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    );
  }
}
