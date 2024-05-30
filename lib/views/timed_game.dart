import 'package:final_project/models/category.dart';
import 'package:final_project/models/question_type.dart';
import 'package:final_project/providers/score_provider.dart';
import 'package:final_project/views/score_page.dart';
import 'package:flutter/material.dart';
import 'package:final_project/models/quiz_question.dart';
import 'package:provider/provider.dart';
import 'package:final_project/providers/question_provider.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';

class TimedGame extends StatefulWidget {
  final QuestionCategory category;
  final QuestionType type;

  const TimedGame(this.category, this.type, {super.key});

  @override
  State<TimedGame> createState() => _TimedGameState();
}

class _TimedGameState extends State<TimedGame> {
  int score = 0;
  int time = 60;
  String currentA = ''; // current answer selected
  bool selected = false; // whether or not an answer is selected
  bool submitted = false; // whether or not an answer has been submitted
  bool correct = false; // whether or not the submitted answer was correct
  late List<QuizQuestion> questions;
  late Timer questionTimer;

  @override
  void initState() {
    super.initState();
    final singleUseQuestionProvider =
        Provider.of<QuestionProvider>(context, listen: false);
    questions = singleUseQuestionProvider.questions;

    // runs the timer on the screen
    questionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        time -= 1;
      });
      if (time == 0) {
        timer.cancel();
        final scoreProvider =
            Provider.of<ScoreProvider>(context, listen: false);
        scoreProvider.updateSpeedHighscore(newScore: score);
        Navigator.push(
            context, MaterialPageRoute(builder: (context) => ScorePage(score)));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: Text(
            'Speed Round',
            style: GoogleFonts.pressStart2p(
                textStyle:
                    const TextStyle(color: Colors.deepPurple, fontSize: 25)),
            semanticsLabel:
                'Welcome to the Speed / Timed round. Here, you have 60 seconds to answer as many questions correctly as you can.',
          ),
          backgroundColor: Colors.white,
          actions: [
            IconButton(
                icon: const Icon(
                  Icons.home,
                  semanticLabel:
                      'Home button. Tap this button to return to the main screen. Your porgress will not be saved.',
                ),
                onPressed: () {
                  // when the home button is pressed, the Navigator is popped until we return to the main screen
                  questionTimer.cancel();
                  Navigator.of(context)
                      .popUntil((route) => !Navigator.of(context).canPop());
                })
          ],
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Spacer(flex: 2),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      padding: const EdgeInsets.all(10),
                      constraints: const BoxConstraints(
                        maxHeight: 75,
                        maxWidth: 75,
                      ),
                      child: Center(
                          // seconds remaining
                          child: Text('$time',
                              semanticsLabel: 'You have $time seconds left',
                              style: const TextStyle(
                                  fontSize: 35,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white))),
                    ),
                    const Spacer(flex: 1),
                    // current score
                    Text('Score: $score',
                        semanticsLabel: 'Your current score is $score',
                        style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary)),
                    const Spacer(flex: 2)
                  ]),
            ),
            const SizedBox(height: 20),
            Container(
                margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    Container(
                      // the question
                      padding: const EdgeInsets.all(10),
                      child: Text(questions.last.question,
                          semanticsLabel:
                              'The question is: ${questions.last.question}',
                          style: const TextStyle(
                              fontSize: 20, color: Colors.white)),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      // the list of possible answers
                      height: 250,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(5),
                        itemCount: questions.last.allAnswers.length,
                        itemBuilder: (BuildContext context, int index) {
                          return _createListElement(
                              context,
                              questions.last.allAnswers[index],
                              index,
                              questions.last);
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                        // the next button
                        onPressed:
                            selected // only enabled when an answer is selected
                                ? () {
                                    // if the submitted anser is right, increase score and set booleans
                                    if (currentA ==
                                        questions.last.correctAnswer) {
                                      setState(() {
                                        score += 1;
                                        submitted = true;
                                        correct = true;
                                        selected = false;
                                      });
                                    } else {
                                      // if it's wrong, do nothing to the score and set booleans
                                      setState(() {
                                        submitted = true;
                                        correct = false;
                                        selected = false;
                                      });
                                    }
                                    // leaves the question on the screen for 1 second and displays the correct answer in green
                                    // if the user got it wrong, the answer they submitted will be red
                                    Timer(const Duration(seconds: 1), () {
                                      setState(() {
                                        questions.removeLast();
                                        submitted = false;
                                        if (questions.isEmpty) {
                                          questionTimer.cancel();
                                          final scoreProvider =
                                              Provider.of<ScoreProvider>(
                                                  context,
                                                  listen: false);
                                          scoreProvider.updateSpeedHighscore(
                                              newScore: score);
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      ScorePage(score)));
                                        }
                                      });
                                    });
                                  }
                                : null,
                        child: Text(
                          'Next',
                          style: const TextStyle(fontSize: 20),
                          semanticsLabel: currentA ==
                                  questions.last.correctAnswer
                              ? 'This is the next button. You answer was correct! Proceed to the next question.'
                              : 'Your answer was wrong. Proceed to the next question',
                        )),
                    const SizedBox(height: 20)
                  ],
                ))
          ],
        ));
  }

  // Creates a tile for one answer
  Widget _createListElement(
      BuildContext context, String answer, int index, QuizQuestion question) {
    return Card(
        child: ListTile(
      title: Text(
        answer,
        semanticsLabel: 'Option $index: $answer',
      ),
      tileColor: answer == question.correctAnswer && submitted
          ? Colors.green
          : Colors.white,
      textColor: Colors.black,
      leading: switch (index) {
        0 => const Icon(Icons.looks_one_rounded),
        1 => const Icon(Icons.looks_two_rounded),
        2 => const Icon(Icons.looks_3_rounded),
        3 => const Icon(Icons.looks_4_rounded),
        _ => null
      },
      onTap: () {
        setState(() {
          currentA = answer;
          selected = true;
        });
      },
      selected: currentA == answer,
      selectedColor: Colors.black,
      // handles the colors when a guess is submitted
      selectedTileColor: submitted
          ? (correct ? Colors.green : Colors.red)
          : Theme.of(context).colorScheme.inversePrimary,
    ));
  }
}
