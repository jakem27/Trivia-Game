import 'package:final_project/helpers/question_retriever.dart';
import 'package:flutter/material.dart';
import 'package:final_project/models/category.dart';
import 'package:final_project/views/loading_screen.dart';
import 'package:final_project/models/question_type.dart';

//This is a stateful widget that allows the user to choose a category
// and game mode before starting the game. It receives the game mode as a parameter
class CategoriesPage extends StatefulWidget {
  final String gameMode; //game mode selected by player (streak or timed)

  const CategoriesPage(this.gameMode, {super.key}); // initializes the game

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  String? selectedCategory;
  //list of categories for player to choose from
  final List<Map<String, dynamic>> categories = [
    {'name': 'Animals', 'value': QuestionCategory.animals},
    {'name': 'Books', 'value': QuestionCategory.books},
    {'name': 'Film', 'value': QuestionCategory.movies},
    {'name': 'Music', 'value': QuestionCategory.music},
    {'name': 'General Knowledge', 'value': QuestionCategory.general},
    {'name': 'Geography', 'value': QuestionCategory.geography},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        centerTitle: true,
        title: Text(
          'Choose Category',
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
            semanticLabel:
                'Back button. This will take you back to the main screen.',
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16.0),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16.0,
                  mainAxisSpacing: 16.0,
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCategory = category['name'];
                      });
                    },
                    child: Semantics(
                      label: 'Button for the ${category['name']} category',
                      child: Container(
                        decoration: BoxDecoration(
                          color: selectedCategory == category['name']
                              ? Colors.deepPurpleAccent
                              : Colors.deepPurple,
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Center(
                          child: Text(
                            category['name'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: selectedCategory != null
                  ? () {
                      final category = categories.firstWhere(
                          (cat) => cat['name'] == selectedCategory)['value'];

                      // Pressing the button signals the start of a new game, so
                      // we want to allow previously seen questions to appear
                      resetQuestionRetrieverToken();

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LoadingScreen(
                              category, //passes the category selected by the player to LoadingScreen
                              QuestionType.multiple,
                              widget.gameMode),//Passes the game mode selected by user to the LoadingScreen
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                backgroundColor: Colors.deepPurple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 10,
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              child: const Text(
                'Start Game',
                semanticsLabel: 'Start Game button',
                style: TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
