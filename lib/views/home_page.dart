import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      InkWell(
          onTap: () {},
          child: SizedBox(
              height: screenHeight / 5,
              width: screenWidth,
              child: const Align(
                alignment: Alignment.center,
                child: Text('STREAK ROUND'),
              ))),
      Padding(padding: EdgeInsets.only(bottom: screenHeight / 20)),
      InkWell(
          onTap: () {},
          child: SizedBox(
            height: screenHeight / 5,
            width: screenWidth,
            child: const Align(
              alignment: Alignment.center,
              child: Text('SPEED ROUND'),
            ),
          )),
    ]);
  }
}
