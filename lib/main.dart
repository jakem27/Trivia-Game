import 'dart:io';

import 'package:final_project/helpers/question_retriever.dart';
import 'package:final_project/models/drawing.dart';
import 'package:final_project/models/quiz_question.dart';
import 'package:final_project/providers/score_provider.dart';
import 'package:final_project/views/profile_page.dart';
import 'package:final_project/models/profile_picture.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:final_project/providers/drawing_provider.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  const drawAreaWidth = 400.0;
  const drawAreaHeight = 400.0;
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ScoreProvider()),
      ChangeNotifierProvider(
          create: (_) =>
              DrawingProvider(width: drawAreaWidth, height: drawAreaHeight)),
    ],
    child: MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  Future<File?>? _profileImageFuture;

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  void _loadProfileImage() async {
    setState(() {
      _profileImageFuture = _getProfileImage();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scoreProvider = Provider.of<ScoreProvider>(context, listen: false);
    _loadProfileImage();
    return Scaffold(
      appBar: AppBar(
        title: Center(
          child: Padding(
            padding: EdgeInsets.only(top: 50, bottom: 30),
            child: Text(
              'Trivia App',
              textAlign: TextAlign.center,
              style: GoogleFonts.pressStart2p(
                  textStyle: TextStyle(color: Colors.purple, fontSize: 25)),
            ),
          ),
        ),
      ),
      body: Column(
        children: <Widget>[
          Padding(padding: EdgeInsets.only(top: 100)),
          IconButton(
            onPressed: () async {
              scoreProvider.updateSpeedHighscore(newScore: 10);
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfilePage(
                    width: 400,
                    height: 400,
                  ),
                ),
              );
              if (result == true) {
                debugPrint('Result is true');
                _loadProfileImage();
              } else {
                debugPrint('Result is false');
              }
              build(context);
            },
            icon: FutureBuilder<File?>(
              future: _profileImageFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  if (snapshot.hasData && snapshot.data != null) {
                    debugPrint(
                        'Heres the snapshot data: ${snapshot.data.toString()}');
                    debugPrint(
                        'Heres the futureimagedata: ${_profileImageFuture.toString()}');
                    return CircleAvatar(
                      radius: 100,
                      backgroundImage: FileImage(File(
                          '/data/user/0/com.example.final_project/app_flutter/profile_pic.png')),
                    );
                  } else {
                    return const CircleAvatar(
                      radius: 100,
                      backgroundImage:
                          AssetImage('lib/assets/SampleImage2.png'),
                    );
                  }
                } else {
                  return CircleAvatar(
                    radius: 100,
                    child: CircularProgressIndicator(),
                  );
                }
              },
            ),
          ),
          Padding(padding: EdgeInsets.only(bottom: 20)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.graphic_eq_outlined),
              Padding(padding: EdgeInsets.only(right: 10)),
              Text(
                'Longest Streak: ${scoreProvider.streakHighscore}',
                style: TextStyle(fontSize: 18),
              ),
            ],
          ),
          Padding(padding: EdgeInsets.only(bottom: 20)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.alarm),
              Padding(padding: EdgeInsets.only(right: 10)),
              Text(
                'Timed High Score: ${scoreProvider.speedHighscore}',
                style: TextStyle(fontSize: 18),
              ),
            ],
          ),
          Padding(padding: EdgeInsets.only(bottom: 50)),
          Container(
            width: 235,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 15.0,
              ),
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(children: [
                  Icon(
                    Icons.graphic_eq,
                    color: Colors.white,
                  ),
                  Padding(padding: EdgeInsets.only(right: 10)),
                  Text(
                    'Streak Round',
                    style: TextStyle(fontSize: 20, color: Colors.white),
                  ),
                ]),
              ),
            ),
          ),
          Padding(padding: EdgeInsets.only(bottom: 30)),
          Container(
            width: 235,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 15.0,
              ),
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(children: [
                  Icon(
                    Icons.alarm,
                    color: Colors.white,
                  ),
                  Padding(padding: EdgeInsets.only(right: 10)),
                  Text(
                    'Speed Round',
                    style: TextStyle(fontSize: 20, color: Colors.white),
                  ),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<File?> _getProfileImage() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/profile_pic.png';
      final file = File(path);
      if (await file.exists()) {
        debugPrint('Image file found at $path');
        return file;
      } else {
        debugPrint('Image file not found at $path');
      }
    } catch (e) {
      debugPrint('Error retrieving image: $e');
    }
    return null;
  }
}
