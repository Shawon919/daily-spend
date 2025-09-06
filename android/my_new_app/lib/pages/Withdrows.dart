import 'package:flutter/material.dart';
import 'package:my_new_app/Database/Databse.dart';
import 'package:my_new_app/pages/api_handlers/ApiHandlers.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Withdrows extends StatefulWidget {
  const Withdrows({super.key});

  @override
  State<Withdrows> createState() => _WithdrowsState();
}

class _WithdrowsState extends State<Withdrows> {
  final TextEditingController _numberController = TextEditingController();

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  Future<void> _handleWithdraw(BuildContext context) async {
    if (_numberController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter an amount")),
      );
      return;
    }

    double? number;
    try {
      number = double.parse(_numberController.text.trim());
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid number")),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('id');
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    // Step 1: check daily limit
    final exceedsDaily = await context.read<Apihandlers>().moneyWithdrow(number);
    if (exceedsDaily) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Amount exceeds daily spending"),
          content: const Text("Do you still want to proceed?"),
          actions: [
            ElevatedButton(
              onPressed: () async {
                try {
                  final newBalance = await DBHelper.instance.withdrawMoney(
                    userId,
                    number!,
                  );
                  // refresh provider so UI updates
                  await context.read<Apihandlers>().get_users(userId);

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Withdrawal successful. New balance: $newBalance"),
                      backgroundColor: Colors.green,
                    ),
                  );
                } catch (e) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Error: $e")),
                  );
                }
              },
              child: const Text("Confirm"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
          ],
        ),
      );
    } else {
      try {
        final newBalance = await DBHelper.instance.withdrawMoney(userId, number);
        await context.read<Apihandlers>().get_users(userId);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Withdrawal successful. New balance: $newBalance"),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _numberController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Enter amount",
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _handleWithdraw(context),
              child: const Text("Submit"),
            ),
          ],
        ),
      ),
    );
  }
}
