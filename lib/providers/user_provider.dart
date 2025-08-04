import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  int? _userId;
  String? _email;
  String? _name;
  String? _role;

  int? get userId => _userId;
  String? get email => _email;
  String? get name => _name;
  String? get role => _role;

  void setUser({required int id, required String email, required String name, required String role}) {
    _userId = id;
    _email = email;
    _name = name;
    _role = role;
    notifyListeners();
  }

  void clearUser() {
    _userId = null;
    _email = null;
    _name = null;
    _role = null;
    notifyListeners();
  }
}
