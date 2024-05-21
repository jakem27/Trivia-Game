import 'package:final_project/helpers/question_retriever.dart';
import 'package:final_project/models/quiz_question.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final testQuestions =
      _testQuestionRetriever(); // temporary field - used to test API querying
  MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // remove debug banner
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: const Text('Trivia App'),
        ),
        // Display questions from test query (or loading wheel)
        body: FutureBuilder(
          future: testQuestions,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return ListView(
                  scrollDirection: Axis.vertical,
                  children: snapshot.data as List<Text>);
            }
            return const CircularProgressIndicator();
          },
        ),
      ),
    );
  }
}

// Temporary method to test API querying.
// Will return a future with a list of text widgets containing the questions
// retrieved from a test query
Future<List<Text>> _testQuestionRetriever() async {
  const tenQuestionsQuery =
      'https://opentdb.com/api.php?amount=10&encode=base64';
  QuestionRetriever queryMaker = QuestionRetriever(tenQuestionsQuery);
  List<QuizQuestion> questions = await queryMaker.getQuestions();
  List<Text> questionTextWidgets = [];
  for (var question in questions) {
    questionTextWidgets.add(Text(question.toString()));
  }

  return questionTextWidgets;
}
