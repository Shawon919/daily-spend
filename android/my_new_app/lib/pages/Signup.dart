import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_new_app/Database/Databse.dart';
import 'package:my_new_app/main.dart';
import 'package:my_new_app/pages/OTP.dart';
import 'package:my_new_app/pages/api_handlers/ApiHandlers.dart';
import 'package:provider/provider.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

TextEditingController _firstnameController = TextEditingController();
TextEditingController _lastnameController = TextEditingController();
TextEditingController _emailController = TextEditingController();
TextEditingController _mobileController = TextEditingController();
TextEditingController _passwordController = TextEditingController();



class _SignupState extends State<Signup> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "SIGNUP NOW",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 30),
              TextField(
                controller: _firstnameController,
                decoration: InputDecoration(
                  hint: Text('Firstname'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.lightBlue),
                  ),
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: _lastnameController,
                decoration: InputDecoration(
                  hint: Text('Lastname'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.lightBlue),
                  ),
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  hint: Text("Email"),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.lightBlue),
                  ),
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: _mobileController,
                decoration: InputDecoration(
                  hint: Text('Mobile'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.lightBlue),
                  ),
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: _passwordController,
                decoration: InputDecoration(
                  hint: Text('Password'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.lightBlue),
                  ),
                ),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  String firstName = _firstnameController.text.trim();
                  String lastName = _lastnameController.text.trim();
                  String email = _emailController.text.trim();
                  String mobile = _mobileController.text.trim();
                  String password = _passwordController.text.trim();

                  bool success = await context.read<Apihandlers>().registration(
                    firstName,
                    lastName,
                    email,
                    mobile,
                    password,
                  );
                  if (success) {
                    String firstside = _mobileController.text.substring(1, 5);
                    String lastside = _mobileController.text.substring(6, 10);
                    String number = firstside + '***' + lastside;
                    email = _emailController.text.trim();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Otp(email: email, number: number),
                      ),
                    );
                    _firstnameController.clear();
                    _lastnameController.clear();
                    _emailController.clear();
                    _mobileController.clear();
                    _passwordController.clear();
                    
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Registration failed!')),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  minimumSize: Size(50, 50),
                ),
                child: Text("SIGNUP"),
              ),
              SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("already have an account?"),
                  TextButton(
                    onPressed: () {
                      context.go('/otp/djfhlsk');
                    },
                    child: Text('login'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
