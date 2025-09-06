import 'package:flutter/material.dart';
import 'package:my_new_app/Database/Databse.dart';
import 'package:my_new_app/pages/api_handlers/ApiHandlers.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class History extends StatefulWidget {
  const History({super.key});

  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  int? userId;

  Future<void> _loadData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    userId = prefs.getInt('id');
    if (userId != null) {
      await context.read<Apihandlers>().get_users(userId);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadData();
  }

  void _deleteItem(int id, int userid) async {
    bool success = await DBHelper.instance.delete_item(id, userid);
    if (success) {
      await context.read<Apihandlers>().get_users(userid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<Apihandlers>(
        builder: (ctx, provider, _) {
          final items = provider.get_items();
          if (items.isEmpty) {
            return const Center(child: Text("No history"));
          }
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final moneySpend = (item['moneyspend'] as num).toDouble();

                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.monetization_on),
                      title: Text('${item['amount']}'),
                      subtitle: Text(
                        'You can spend ${moneySpend.toStringAsFixed(2)}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () =>
                            _deleteItem(item['id'], item['user_id']),
                      ),
                    ),
                  );
                }),
              ),
            ),
          );
        },
      ),
    );
  }
}
