import 'package:flutter/material.dart';

class SignupProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _item = [];

  void signup(
    String firstName,
    String lastName,
    String email,
    String mobile,
    String password,
  ) {
    Map<String, dynamic> items = {
      "first_name": firstName,
      "last_name": lastName,
      'email': email,
      'mobile': mobile,
      'password': password,
    };
    _item.add(items);
    notifyListeners();
  }

  List<Map<String, dynamic>> getitem() => _item;
}
