import 'package:flutter/material.dart';
import 'package:my_new_app/pages/Signin.dart';
import 'package:my_new_app/pages/Signup.dart';

List orderpages = [
  {'image': 'assets/images/intro1.jpg', 'title': 'welcome to socialpage'},
  {'image': 'assets/images/intro2.jpg', 'title': 'connect to the people'},
  {'image': 'assets/images/intro3.webp', 'title': 'set to go'},
];

PageController pageController = PageController();
int currentvalue = 0;

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 70,
        actions: [
          Padding(
            padding: EdgeInsets.only(top: 20),
            child: TextButton(onPressed: () {}, child: Text('skip')),
          ),
        ],
      ),

      body: Stack(
        children: [
          PageView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: orderpages.length,
            controller: pageController,
            onPageChanged: (int value) {
              setState(() {
                currentvalue = value;
              });
            },
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(top: 30),
                child: Stack(
                  children: [
                    Container(
                      height: 400,
                      child: Image.asset(
                        orderpages[index]['image'],
                        fit: BoxFit.fill,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          SizedBox(height: 30),
          (currentvalue == orderpages.length - 1)
              ? Positioned(
                  top: 540,
                  left: 0,
                  right: 0,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => Signup()));
                    },
                    child: Text('continue'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(100, 30),
                      backgroundColor: Colors.blue,
                    ),
                  ),
                )
              : Positioned(
                top: 540,
                left: 0,
                right: 0,
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List<Widget>.generate(orderpages.length, (index) {
                      return AnimatedContainer(
                        duration: Duration(microseconds: 200),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                           color: (currentvalue == index) ? Colors.red : Colors.grey,
                        ),
                        height: 10,
                        width: (index == currentvalue) ? 15 : 10,
                       
                      );
                    }),
                  ),
              ),
        ],
      ),
    );
  }
}
