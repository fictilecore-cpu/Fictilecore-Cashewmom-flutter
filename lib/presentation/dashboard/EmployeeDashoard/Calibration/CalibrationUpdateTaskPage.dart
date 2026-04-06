import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class UpdateTasksPage extends StatefulWidget {
  final List<Map<String, dynamic>> tasksList;
  final ValueChanged<List<Map<String, dynamic>>> onTasksUpdated;

  const UpdateTasksPage({
    super.key,
    required this.tasksList,
    required this.onTasksUpdated,
  });

  @override
  State<UpdateTasksPage> createState() => _UpdateTasksPageState();
}

class _UpdateTasksPageState extends State<UpdateTasksPage> {
  final _formKey = GlobalKey<FormState>();

  final lotController = TextEditingController();
  final originController = TextEditingController();
  final sizeController = TextEditingController();
  final productionQtyController = TextEditingController();
  final totalBagsController = TextEditingController();
  final perBagWeightController = TextEditingController();
  final countPerKgController = TextEditingController();
  final noteController = TextEditingController();

  DateTime selectedDate = DateTime.now();

  InputDecoration fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.blue, width: 2),
      ),
    );
  }

  double? parseDouble(String text) {
    if (text.isEmpty) return null;
    return double.tryParse(text);
  }

  int? parseInt(String text) {
    if (text.isEmpty) return null;
    return int.tryParse(text);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  "Production Entry",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Date: ${DateFormat('yyyy-MM-dd').format(selectedDate)}",
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),

                const SizedBox(height: 20),

                /// LOT
                TextFormField(
                  controller: lotController,
                  decoration: fieldDecoration("Lot", Icons.inventory),
                  validator: (v) => v!.isEmpty ? "Enter Lot" : null,
                ),

                const SizedBox(height: 16),

                /// ORIGIN
                TextFormField(
                  controller: originController,
                  decoration: fieldDecoration("Origin", Icons.location_on),
                  validator: (v) => v!.isEmpty ? "Enter Origin" : null,
                ),

                const SizedBox(height: 16),

                /// SIZE (OPTIONAL)
                TextFormField(
                  controller: sizeController,
                  decoration: fieldDecoration("Size (Optional)", Icons.straighten),
                ),

                const SizedBox(height: 16),

                /// PRODUCTION QTY
                TextFormField(
                  controller: productionQtyController,
                  keyboardType: TextInputType.number,
                  decoration: fieldDecoration(
                      "Production Qty", Icons.precision_manufacturing),
                  validator: (v) => v!.isEmpty ? "Enter Production Qty" : null,
                ),

                const SizedBox(height: 16),

                /// TOTAL BAGS + BAG WEIGHT
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: totalBagsController,
                        keyboardType: TextInputType.number,
                        decoration:
                            fieldDecoration("Total Bags (Optional)", Icons.all_inbox),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: perBagWeightController,
                        keyboardType: TextInputType.number,
                        decoration: fieldDecoration(
                            "Bag Weight (Optional)", Icons.scale),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                /// COUNT PER KG
                TextFormField(
                  controller: countPerKgController,
                  keyboardType: TextInputType.number,
                  decoration:
                      fieldDecoration("Count / Kg (Optional)", Icons.calculate),
                ),

                const SizedBox(height: 16),

                /// NOTE / COMMENT
                TextFormField(
                  controller: noteController,
                  maxLines: 3,
                  decoration: fieldDecoration("Note / Comment (Optional)", Icons.comment),
                ),

                const SizedBox(height: 24),

                /// ADD BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text(
                      "Add Task",
                      style: TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        final task = {
                          "date": DateFormat('yyyy-MM-dd').format(selectedDate),
                          "lot": lotController.text,
                          "origin": originController.text,
                          "size": sizeController.text.isEmpty ? null : sizeController.text,
                          "productionQty": double.parse(productionQtyController.text),
                          "totalBags": parseInt(totalBagsController.text),
                          "perBagWeight": parseDouble(perBagWeightController.text),
                          "countPerKg": parseDouble(countPerKgController.text),
                          "note": noteController.text.isEmpty ? null : noteController.text,
                        };

                        widget.tasksList.add(task);
                        widget.onTasksUpdated(widget.tasksList);

                        lotController.clear();
                        originController.clear();
                        sizeController.clear();
                        productionQtyController.clear();
                        totalBagsController.clear();
                        perBagWeightController.clear();
                        countPerKgController.clear();
                        noteController.clear();

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Task Added")),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}