import 'dart:convert';
import 'package:final_project/models/category.dart';
import 'package:final_project/models/difficulty.dart';
import 'package:final_project/models/question_type.dart';
import 'package:http/http.dart' as http;

import 'package:final_project/models/quiz_question.dart';

/// Used to query our trivia API for quiz questions
class QuestionRetriever {
  final String url; // the url/query used to get quiz questions from trivia API

  // Note the query must use the base64 encoding option from the API
  QuestionRetriever(this.url);

  // Executes the query from this object's url, parsing the results back into
  // a list of QuizQuestions
  Future<List<QuizQuestion>> getQuestions() async {
    var client = http.Client();
    try {
      // Send query and await response
      var response = await client.get(Uri.parse(url));

      // Parse response json into a map
      final reponseMap =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

      // TODO(spzappa): Properly handle response code
      final int responseCode = reponseMap['response_code'];
      _printCodeMeaning(responseCode);

      // Combine base64 and utf8 decoders into one - we create this so we can do
      // base64ToString.decode(x) instead of utf8.decode(base64.decode(x))
      // Credit: https://stackoverflow.com/questions/56201074/how-to-encode-and-decode-base64-and-base64url-in-flutter-dart
      Codec<String, String> base64ToString = utf8.fuse(base64);

      // Parse response json/map into list of QuizQuestions
      List<QuizQuestion> parsedQuestions = [];
      for (var questionData in reponseMap['results']) {
        // Parse wrong answer list
        List<String> wrongAnswers = [];
        for (var answer in questionData['incorrect_answers']) {
          wrongAnswers.add(base64ToString.decode(answer));
        }

        // Parse data into quiz question, add it to our questions list
        QuizQuestion question = QuizQuestion(
            _stringToType(base64ToString.decode(questionData['type'])),
            _stringToDifficulty(
                base64ToString.decode(questionData['difficulty'])),
            _stringToCategory(base64ToString.decode(questionData['category'])),
            base64ToString.decode(questionData['question']),
            base64ToString.decode(questionData['correct_answer']),
            wrongAnswers);
        parsedQuestions.add(question);
      }

      return parsedQuestions;
      // TODO(spzappa): Error handling
    } finally {
      client.close();
    }
  }

  _printCodeMeaning(int responseCode) {
    String codeMeaning = switch (responseCode) {
      0 => 'Success',
      1 => 'No results (not enough questions for query)',
      2 => 'Invalid query parameter',
      3 => 'Session token not found',
      4 => 'Session token empty (all questions returned for query)',
      5 => 'Rate limit reached',
      _ => 'Unknown error'
    };
    print('API response: $codeMeaning');
  }

  /// **********************************************
  /// String-to-enum value conversion helper methods
  /// **********************************************

  QuestionType _stringToType(String text) {
    return switch (text) {
      'multiple' => QuestionType.multiple,
      'boolean' => QuestionType.boolean,
      _ => QuestionType.unknown
    };
  }

  QuestionDifficulty _stringToDifficulty(String text) {
    return switch (text) {
      'easy' => QuestionDifficulty.easy,
      'medium' => QuestionDifficulty.medium,
      'hard' => QuestionDifficulty.hard,
      _ => QuestionDifficulty.unknown
    };
  }

  QuestionCategory _stringToCategory(String text) {
    return switch (text) {
      'General Knowledge' => QuestionCategory.general,
      'Entertainment: Books' => QuestionCategory.books,
      'Entertainment: Film' => QuestionCategory.movies,
      'Entertainment: Music' => QuestionCategory.music,
      'Entertainment: Musicals & Theatres' => QuestionCategory.musicalTheater,
      'Entertainment: Television' => QuestionCategory.television,
      'Entertainment: Video Games' => QuestionCategory.videoGames,
      'Entertainment: Board Games' => QuestionCategory.boardGames,
      'Science & Nature' => QuestionCategory.scienceAndNature,
      'Science: Computers' => QuestionCategory.computers,
      'Science: Mathematics' => QuestionCategory.math,
      'Mythology' => QuestionCategory.mythology,
      'Sports' => QuestionCategory.sports,
      'Geography' => QuestionCategory.geography,
      'History' => QuestionCategory.history,
      'Politics' => QuestionCategory.politics,
      'Art' => QuestionCategory.art,
      'Celebrities' => QuestionCategory.celebrities,
      'Animals' => QuestionCategory.animals,
      'Vehicles' => QuestionCategory.vehicles,
      'Entertainment: Comics' => QuestionCategory.comics,
      'Science: Gadgets' => QuestionCategory.gadgets,
      'Entertainment: Japanese Anime & Manga' => QuestionCategory.animeAndManga,
      'Entertainment: Cartoon & Animations' =>
        QuestionCategory.cartoonsAndAnimation,
      _ => QuestionCategory.unknown
    };
  }
}
