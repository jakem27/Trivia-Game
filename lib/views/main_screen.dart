import 'package:final_project/views/categories.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:final_project/providers/profile_pic_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:final_project/providers/score_provider.dart';
import 'package:final_project/views/profile_page.dart';

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final scoreProvider = Provider.of<ScoreProvider>(context);
    final profilePicProvider = Provider.of<ProfilePicProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Center(
          child: Padding(
            padding: EdgeInsets.only(top: 50, bottom: 30),
            child: Text(
              'Trivia App',
              textAlign: TextAlign.center,
              style: GoogleFonts.pressStart2p(
                  textStyle: TextStyle(color: Colors.deepPurple, fontSize: 25)),
            ),
          ),
        ),
      ),
      body: Column(
        children: <Widget>[
          Padding(padding: EdgeInsets.only(top: 100)),
          GestureDetector(
            onTap: () async {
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
                setState(() {}); // This will rebuild the UI
              }
            },
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepPurpleAccent.withOpacity(0.4),
                    spreadRadius: 7,
                    blurRadius: 15,
                    offset: Offset(0, 3), // changes position of shadow
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 100,
                backgroundImage: profilePicProvider.profilePic != null
                    ? MemoryImage(profilePicProvider.profilePic!)
                    : AssetImage('lib/assets/SampleImage2.png')
                        as ImageProvider,
              ),
            ),
          ),
          Padding(padding: EdgeInsets.only(bottom: 35)),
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
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => CategoriesPage('streak')));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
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
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => CategoriesPage('timed')));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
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
}
