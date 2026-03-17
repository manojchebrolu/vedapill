class MedicineSuggestion {
  final String disease;
  final String description;
  final List<String> medicines;
  final List<String> precautions;
  final List<String> diet;

  MedicineSuggestion({
    required this.disease,
    required this.description,
    required this.medicines,
    required this.precautions,
    required this.diet,
  });

  factory MedicineSuggestion.fromJson(Map<String, dynamic> json) {
    return MedicineSuggestion(
      disease: json['disease'] ?? '',
      description: json['description'] ?? '',
      medicines: List<String>.from(json['medication'] ?? []),
      precautions: List<String>.from(json['precautions'] ?? []),
      diet: List<String>.from(json['diet'] ?? []),
    );
  }
}
