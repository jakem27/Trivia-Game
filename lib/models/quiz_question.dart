import 'package:final_project/models/category.dart';
import 'package:final_project/models/difficulty.dart';
import 'package:final_project/models/question_type.dart';

/// Contains information about a single trivia question
class QuizQuestion {
  final QuestionType type; // boolean or multiple choice (+ unknown)
  final QuestionDifficulty difficulty; // easy, medium, or hard (+ unknown)
  final QuestionCategory category; // 24 categories defined by API (+ unknown)
  final String question;
  final String correctAnswer;

  /// Length 2 (boolean) or 4 (multiple choice). Contains correctAnswer.
  final List<String> allAnswers;

  /// Creates a new QuizQuestion from all of its components
  QuizQuestion(this.type, this.difficulty, this.category, this.question,
      this.correctAnswer, this.allAnswers)
      : assert(allAnswers.contains(correctAnswer));

  @override
  String toString() => 'QuizQuestion(\n'
      '    $type,\n'
      '    $difficulty,\n'
      '    $category,\n'
      '    $question,\n'
      '    $correctAnswer,\n'
      '    $allAnswers\n'
      ')';
}
