import 'dart:convert';
import 'package:final_project/models/category.dart';
import 'package:final_project/models/difficulty.dart';
import 'package:final_project/models/question_type.dart';
import 'package:final_project/providers/question_provider.dart';
import 'package:http/http.dart' as http;

import 'package:final_project/models/quiz_question.dart';

/// Used to query our trivia API for quiz questions
class QuestionRetriever {
  //final String url; // the url/query used to get quiz questions from trivia API
  final QuestionProvider provider;
  late final String _queryUrl;

  /// Creates a QuestionRetriever which, when fetchAndUpdateQuestions() is
  /// called, will update the given provider with a list containing amount
  /// QuizQuestions, created from the results of a query to the trivia database.
  /// The given category, difficulty, and type are specified by their respective
  /// arguments.
  /// Paramters:
  /// - provider: the QuestionProvider to update on fetchAndUpdateQuestions()
  /// - amount: the number of question to retrieve
  /// - category: category of questions to retrieve (defaults to null, meaning
  ///   all categories are included in query result)
  /// - difficulty: difficulty of questions to retrieve (defaults to null,
  ///   meaning all difficulties are included)
  /// - type: type of questions to retrieve (defaults to null, meaning all types
  ///   are included)
  QuestionRetriever(this.provider,
      {required int amount,
      QuestionCategory? category,
      QuestionDifficulty? difficulty,
      QuestionType? type}) {
    // Translate parameters into appropriate text to append to query url.
    // A null parameter corresponds to 'any' for that attribute, which is the
    // API default if no value is provided for an attribute. These translations
    // also treat any unknown enum values like it would null.
    int? categoryId = _categoryToId(category);
    String categoryIdString = categoryId == null ? '' : '&category=$categoryId';
    String difficultyString =
        difficulty == null || difficulty == QuestionDifficulty.unknown
            ? ''
            : '&difficulty=${difficulty.name}';
    String typeString = type == null || type == QuestionType.unknown
        ? ''
        : '&type=${type.name}';

    // Note this uses the base64 encoding option from the API.
    _queryUrl =
        'https://opentdb.com/api.php?encode=base64&amount=$amount$categoryIdString$difficultyString$typeString';
  }

  /// Queries the trivia database with the query from this object, updating the
  /// provider with a parsed list of QuizQuestions returned by the API (if
  /// successful).
  fetchAndUpdateQuestions() async {
    var client = http.Client();
    try {
      // Send query and await response
      var response = await client.get(Uri.parse(_queryUrl));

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
        var correctAnswer =
            base64ToString.decode(questionData['correct_answer']);

        // Parse wrong answer list
        List<String> allAnswers = [correctAnswer];
        for (var answer in questionData['incorrect_answers']) {
          allAnswers.add(base64ToString.decode(answer));
        }
        allAnswers.shuffle();

        // Parse data into quiz question, add it to our questions list
        QuizQuestion question = QuizQuestion(
            _stringToType(base64ToString.decode(questionData['type'])),
            _stringToDifficulty(
                base64ToString.decode(questionData['difficulty'])),
            _stringToCategory(base64ToString.decode(questionData['category'])),
            base64ToString.decode(questionData['question']),
            correctAnswer,
            allAnswers);

        parsedQuestions.add(question);
      }

      // Update provider's question list (which also updates listeners)
      provider.updateQuestions(parsedQuestions);
    } catch (_) {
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
    print('Trivia API response: $codeMeaning');
  }

  // **********************************************
  // String-to-enum value conversion helper methods
  // **********************************************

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

  // Lookup category id correpsonding to the given cateogry.
  // The trivia API represents each category is represented by a number passed
  // to the 'category=' part of the query url.
  int? _categoryToId(QuestionCategory? category) {
    return switch (category) {
      QuestionCategory.general => 9,
      QuestionCategory.books => 10,
      QuestionCategory.movies => 11,
      QuestionCategory.music => 12,
      QuestionCategory.musicalTheater => 13,
      QuestionCategory.television => 14,
      QuestionCategory.videoGames => 15,
      QuestionCategory.boardGames => 16,
      QuestionCategory.scienceAndNature => 17,
      QuestionCategory.computers => 18,
      QuestionCategory.math => 19,
      QuestionCategory.mythology => 20,
      QuestionCategory.sports => 21,
      QuestionCategory.geography => 22,
      QuestionCategory.history => 23,
      QuestionCategory.politics => 24,
      QuestionCategory.art => 25,
      QuestionCategory.celebrities => 26,
      QuestionCategory.animals => 27,
      QuestionCategory.vehicles => 28,
      QuestionCategory.comics => 29,
      QuestionCategory.gadgets => 30,
      QuestionCategory.animeAndManga => 31,
      QuestionCategory.cartoonsAndAnimation => 32,
      QuestionCategory.unknown || null => null
    };
  }
}
