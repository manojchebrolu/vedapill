import 'package:flutter/material.dart';
import '../services/medicine_service.dart';
import '../models/medicine_model.dart';

class MedicineListScreen extends StatefulWidget {
  const MedicineListScreen({super.key});

  @override
  State<MedicineListScreen> createState() => _MedicineListScreenState();
}

class _MedicineListScreenState extends State<MedicineListScreen> {
  final MedicineService medicineService = MedicineService();
  List<MedicineModel> activeMeds = [];
  List<MedicineModel> completedMeds = [];

  @override
  void initState() {
    super.initState();
    loadMedicines();
  }

  Future<void> loadMedicines() async {
    activeMeds = await medicineService.activeMedicine();
    completedMeds = await medicineService.completedMedicine();
    setState(() {});
  }

  Widget sectionTitle(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget medicineCard(MedicineModel m, Color accentColor) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: accentColor, width: 6),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Medicine name
              Row(
                children: [
                  Icon(Icons.medication, color: accentColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      m.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              if (m.description != null && m.description!.isNotEmpty)
                Text("📝 Notes: ${m.description}"),

              Text("📆 Duration: ${m.duration} days"),

              if (m.times.isNotEmpty)
                Text("⏰ Times: ${m.times.join(', ')}"),

              Text(
                "🍽 Intake: ${m.type == 'pre' ? 'Before food' : 'After food'}",
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Medicines"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Active Medicines
          sectionTitle("Active Medicines", Icons.access_time, Colors.blue),
          activeMeds.isEmpty
              ? const Text("No active medicines")
              : Column(
            children: activeMeds
                .map((m) => medicineCard(m, Colors.blue))
                .toList(),
          ),

          const SizedBox(height: 20),

          // Completed Medicines
          sectionTitle(
              "Completed Medicines", Icons.check_circle, Colors.green),
          completedMeds.isEmpty
              ? const Text("No completed medicines")
              : Column(
            children: completedMeds
                .map((m) => medicineCard(m, Colors.green))
                .toList(),
          ),
        ],
      ),
    );
  }
}
