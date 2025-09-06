import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:my_new_app/Profile.dart';
import 'package:my_new_app/pages/api_handlers/ApiHandlers.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Otp extends StatefulWidget {
  final String? email;
  final String? number;
  const Otp({super.key, required this.email, required this.number});

  @override
  State<Otp> createState() => _OtpState();
}

class _OtpState extends State<Otp> {


  bool is_Varified = false;
  
  
  final List<TextEditingController> _controllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  void checkotp() async {
    String otp = _controllers.map((e) => e.text).join();
    if (otp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("please fill the otp fields"),
          backgroundColor: Colors.red,
        ),
      );
    } else {
      String email = widget.email ?? '';
      bool success = await context.read<Apihandlers>().checkotp(email, otp);
      if (success) {
        setState(() {
          is_Varified = true;
        });
        
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_verified', true);
        
        for (var controller in _controllers) {
          controller.clear();
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("OTP verified successfully!"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Invalid OTP, please try again."),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: is_Varified ? Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center,children: [
          Positioned(
            top:350,left: 0,right: 0,
            child: Lottie.asset("assets/lotties/Success.json",height: 300,width: 200),),
            SizedBox(height: 10,),
            Center(child: Text("Vatification Successfull",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),),
            SizedBox(height: 40,),
         ElevatedButton(onPressed: (){
          Navigator.push(context, MaterialPageRoute(builder: (context) => const Profile()));
         }, child: Text("continue",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold)),style: ElevatedButton.styleFrom(
        
          backgroundColor: Colors.blue
         ))
        ]),
      ): Stack(
        children: [
          Positioned(
            top: 150,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'OPT is sent to ${widget.number} '
                  '',
                ),
                Text('${widget.email}'),
              ],
            ),
          ),
          Positioned(
            top: 250,
            right: 0,
            left: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
              ...List.generate(6, (index) {
                  return SizedBox(
                    height: 45,
                   width: 45,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5),
                      child: TextField(
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                        ),

                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(1),
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        onChanged: (value) {
                          if (value.isNotEmpty && index < 5) {
                            FocusScope.of(
                              context,
                            ).requestFocus(_focusNodes[index + 1]);
                          } else if (value.isEmpty && index > 0) {
                            FocusScope.of(
                              context,
                            ).requestFocus(_focusNodes[index - 1]);
                          }
                        },
                      ),
                    ),
                  );
                }) 
              ],
            ),
          ),
          Positioned(
            top: 350,
            right: 0,
            left: 0,
            child: ElevatedButton(
              onPressed: () {
                checkotp();
              },
              child: Text("submit"),
            ),
          ),
        ],
      ),
    );
  }
}
