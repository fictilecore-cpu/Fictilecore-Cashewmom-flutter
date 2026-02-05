import 'package:flutter/material.dart';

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

class _WorkAssignPageState extends State<WorkAssignPage> {
  // -------------------------------
  // SAMPLE EMPLOYEES (API later)
  // -------------------------------
  final List<Map<String, dynamic>> employees = List.generate(
    50,
    (i) => {"id": i + 1, "name": "Employee ${i + 1}"},
  );

  final Map<int, TextEditingController> wholeCtrls = {};
  final Map<int, TextEditingController> brokenCtrls = {};

  @override
  void initState() {
    super.initState();
    for (var e in employees) {
      wholeCtrls[e["id"]] = TextEditingController();
      brokenCtrls[e["id"]] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (var c in wholeCtrls.values) {
      c.dispose();
    }
    for (var c in brokenCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  // -------------------------------
  // ASSIGN ACTION
  // -------------------------------
  void _assignWork(int employeeId) {
    final wholes = wholeCtrls[employeeId]!.text;
    final brokens = brokenCtrls[employeeId]!.text;

    if (wholes.isEmpty && brokens.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter quantities before assigning")),
      );
      return;
    }

    final payload = {
      "tenantId": widget.tenantId,
      "employeeId": employeeId,
      "date": widget.reportData["date"],
      "lot": widget.reportData["lotMark"],
      "wholesKg": wholes.isEmpty ? 0 : double.parse(wholes),
      "brokensKg": brokens.isEmpty ? 0 : double.parse(brokens),
    };

    debugPrint("ASSIGNED => $payload");

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Work assigned")));

    wholeCtrls[employeeId]!.clear();
    brokenCtrls[employeeId]!.clear();
  }

  // -------------------------------
  // UI
  // -------------------------------
  @override
  Widget build(BuildContext context) {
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

  // -------------------------------
  // LOT / DATE HEADER
  // -------------------------------
  Widget _contextHeader() {
    return Row(
      children: [
        _contextCard("Date", widget.reportData["date"]),
        const SizedBox(width: 12),
        _contextCard("Lot", widget.reportData["lotMark"]),
      ],
    );
  }

  Widget _contextCard(String label, dynamic value) {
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
              value?.toString() ?? "-",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------
  // EMPLOYEE TABLE (SCROLL SAFE)
  // -------------------------------
  Widget _employeeTable() {
    final horizontalCtrl = ScrollController();
    final verticalCtrl = ScrollController();

    return Container(
      margin: const EdgeInsets.only(top: 16), // ✅ space from header
      child: Scrollbar(
        controller: horizontalCtrl,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: horizontalCtrl,
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: 900,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _tableHeader(),
                const SizedBox(height: 8), // ✅ gap after header

                Container(
                  height: MediaQuery.of(context).size.height - 260,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Scrollbar(
                    controller: verticalCtrl,
                    thumbVisibility: true,
                    child: ListView.separated(
                      controller: verticalCtrl,
                      itemCount: employees.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: Colors.grey.shade300),
                      itemBuilder: (context, index) {
                        return _employeeRow(employees[index]);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade800,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        children: [
          _HeaderCell("Employee"),
          _HeaderCell("Wholes (Kg)"),
          _HeaderCell("Brokens (Kg)"),
          _HeaderCell("Action"),
        ],
      ),
    );
  }

  Widget _employeeRow(Map<String, dynamic> employee) {
    final id = employee["id"];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              employee["name"],
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),

          Expanded(child: _qtyInput(wholeCtrls[id]!)),

          Expanded(child: _qtyInput(brokenCtrls[id]!)),

          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _assignButton(id),
            ),
          ),
        ],
      ),
    );
  }

  Widget _assignButton(int employeeId) {
  return ElevatedButton.icon(
    onPressed: () => _assignWork(employeeId),
    icon: const Icon(Icons.check_circle_outline, size: 18),
    
    label: const Text("Assign"),
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.green.shade600,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10), // pill button
      ),
      elevation: 2,
    ),
  );
}


Widget _qtyInput(TextEditingController ctrl) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12), // ✅ left & right gap
    child: SizedBox(
      height: 40,
      child: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          hintText: "0.00",
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    ),
  );
}


}

// -------------------------------
// HEADER CELL
// -------------------------------
class _HeaderCell extends StatelessWidget {
  final String label;
  const _HeaderCell(this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 35), // ✅ left & right gap
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

