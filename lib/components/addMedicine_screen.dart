import 'package:flutter/material.dart';
import 'package:vedapill1/services/medicine_service.dart';
import '../services/api_service.dart';

class PredictionScreen extends StatefulWidget {
  const PredictionScreen({super.key});

  @override
  State<PredictionScreen> createState() => _PredictionScreenState();
}

class _PredictionScreenState extends State<PredictionScreen> {
  final nameController = TextEditingController();
  final durationController = TextEditingController();
  final countController = TextEditingController();
  final descriptionController = TextEditingController();
  MedicineService medicineService =MedicineService();


  String intake = "pre";
  List<TimeOfDay> times = [const TimeOfDay(hour: 8, minute: 0)];

  String _formatTimeOfDay(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return "$h:$m";
  }

  Future<void> _pickTime(int index) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: times[index],
    );
    if (picked != null) {
      setState(() => times[index] = picked);
    }
  }

  void _addTime() {
    setState(() => times.add(const TimeOfDay(hour: 8, minute: 0)));
  }

  void _removeTime(int index) {
    if (times.length <= 1) return;
    setState(() => times.removeAt(index));
  }

  void addMedicine() async {
    final payload = {
      'name': nameController.text,
      'duration': durationController.text,
      'times': times.map(_formatTimeOfDay).toList(),
      'type': intake,
      'description': descriptionController.text,
    };
    bool check=await medicineService.addMedicine(payload);


    if (check) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Medicine Added Successfully")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed: ")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Medicine"),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _inputField(
                  controller: nameController,
                  label: "Medicine Name",
                  icon: Icons.medication,
                ),
                _inputField(
                  controller: durationController,
                  label: "Duration (Days)",
                  icon: Icons.calendar_today,
                  type: TextInputType.number,
                ),


                const SizedBox(height: 16),
                const Text("Intake Time", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: intake,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.restaurant),
                  ),
                  items: const [
                    DropdownMenuItem(value: "pre", child: Text("Before Food")),
                    DropdownMenuItem(value: "post", child: Text("After Food")),
                  ],
                  onChanged: (v) => setState(() => intake = v!),
                ),

                const SizedBox(height: 16),
                const Text("Reminder Times", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),

                ...List.generate(times.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.access_time),
                            label: Text(_formatTimeOfDay(times[i])),
                            onPressed: () => _pickTime(i),
                          ),
                        ),
                        if (times.length > 1)
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeTime(i),
                          ),
                      ],
                    ),
                  );
                }),

                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _addTime,
                    icon: const Icon(Icons.add),
                    label: const Text("Add Another Time"),
                  ),
                ),

                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: "Notes / Description",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.notes),
                  ),
                ),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text("Add Medicine"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: addMedicine,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: Icon(icon),
        ),
      ),
    );
  }
}
