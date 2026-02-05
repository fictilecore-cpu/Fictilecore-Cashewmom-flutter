import 'package:flutter/material.dart';

class UpdateWorkSheet extends StatefulWidget {
  final Map<String, dynamic> work;

  const UpdateWorkSheet({
    super.key,
    required this.work,
  });

  @override
  State<UpdateWorkSheet> createState() => _UpdateWorkSheetState();
}

class _UpdateWorkSheetState extends State<UpdateWorkSheet> {
  static const List<String> gradeOptions = [
    "W 180", "W 210", "W 240", "W320", "W450",
    "SW240", "SW320", "SW450",
    "LBW240", "LBW320",
    "DW", "SSW",
    "WB", "WS", "SB", "SS", "LP", "SP",
    "SW2", "SW3", "DW2", "DW3", "DWT1", "DWT2",
    "TPW", "TPW2",
    "SL", "SK1", "SK2", "SK3", "NW",
    "SPS", "SSP", "PKP",
    "MP", "BB Volua", "Nhiem Det", "BB",
    "MK", "PK", "KUI", "DP", "SHELL",
    "KTP", "CP",
    "REJECTION",
  ];

  final List<_EntryRow> entries = [];

  @override
  void initState() {
    super.initState();
    _addEntry();
  }

  void _addEntry() {
    setState(() {
      entries.add(_EntryRow());
    });
  }

  void _removeEntry(int index) {
    setState(() {
      entries.removeAt(index);
    });
  }

  void _submit() {
    final payload = entries.map((e) {
      return {
        "grade": e.selectedGrade,
        "quantity": double.tryParse(e.qtyCtrl.text) ?? 0,
      };
    }).toList();

    debugPrint("SUBMIT PAYLOAD =>");
    debugPrint(payload.toString());

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Update Work",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: ListView.builder(
              itemCount: entries.length,
              itemBuilder: (context, index) {
                return _entryCard(index);
              },
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              TextButton.icon(
                icon: const Icon(Icons.add),
                label: const Text("Add Entry"),
                onPressed: _addEntry,
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal.shade700,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text("Submit"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _entryCard(int index) {
    final e = entries[index];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: e.qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Quantity (Kg)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: e.selectedGrade,
              items: gradeOptions
                  .map(
                    (g) => DropdownMenuItem(
                      value: g,
                      child: Text(g),
                    ),
                  )
                  .toList(),
              onChanged: (v) => e.selectedGrade = v,
              decoration: const InputDecoration(
                labelText: "Grade",
                border: OutlineInputBorder(),
              ),
            ),
            if (entries.length > 1)
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _removeEntry(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EntryRow {
  final TextEditingController qtyCtrl = TextEditingController();
  String? selectedGrade;
}
