import 'package:final_project/models/quiz_question.dart';
import 'package:flutter/material.dart';

/// Tracks a list of QuizQuestions
class QuestionProvider extends ChangeNotifier {
  List<QuizQuestion> _questions;

  /// Initialize a QuestionProvider that contains an empty questions list.
  QuestionProvider() : _questions = [];

  List<QuizQuestion> get questions => List.from(_questions);

  /// Replaces the provider's question list and notifies listeners
  updateQuestions(List<QuizQuestion> newQuestions) {
    _questions = List.from(newQuestions);
    notifyListeners();
  }
}
