import 'package:final_project/models/category.dart';
import 'package:final_project/models/difficulty.dart';
import 'package:final_project/models/question_type.dart';

/// Contains information about a single quiz question
class QuizQuestion {
  final QuestionType type; // boolean or multiple choice (+ unknown)
  final QuestionDifficulty difficulty; // easy, medium, or hard (+ unknown)
  final QuestionCategory category; // 24 categories defined by API (+ unknown)
  final String question;
  final String correctAnswer;
  final List<String> wrongAnswers; // length 1 (boolean) or 3 (multiple choice)

  QuizQuestion(this.type, this.difficulty, this.category, this.question,
      this.correctAnswer, this.wrongAnswers);

  @override
  String toString() => 'QuizQuestion(\n'
      '    $type,\n'
      '    $difficulty,\n'
      '    $category,\n'
      '    $question,\n'
      '    $correctAnswer,\n'
      '    $wrongAnswers\n'
      ')';
}
