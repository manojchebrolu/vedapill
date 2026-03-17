class UserModel {
  final String id;
  final String name;
  final String email;

  final String? careTakerEmail;
  final String? bloodGroup;
  final String? age;
  final String? phone;

  UserModel({required this.id, required this.name, required this.email  ,required this.careTakerEmail ,required this.bloodGroup ,required this.age ,required this.phone});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'],
      name: json['name'],
      email: json['email'],

      careTakerEmail: json['careTakerEmail'],
      bloodGroup: json['bloodGroup'],
      age: json['age'],
      phone: json['phone'],
    );
  }
}
