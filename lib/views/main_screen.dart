import 'package:final_project/views/categories.dart';
import 'package:final_project/views/help_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:final_project/providers/profile_pic_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:final_project/providers/score_provider.dart';
import 'package:final_project/views/profile_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // Accessing ScoreProvider and ProfilePicProvider using Provider
    final scoreProvider = Provider.of<ScoreProvider>(context);
    final profilePicProvider = Provider.of<ProfilePicProvider>(context);

    return Scaffold(
      appBar: AppBar(
        // Help button in the AppBar leading position
        leading: IconButton(
          icon: const Icon(Icons.help),
          color: Theme.of(context).colorScheme.primary,
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (context) => const HelpPage())),
        ),
        title: Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 50, bottom: 30),
            child: Text(
              'Trivia App',
              semanticsLabel:
                  'Name of the App: Trivia App, an app designed to sharpen your general knowledge and pass time playing a quiz!',
              textAlign: TextAlign.center,
              style: GoogleFonts.pressStart2p(
                  textStyle:
                      const TextStyle(color: Colors.deepPurple, fontSize: 30)),
            ),
          ),
        ),
      ),
      body: Column(
        children: <Widget>[
          const Padding(padding: EdgeInsets.only(top: 70)),
          // GestureDetector to handle tapping on the profile picture
          GestureDetector(
            onTap: () async {
              // Navigate to ProfilePage for drawing profile picture
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfilePage(
                    width: 400,
                    height: 400,
                  ),
                ),
              );
              if (result == true) {
                // Rebuild the UI to reflect changes in the profile picture
                setState(() {});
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
                    offset: const Offset(0, 3), // Changes position of shadow
                  ),
                ],
              ),
              child: Semantics(
                label:
                    'This is your profile photo. Tap this button to draw a new profile photo!',
                child: CircleAvatar(
                  radius: 100,
                  backgroundImage: profilePicProvider.profilePic != null
                      ? MemoryImage(profilePicProvider.profilePic!)
                      : const AssetImage('lib/assets/SampleImage2.png')
                          as ImageProvider,
                ),
              ),
            ),
          ),
          const Padding(padding: EdgeInsets.only(bottom: 35)),
          // Display the longest streak high score
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.graphic_eq_outlined,
                semanticLabel: 'An icon to denote your Streak Round high score',
              ),
              const Padding(padding: EdgeInsets.only(right: 10)),
              Text(
                'Longest Streak: ${scoreProvider.streakHighscore}',
                style: const TextStyle(fontSize: 18),
                semanticsLabel:
                    'Your Longest Streak, that is, your streak round high score, is ${scoreProvider.streakHighscore}',
              ),
            ],
          ),
          const Padding(padding: EdgeInsets.only(bottom: 20)),
          // Display the timed round high score
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.alarm,
                semanticLabel:
                    'A clock icon to denote your Timed Round high score',
              ),
              const Padding(padding: EdgeInsets.only(right: 10)),
              Text(
                'Timed High Score: ${scoreProvider.speedHighscore}',
                style: const TextStyle(fontSize: 18),
                semanticsLabel:
                    'Your Timed round high score is ${scoreProvider.speedHighscore}',
              ),
            ],
          ),
          const Padding(padding: EdgeInsets.only(bottom: 50)),
          // Button to navigate to the categories page for Streak Round
          SizedBox(
            width: 235,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const CategoriesPage('streak')));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 15.0,
              ),
              child: const Padding(
                padding: EdgeInsets.all(15.0),
                child: Row(children: [
                  Icon(
                    Icons.graphic_eq,
                    color: Colors.white,
                  ),
                  Padding(padding: EdgeInsets.only(right: 10)),
                  Text(
                    'Streak Round',
                    style: TextStyle(fontSize: 20, color: Colors.white),
                    semanticsLabel:
                        'Click this button to play the Streak Game. In this game mode, the game will continue asking you questions until you get a question wrong!',
                  ),
                ]),
              ),
            ),
          ),
          const Padding(padding: EdgeInsets.only(bottom: 30)),
          // Button to navigate to the categories page for Speed Round
          SizedBox(
            width: 235,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const CategoriesPage('timed')));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 15.0,
              ),
              child: const Padding(
                padding: EdgeInsets.all(15.0),
                child: Row(children: [
                  Icon(
                    Icons.alarm,
                    color: Colors.white,
                  ),
                  Padding(padding: EdgeInsets.only(right: 10)),
                  Text(
                    'Speed Round',
                    style: TextStyle(fontSize: 20, color: Colors.white),
                    semanticsLabel:
                        'Click this button to play the Speed or Timed Round. In this game mode, you will have 60 seconds to answer as many questions as you can!',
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
