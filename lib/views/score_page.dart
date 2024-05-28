import 'package:flutter/material.dart';

class ScorePage extends StatelessWidget {
  final int score;

  const ScorePage(this.score, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false, // hide back button
          backgroundColor: Theme.of(context).colorScheme.primary,
          centerTitle: true,
          title: Text(
            'Game Over',
            style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
          ),
        ),
        // Display final score and 'return home' button
        body: Center(
          child: Column(
            children: [
              Text('You got $score questions correct!'),
              ElevatedButton(
                child: const Text('Return home'),
                onPressed: () =>
                    // Keep popping views until /home is reached (this assumes
                    // /home is beneath the current view on the nav stack)
                    Navigator.popUntil(context, ModalRoute.withName('/home')),
              ),
            ],
          ),
        ));
  }
}
