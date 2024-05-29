import 'package:final_project/models/category.dart';
import 'package:final_project/models/question_type.dart';
import 'package:final_project/views/loading_screen.dart';
import 'package:final_project/views/score_page.dart';
import 'package:flutter/material.dart';
import 'package:final_project/models/quiz_question.dart';
import 'package:provider/provider.dart';
import 'package:final_project/providers/question_provider.dart';
import 'dart:async';

class TimedGame extends StatefulWidget {
  final QuestionCategory category;
  final QuestionType type;
  final int initScore;

  const TimedGame(this.category, this.type, this.initScore, {super.key});

  @override  
  State<TimedGame> createState() => _TimedGameState();
}

class _TimedGameState extends State<TimedGame> {
  int score = 0;
  int time = 60;
  String currentA = '';
  bool selected = false;
  bool submitted = false;
  bool correct = false;
  late List<QuizQuestion> questions;
  late Timer questionTimer;

  @override  
  void initState() {
    super.initState();
    score = widget.initScore;
    final singleUseQuestionProvider = Provider.of<QuestionProvider>(context, listen: false);
    questions = singleUseQuestionProvider.questions;

    questionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        time -= 1;
      });
      if(time == 0) {
        timer.cancel();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ScorePage(score))
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold( 
      appBar: AppBar(  
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: const Text('Streak Round'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(  
            icon: const Icon(Icons.home),
            onPressed: () {
              questionTimer.cancel();
              Navigator.popUntil(context, ModalRoute.withName('/home'));
            }
          )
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
                    child: Text('$time', style: const TextStyle(fontSize: 35, fontWeight: FontWeight.bold, color: Color.fromARGB(255, 255, 215, 0)))
                  ),
                ),

                const Spacer(flex: 1),

                Text('Score: $score', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),

                const Spacer(flex: 2)
              ]
            ),
          ),
          
          const SizedBox(height: 60),

          Container(  
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration( 
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Consumer<QuestionProvider>(  
              builder: (context, questionProvider, child) {
                return Column(  
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),

                    Container(  // the question
                      padding: const EdgeInsets.all(10),
                      child: Text(questions.last.question, style: const TextStyle(fontSize: 20, color: Color.fromARGB(255, 255, 215, 0))),
                    ),
                     
                    const SizedBox(height: 20),

                    SizedBox(  // the list of possible answers
                      height: 250,
                      child: ListView.builder(  
                        padding: const EdgeInsets.all(5),
                        itemCount: questions.last.allAnswers.length,
                        itemBuilder: (BuildContext context, int index) {
                          return _createListElement(context, questions.last.allAnswers[index], index, questions.last);
                        },
                      ),
                    ),

                    const SizedBox(height: 10),

                    ElevatedButton(  // the next button
                      onPressed: selected ? () {
                        if(currentA == questions.last.correctAnswer) {
                          setState(() { 
                            score += 1;
                            submitted = true;
                            correct = true;
                            selected = false;
                          });
                          
                        } else {
                          setState(() {
                            //score -= 1;
                            submitted = true;
                            correct = false;
                            selected = false;
                          });
                        }
                        Timer(const Duration(seconds: 1), () {
                          setState(() {
                            questions.removeLast();
                            submitted = false;
                            if(questions.isEmpty) {
                              Navigator.push( 
                                context,
                                MaterialPageRoute(builder: (context) => LoadingScreen(widget.category, widget.type, 'timed', score))
                              );
                              questions = questionProvider.questions;
                            }
                          });
                        });

                      } : null,
                      child: const Text('Next', style: TextStyle(fontSize: 20))
                    ),

                    const SizedBox(height: 20)
                  ],
                );
              }
            )
            
          )
        ],
      )
    );
  }

  Widget _createListElement(BuildContext context, String answer, int index, QuizQuestion question) {
      return Card(  
        child: ListTile(  
          title: Text(answer),
          tileColor: answer == question.correctAnswer && submitted ? Colors.green : Colors.white,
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
          selectedTileColor: submitted ? (correct ? Colors.green : Colors.red) : Theme.of(context).colorScheme.inversePrimary, 
        )
      );
    
  }
}