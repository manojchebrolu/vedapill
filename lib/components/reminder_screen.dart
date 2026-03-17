import 'package:flutter/material.dart';
import 'package:vedapill1/models/medicine_model.dart';
import 'package:vedapill1/services/medicine_service.dart';
import 'package:vedapill1/services/alarm_service.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() =>
      _ReminderScreenState();
}

class _ReminderScreenState
    extends State<ReminderScreen> {

  List<MedicineModel> reminders = [];
  final MedicineService medicineService =
  MedicineService();

  @override
  void initState() {
    super.initState();
    loadReminders();
  }

  Future<void> loadReminders() async {
    final result =
    await medicineService.getRemainder();

    await AlarmService.cancelAll();

    for (var med in result) {
      await AlarmService.scheduleMedicine(
        medicineId: int.parse(med.id),
        name: med.name,
        description: med.description.toString(),
        times: med.times,
      );
    }

    setState(() {
      reminders = result;
    });
  }

  Future<void> updateStatus(
      String id, String status) async {

    await medicineService.updateStatus(id, status);

    final med =
    reminders.firstWhere((e) => e.id == id);

    await AlarmService.cancelMedicine(
        int.parse(med.id), med.times.length);

    setState(() {
      reminders
          .removeWhere((e) => e.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: reminders.isEmpty
          ? const Center(
        child: Text(
          "No reminders for today",
          style: TextStyle(fontSize: 16),
        ),
      )
          : ListView.builder(
        padding:
        const EdgeInsets.all(16),
        itemCount: reminders.length,
        itemBuilder:
            (context, index) {
          final r = reminders[index];
          final isTaken =
              r.completed == 1;

          return Card(
            elevation: 4,
            margin:
            const EdgeInsets.only(
                bottom: 16),
            shape:
            RoundedRectangleBorder(
              borderRadius:
              BorderRadius.circular(
                  16),
            ),
            child: Padding(
              padding:
              const EdgeInsets.all(
                  16),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment
                    .start,
                children: [
                  Row(
                    children: [
                      const Icon(
                          Icons
                              .medication),
                      const SizedBox(
                          width: 10),
                      Expanded(
                        child: Text(
                          r.name,
                          style:
                          const TextStyle(
                            fontSize:
                            18,
                            fontWeight:
                            FontWeight
                                .bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                      height: 12),
                  Text(
                      "Time: ${r.times.join(", ")}"),
                  const SizedBox(
                      height: 16),
                  Row(
                    children: [
                      Expanded(
                        child:
                        ElevatedButton(
                          onPressed:
                              () =>
                              updateStatus(
                                  r.id,
                                  "taken"),
                          child:
                          const Text(
                              "Taken"),
                        ),
                      ),
                      const SizedBox(
                          width: 12),
                      Expanded(
                        child:
                        OutlinedButton(
                          onPressed:
                              () =>
                              updateStatus(
                                  r.id,
                                  "ignored"),
                          child:
                          const Text(
                              "Ignored"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}