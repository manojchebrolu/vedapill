import 'dart:convert';

class MedicineModel {
  final String id;
  final String name;
  final String duration;
  final List<String> times;
  final String? description;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? completed;
  final String? type;

  MedicineModel({
    required this.id,
    required this.name,
    required this.duration,
    required this.times,
    this.description,
    this.startDate,
    this.endDate,
    this.type,
    required this.completed,
  });

  factory MedicineModel.fromJson(Map<String, dynamic> json) {
    // Decode times safely
    List<String> parsedTimes = [];
    if (json['times'] != null) {
      try {
        parsedTimes = List<String>.from(jsonDecode(json['times']));
      } catch (e) {
        parsedTimes = [];
      }
    }

    return MedicineModel(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      duration: json['duration'] ?? '',
      times: parsedTimes,
      type: json['type'],
      description: json['description'],
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'])
          : null,
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'])
          : null,
      completed: json['completed'],
    );
  }
}
