import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
            backgroundColor: Theme.of(context).colorScheme.primary,
            centerTitle: true,
            title: Text(
              'Instructions',
              style: GoogleFonts.pressStart2p(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontSize: 25.0),
            )),
        body: Center(
            child: Container(
          margin: const EdgeInsets.all(10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.inversePrimary,
              borderRadius: BorderRadius.circular(15)),
          child: const Column(
            children: [
              SizedBox(height: 10),
              Center(
                  child: Text('Welcome to Trivia App!',
                      style: TextStyle(fontSize: 35))),
              SizedBox(height: 20),
              Text(
                  '- There are two different ways to play Trivia App: Streak Round and Speed Round. To start, choose a game mode, then select a category and press Start Game. If you set a new high score, it will be recorded on the home page.',
                  style: TextStyle(fontSize: 20)),
              SizedBox(height: 10),
              Text(
                  '- Streak Round: get as many questions correct in a row as you can. Once you get one wrong the round will end.',
                  style: TextStyle(fontSize: 20)),
              SizedBox(height: 10),
              Text(
                  '- Speed Round: get as many questions correct as you can in 60 seconds.',
                  style: TextStyle(fontSize: 20)),
              SizedBox(height: 10),
              Text(
                  '- Click on the big circle in the home page to edit and save your profile picture.',
                  style: TextStyle(fontSize: 20)),
              SizedBox(height: 10)
            ],
          ),
        )));
  }
}
