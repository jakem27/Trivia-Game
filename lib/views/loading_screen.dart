import 'package:final_project/models/category.dart';
import 'package:final_project/models/question_type.dart';
import 'package:final_project/views/streak_game.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:final_project/providers/question_provider.dart';
import 'package:final_project/helpers/question_retriever.dart';
import 'package:final_project/views/timed_game.dart';

class LoadingScreen extends StatelessWidget {
  final QuestionCategory category;
  final QuestionType type;
  final String gameMode;

  const LoadingScreen(this.category, this.type, this.gameMode, {super.key});

  Future<void> _fetchQuestions(BuildContext context) async {
    final singleUseQuestionProvider =
        Provider.of<QuestionProvider>(context, listen: false);
    QuestionRetriever querier = QuestionRetriever(singleUseQuestionProvider,
        amount: 50, category: category, type: type);
    await querier.fetchAndUpdateQuestions();

    if (context.mounted) {
      if (gameMode == 'streak') {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => StreakGame(category, type)));
      } else if (gameMode == 'timed') {
        Navigator.push(context,
            MaterialPageRoute(builder: (context) => TimedGame(category, type)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: const Text(
            'Loading...',
            semanticsLabel: 'Loading the questions',
          ),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          actions: [
            IconButton(
              icon: const Icon(
                Icons.home,
                semanticLabel:
                    'Home button. Tap this to go back to the main screen. Your progress will not be saved',
              ),
              onPressed: () =>
                  // Keep popping views until home is reached (this assumes
                  // home is on the bottom of the nav stack)
                  Navigator.of(context)
                      .popUntil((route) => !Navigator.of(context).canPop()),
            )
          ],
        ),
        body: FutureBuilder<void>(
            future: _fetchQuestions(context),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return const Center(
                    child: Text(
                  'Error Loading Game',
                  semanticsLabel: 'Error loading Game',
                ));
              } else {
                return const Center(
                    child: Text(
                  'Loading Complete',
                  semanticsLabel: 'Loading Complete!',
                ));
              }
            }));
  }
}
