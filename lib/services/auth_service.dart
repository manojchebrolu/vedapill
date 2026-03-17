import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:vedapill1/models/user_model.dart';
import '../provider/user_provider.dart';
import '../utils/shared_prefs.dart';

class AuthService {
  static Future<Map<String, dynamic>?> login(
      String email, String password) async {

    final res = await http.post(
      Uri.parse('http://10.0.2.2:3000/api/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (res.statusCode == 200) {
      print(jsonDecode(res.body));
      return jsonDecode(res.body);
    }

    return null;
  }

  static Future<bool> register(String name, String email, String password, String careTakerEmail, String phone, String age, String bloodGroup) async {
    print("hi");
    final res = await http.post(
      Uri.parse('http://10.0.2.2:3000/api/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'careTakerEmail': careTakerEmail,
        'phone': phone,
        'age': age,
        'bloodGroup': bloodGroup
      }), );
    if (res.statusCode == 200) {
      print("ok");


      return true;
    }
    return false;
  }
  static Future<UserModel?> getUser() async {
    final token = await Prefs.getToken();

    if (token == null) return null;


    final res = await http.get(
      Uri.parse('http://10.0.2.2:3000/api/getProfile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if(res.statusCode==200)
      {
        final data=jsonDecode(res.body);
        final user=UserModel(
          id: data['user_id'].toString(),
          name: data['name'],
          email: data['email'],
            careTakerEmail: data['careTakerEmail'],
            bloodGroup: data['bloodGroup'],
            age: data['age'].toString(),
            phone: data['phone'],
        );
        return user;
      }
    else
      {
        return null;
      }
  }
}
