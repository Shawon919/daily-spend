import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:my_new_app/Database/Databse.dart';
import 'package:my_new_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

final String baseUrl = "http://10.0.2.2:8000";

final Map<String, dynamic> _items = {};

class Apihandlers extends ChangeNotifier {
  void sendnotification(String otp, String channel_id, int id) async {
    final AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
          channel_id,
          "from app",
          priority: Priority.max,
          importance: Importance.high,
        );

    final NotificationDetails initialdetails = NotificationDetails(
      android: androidNotificationDetails,
    );

    await initialPlugin.show(
      id,
      "otp notification",
      "the otp is $otp",
      initialdetails,
      payload: 'instant_react',
    );
    notifyListeners();
  }

  Future<bool> registration(
    String firstName,
    String lastName,
    String email,
    String mobile,
    String password,
  ) async {
    final _items = {
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'mobile_no': mobile,
      'password': password,
    };
    String endPoint = '/registration/';
    final mainUrl = Uri.parse('${baseUrl}${endPoint}');

    try {
      final response = await http.post(
        mainUrl,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(_items),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print(data);

        int id = data['id'];
        String channel_id = data['channel_id'];
        String username = data['otp'];

        sendnotification(username, channel_id, id);

        DBHelper.instance.insertUser(id, username);
        notifyListeners();

        return true;
      } else {
        return false;
      }
    } catch (e) {
      print('Exception:${e}');
      return false;
    }
  }

  Future<bool> loginuser(String email, String password) async {
    final String endPoint = '/login/';
    final mainUrl = Uri.parse('${baseUrl}${endPoint}');
    final Map<String, dynamic> _item = {
      'user_email': email,
      'user_password': password,
    };
    try {
      final response = await http.post(
        mainUrl,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(_item),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Map<String, dynamic> data = jsonDecode(response.body);
        String? token = data['user_details']?['token'] ?? '';
        final SharedPreferences preps = await SharedPreferences.getInstance();
        await preps.setString('token', token ?? '');
        final SharedPreferences id = await SharedPreferences.getInstance();
        await id.setInt('id', data['user_details']['user_id']);
        print(id.getInt('id'));
        notifyListeners();

        return true;
      } else {
        return false;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<bool> checkotp(String email, String otp) async {
    final endPoint = 'otp_vari/';
    final mainUrl = await Uri.parse('${baseUrl}/${endPoint}');
    try {
      final response = await http.post(
        mainUrl,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"email": email, "otp": otp}),
      );
      notifyListeners();
      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  double? balance;
  List<Map<String, dynamic>> _task = [];

  List<Map<String, dynamic>> get_task() => _task;

  Future<List<Map<String, dynamic>>> set_task(int id) async {
    _task = await DBHelper.instance.gettask(id);
    notifyListeners();
    return _task;
  }

  Future<bool> setmoney(int userId, double amount, int days) async {
    if (userId != 0 && amount != 0 && days != 0) {
      balance = amount;
      final db = await DBHelper.instance.insertTask(userId, amount, days);
      notifyListeners();
      if (db != null) {
        return true;
      } else {
        return false;
      }
    }
    return false;
  }

  List<Map<String, dynamic>> _items = [];

  // ignore: non_constant_identifier_names
  List<Map<String, dynamic>> get_items() {
    return _items;
  }

  Future<void> get_users(user_id) async {
    final data = await DBHelper.instance.get_history(user_id);
    _items = data;
    notifyListeners();
  }

  Future<bool> moneyWithdrow(double amount) async {
    
      final SharedPreferences id = await SharedPreferences.getInstance();
      int? userId = id.getInt('id') ?? 0;
      print(userId);

      if (userId == 0) {
        return false;
      }

      // Get user's tasks
      final tasks = await DBHelper.instance.get_history(userId);

      // Check if user has any tasks
      if (tasks.isEmpty) {
        return false;
      }

      final success = tasks.first;
      final make = (success['moneyspend'] as num).toDouble();
      if (make < amount) {
        return true;
      }else{
        return false;
      }
    } 
  }

