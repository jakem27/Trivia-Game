import 'package:flutter/material.dart';
import 'package:final_project/models/quiz_question.dart';
//import 'package:final_project/models/question_type.dart';

class StreakGame extends StatefulWidget {
  final List<QuizQuestion> questions;
  const StreakGame(this.questions, {super.key});

  @override
  State<StreakGame> createState() => _StreakGameState();
}

class _StreakGameState extends State<StreakGame> {
  late QuizQuestion currentQ;
  int score = 0;
  String currentA = '';
  bool correct = false;
  bool selected = false;

  @override  
  void initState() {
    super.initState();
    currentQ = widget.questions.removeLast();
  }

  @override  
  Widget build(BuildContext context) {
    return Scaffold( 
      appBar: AppBar(  
        centerTitle: true,
        title: const Text('Streak Round'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(  
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Score: $score'),
          const SizedBox(height: 60),
          Container(  
            decoration: BoxDecoration( 
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(  
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(currentQ.question),
                const SizedBox(height: 20),
                ListView(  
                  padding: const EdgeInsets.all(5),
                  children: _createListElements(context)
                ),
                const SizedBox(height: 20),
                ElevatedButton(  
                  onPressed: selected ? () {
                    if(correct) {
                      setState(() {
                        currentQ = widget.questions.removeLast();
                        score += 1;
                      });
                    }
                  } : null,
                  child: const Text('Next')
                )
              ],
            )
          )
        ],
      )
    );
  }

  List<Widget> _createListElements(BuildContext context) {
    List<Widget> elements = [];
    for(final question in currentQ.wrongAnswers) {
      elements.add(Card(  
        child: ListTile(  
          title: Text(question),
          tileColor: Colors.white,
          textColor: Colors.black,
          onTap: () {
            setState(() {
              correct = false;
              currentA = question;
            });
          },
          selected: currentA == question,
          selectedColor: Colors.black,
          selectedTileColor: Theme.of(context).colorScheme.inversePrimary, 
        )
      ));
    }
    elements.add(Card(  
      child: ListTile(  
        title: Text(currentQ.correctAnswer),
        tileColor: Colors.white,
        textColor: Colors.black,
        onTap: () {
          setState(() {
            correct = true;
            currentA = currentQ.correctAnswer;
          });
        },
        selected: currentA == currentQ.correctAnswer,
        selectedColor: Colors.black,
        selectedTileColor: Theme.of(context).colorScheme.inversePrimary, 
      )
    ));

    elements.shuffle();
    return elements;
  }
}