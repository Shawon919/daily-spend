import 'package:flutter/material.dart';
import 'package:my_new_app/pages/History.dart';
import 'package:my_new_app/pages/Index.dart';
import 'package:my_new_app/pages/Withdrows.dart';
import 'package:shared_preferences/shared_preferences.dart';


class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: TextButton(onPressed: () async {
            SharedPreferences prev = await SharedPreferences.getInstance();
            await prev.setBool('is_logged', false);
            Navigator.pushNamed(context, '/signin');
          }, child: Text('logout')),
          bottom : TabBar(
            indicatorColor: Colors.white,
            
            tabs: [
             Tab(icon: Icon(Icons.home)),
             Tab(icon: Icon(Icons.history)),
             Tab(icon: Icon(Icons.atm)),
          ])
        ),
      
        body: Center(child: Container(
          child: TabBarView(children: [
            Index(),
            History(),
            Withdrows()
          ]),
        ),),
      ),
    );
  }
}
