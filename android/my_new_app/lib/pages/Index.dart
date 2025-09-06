import 'package:flutter/material.dart';
import 'package:my_new_app/Database/Databse.dart';
import 'package:my_new_app/pages/api_handlers/ApiHandlers.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Index extends StatefulWidget {
  const Index({super.key});

  @override
  State<Index> createState() => _IndexState();
}

class _IndexState extends State<Index> {
  final TextEditingController _daysController = TextEditingController();
  final TextEditingController _moneyController = TextEditingController();

 

  @override
  void dispose() {
    _daysController.dispose();
    _moneyController.dispose();
    super.dispose();
  }

  Future<void> confirmation(BuildContext context) async {
    String daysText = _daysController.text.trim();
    String moneyText = _moneyController.text.trim();

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('id') ?? 0;

    if (daysText.isNotEmpty && moneyText.isNotEmpty) {
      int days = int.tryParse(daysText) ?? 0;
      double amount = double.tryParse(moneyText) ?? 0.0;

      final spend_amount = amount / days;
      int new_amount = 0;

      setState(() {
       final new_amount = spend_amount ?? 0;
      });

      bool success = await context.read<Apihandlers>().setmoney(
        userId,
        amount,
        days,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Task added successfully!"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to add task. Please try again."),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void showAlertdialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirm Task"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                confirmation(context);
                Navigator.pop(context);
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: _daysController,
                decoration: InputDecoration(
                  labelText: "Enter the days",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 25),
              TextField(
                controller: _moneyController,
                decoration: InputDecoration(
                  labelText: "Enter the money",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 25),
           
                
              
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: () {
                  if (_daysController.text.isNotEmpty &&
                      _moneyController.text.isNotEmpty) {
                    showAlertdialog(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please fill all fields"),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: const Text('Confirm'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
