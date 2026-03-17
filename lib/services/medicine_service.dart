import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:vedapill1/models/result_model.dart';

import '../models/medicine_model.dart';
import '../utils/shared_prefs.dart';

class MedicineService
{
  Future<bool> addMedicine(payload)
  async {
    final String? token = await Prefs.getToken();
    print("Token:");
    print(token);
    final res=await http.post(
      Uri.parse("http://10.0.2.2:3000/api/add_medicines"),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(payload),
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      return true;
    } else {
      return false;
    }

  }
  Future<List<MedicineModel>> activeMedicine()
  async {
    List<MedicineModel> activeMeds = [];
    final String? token = await Prefs.getToken();
    print("hi");
    print("Token:");
    print(token);
    final res=await http.get(
      Uri.parse("http://10.0.2.2:3000/api/active_medicines"),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      print(res.body);
      final data = jsonDecode(res.body) as List;
      activeMeds = data.map((m) => MedicineModel.fromJson(m)).toList();
      return activeMeds;
    } else {
      return activeMeds;
    }

  }
  Future<List<MedicineModel>> completedMedicine()
  async {
    final String? token = await Prefs.getToken();
    List<MedicineModel> activeMeds = [];
    final res=await http.get(
      Uri.parse("http://10.0.2.2:3000/api/completed_medicines"),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      final data = jsonDecode(res.body) as List;
      activeMeds = data.map((m) => MedicineModel.fromJson(m)).toList();
      return activeMeds;
    } else {
      return activeMeds;
    }
  }

  Future<MedicineSuggestion> predictMedicine(String s1, String s2, String s3) async {
    final String? token = await Prefs.getToken();

    try {
      final res = await http.post(
        Uri.parse("http://10.0.2.2:3000/api/predict_medicine"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "symptom1": s1,
          "symptom2": s2,
          "symptom3": s3,
        }),
      );

      if (res.statusCode == 200) {
        print("RAW RESPONSE:");
        print(res.body);

        final decoded = jsonDecode(res.body);
        print("DECODED TYPE: ${decoded.runtimeType}");
        String str=decoded["description"];
        print("iiii"+str);

        return MedicineSuggestion.fromJson(decoded);
      } else {
        print("wrong");
        return MedicineSuggestion(
          disease: "Server error",
          description: "error",
          medicines: [],
            precautions: [],
            diet: [],

        );
      }

    } catch (e) {
      print(" -ERROR: $e");
      return   MedicineSuggestion(
        disease: "Server error",
        description: "error",
        medicines: [],
        precautions: [],
        diet: [],

      );
    }
  }


  bool getTodayDetails()
  {
 return true;
  }

  Future<List<MedicineModel>> getRemainder()
  async {
    try{
      final String? token = await Prefs.getToken();
      List<MedicineModel> activeMeds = [];
      final res=await http.get(
        Uri.parse("http://10.0.2.2:3000/api/getRemainder"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        print("hi");
        final data = jsonDecode(res.body) as List;
        activeMeds = data.map((m) => MedicineModel.fromJson(m)).toList();
        return activeMeds;
      } else {

        return activeMeds;
      }

    }
    catch(e)
    {
      print("Error "+e.toString());
      return [];

    }
  }
  Future<void> updateStatus(String id, String status)
  async {
    final String? token = await Prefs.getToken();
    print("Token:");
    print(token);
    final res=await http.post(
      Uri.parse("http://10.0.2.2:3000/api/updateStatus"),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        "id":id
      }),
    );
    if(res.statusCode==200)
      {
        print("Success");
      }
    else
      {
        print("Failed");
      }


  }

}
