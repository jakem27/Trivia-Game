import 'package:final_project/models/category.dart';
import 'package:final_project/models/question_type.dart';
import 'package:final_project/providers/score_provider.dart';
import 'package:final_project/views/score_page.dart';
import 'package:flutter/material.dart';
import 'package:final_project/models/quiz_question.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:final_project/providers/question_provider.dart';
import 'dart:async';
//import 'package:final_project/helpers/question_retriever.dart';

class StreakGame extends StatefulWidget {
  final QuestionCategory category;
  final QuestionType type;

  const StreakGame(this.category, this.type, {super.key});

  @override
  State<StreakGame> createState() => _StreakGameState();
}

class _StreakGameState extends State<StreakGame> {
  int score = 0;
  String currentA = '';
  bool selected = false; // whether an answer has been selected
  bool submitted = false; // whether an answer has been submitted
  bool correct = false; // whether a submitted answer was correct
  late List<QuizQuestion> questions;

  @override
  void initState() {
    super.initState();
    // gets the questions from the provider
    final singleUseQuestionProvider =
        Provider.of<QuestionProvider>(context, listen: false);
    questions = singleUseQuestionProvider.questions;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: Text(
            'Streak Round',
            style: GoogleFonts.pressStart2p(
                textStyle:
                    const TextStyle(color: Colors.deepPurple, fontSize: 25)),
            semanticsLabel:
                'Welcome to the Streak Round. You will be asked questions until you get a question wrong!',
          ),
          backgroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(
                Icons.home,
                semanticLabel:
                    'Home button. Click on this button to return to the main screen',
              ),
              // when home button is pressed, Navigator is popped until it returns to the main screen
              onPressed: () => Navigator.of(context)
                  .popUntil((route) => !Navigator.of(context).canPop()),
            )
          ],
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // displays the current score
            Text('Score: $score',
                semanticsLabel: 'You current score is $score',
                style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary)),
            const SizedBox(height: 60),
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
                              'The Question is: ${questions.last.question}',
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
                            selected // is only enabled if an answer is selected
                                ? () {
                                    // if the submitted answer was right, increase score and set booleans
                                    if (currentA ==
                                        questions.last.correctAnswer) {
                                      setState(() {
                                        score += 1;
                                        submitted = true;
                                        correct = true;
                                        selected = false;
                                      });
                                      // display the correct answer in green for one second
                                      Timer(const Duration(seconds: 1), () {
                                        setState(() {
                                          questions.removeLast();
                                          submitted = false;
                                          // if the provider runs out of questions, go to score page
                                          if (questions.isEmpty) {
                                            final scoreProvider =
                                                Provider.of<ScoreProvider>(
                                                    context,
                                                    listen: false);
                                            scoreProvider.updateStreakHighscore(
                                                // update high score
                                                newScore: score);
                                            Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        ScorePage(score)));
                                          }
                                        });
                                      });
                                    } else {
                                      // if the submitted answer is wrong
                                      setState(() {
                                        // set booleans
                                        correct = false;
                                        submitted = true;
                                        selected = false;
                                      });

                                      // display the submitted answer in red and the correct answer in green for 1 second
                                      Timer(const Duration(seconds: 1), () {
                                        final scoreProvider =
                                            Provider.of<ScoreProvider>(context,
                                                listen: false);
                                        scoreProvider.updateStreakHighscore(
                                            // update high score
                                            newScore: score);
                                        Navigator.push(
                                            // go to score page
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    ScorePage(score)));
                                      });
                                    }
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

  // creates a tile for a single answer in the list of answers
  Widget _createListElement(
      BuildContext context, String answer, int index, QuizQuestion question) {
    return Card(
        child: ListTile(
      title: Text(
        // answer
        answer,
        semanticsLabel: 'Option ${index + 1}: $answer',
      ),
      tileColor:
          answer == question.correctAnswer && submitted // handles the color
              ? Colors.green
              : Colors.white,
      textColor: Colors.black,
      leading: switch (index) {
        // leading icon
        0 => const Icon(Icons.looks_one_rounded),
        1 => const Icon(Icons.looks_two_rounded),
        2 => const Icon(Icons.looks_3_rounded),
        3 => const Icon(Icons.looks_4_rounded),
        _ => null
      },
      onTap: () {
        setState(() {
          // set current answer to this and selected to true
          currentA = answer;
          selected = true;
        });
      },
      selected: currentA == answer,
      selectedColor: Colors.black,
      // handles the color when an answer is submitted
      selectedTileColor: submitted
          ? (correct ? Colors.green : Colors.red)
          : Theme.of(context).colorScheme.inversePrimary,
    ));
  }
}
