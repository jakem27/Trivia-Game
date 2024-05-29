import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ScorePage extends StatelessWidget {
  final int score;

  ScorePage(this.score, {super.key}) {
    // TODO(spzappa): Update profile provider if score is a new high score
    // (or decide do that as this view is being pushed or popped)
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false, // hide back button
          backgroundColor: Theme.of(context).colorScheme.primary,
          centerTitle: true,
          toolbarHeight: 75.0,
          title: Text(
            'Game Over',
            style: GoogleFonts.pressStart2p(
                color: Theme.of(context).colorScheme.onPrimary, fontSize: 30.0),
          ),
        ),
        // Display final score and 'return home' button
        body: Center(
          child: Column(
            children: [
              Focus(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0.0, 50.0, 0.0, 100.0),
                  child: Text(
                    'You got $score question${score == 1 ? '' : 's'} correct!',
                    semanticsLabel:
                        'Game over. You got $score question${score == 1 ? '' : 's'} correct!',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 25.0,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              MergeSemantics(
                child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        foregroundColor:
                            Theme.of(context).colorScheme.onPrimary,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        // overlayColor: Colors.amber, // COMMENTED CUZ THIS WAS THROWING ERRORS.
                        minimumSize: const Size.fromRadius(100.0),
                        shadowColor: Colors.amber,
                        elevation: 20.0),
                    child: const Text(
                      'Return home',
                      semanticsLabel:
                          'Click this button to go back to the main screen. Your progress has been saved!',
                      style: TextStyle(fontSize: 20.0),
                    ),
                    onPressed: () =>
                        // Keep popping views until home is reached (this assumes
                        // home is on the bottom of the nav stack)
                        Navigator.of(context).popUntil(
                            (route) => !Navigator.of(context).canPop())),
              ),
            ],
          ),
        ));
  }
}
