import 'package:final_project/helpers/question_retriever.dart';
import 'package:final_project/providers/question_provider.dart';
import 'package:final_project/views/score_page.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
        create: (context) => QuestionProvider(),
        child: Consumer<QuestionProvider>(
            builder: (context, provider, child) => MaterialApp(
                  debugShowCheckedModeBanner: false, // remove debug banner
                  theme: ThemeData(
                    colorScheme:
                        ColorScheme.fromSeed(seedColor: Colors.deepPurple),
                    useMaterial3: true,
                  ),
                  initialRoute: '/home',
                  routes: {
                    '/home': (context) => _home(context, provider),
                    '/score': (context) => const ScorePage()
                  },
                )));
  }

  Widget _home(context, provider) => Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: Text(
          'Trivia App',
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
        ),
        actions: [
          _questionButton(provider),
          ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/score'),
              child: const Text('Go to score page'))
        ],
      ),
      // Display questions
      body: ListView(
          scrollDirection: Axis.vertical,
          children: _questionToText(provider.questions)));

  Widget _questionButton(provider) => ElevatedButton(
      onPressed: () => _testQuestionRetriever(provider),
      child: const Text('Get questions'));

// Temporary method to test API querying.
// Will update provider with questions retrieved from test query
  void _testQuestionRetriever(QuestionProvider provider) async {
    QuestionRetriever querier = QuestionRetriever(provider, amount: 5);
    await querier.fetchAndUpdateQuestions(); //await?
  }

  List<Text> _questionToText(questions) {
    List<Text> questionTextWidgets = [];
    for (var question in questions) {
      questionTextWidgets.add(Text(question.toString()));
    }

    return questionTextWidgets;
  }
}
