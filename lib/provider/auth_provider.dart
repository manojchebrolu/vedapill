import 'package:flutter/cupertino.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/shared_prefs.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  UserModel? get user => _user;

  Future<bool> login(String email, String password) async {
    final response = await AuthService.login(email, password);

    if (response != null) {
      final token = response["token"];
      final profile = response["profile"];  // ✅ use only profile

      await Prefs.saveToken(token);

      _user = UserModel(
        id: profile["user_id"].toString(),
        name: profile["name"],
        email: profile["email"],
        careTakerEmail: profile["caretakeremail"],
        bloodGroup: profile["blood"],
        age: profile["age"].toString(),
        phone: profile["phone"].toString(),
      );

      print(user?.name);
      notifyListeners();
      return true;
    }

    return false;
  }
  void logout() {
    _user = null;
    notifyListeners();
  }
  Future<void> getProfile()
  async {
     Future<UserModel?> user =AuthService.getUser();
     _user=await user;
     notifyListeners();

  }

}