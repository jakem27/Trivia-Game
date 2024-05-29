import 'dart:convert';
import 'dart:io';
import 'package:final_project/helpers/api_lookups.dart';
import 'package:final_project/models/category.dart';
import 'package:final_project/models/difficulty.dart';
import 'package:final_project/models/question_type.dart';
import 'package:final_project/providers/question_provider.dart';
import 'package:http/http.dart' as http;
import 'package:final_project/models/quiz_question.dart';

/// Used to query the Open Trivia Database API (https://opentdb.com) and update
/// a QuestionProvider with the questions from those queries.
class QuestionRetriever {
  /// The code returned by the API when we don't get query results due to a rate
  /// limit. The API docs state we are limited to one query per 5 seconds per IP
  /// (but note we can keep requerying at a shorter interval and if we fail
  /// due to rate limit that doesn't reset the 5 second cooldown).
  static const _rateLimitCode = 5;

  /// The code returned by the API on a successful query.
  static const _successCode = 0;

  /// URL for getting a new session token.
  static const String _tokenRequestUrl =
      'https://opentdb.com/api_token.php?command=request';

  /// When we recieve a _rateLimitCode, how many milliseconds to wait before
  /// retrying API request.
  static const _rateLimitRetryRate = 500;

  /// Appended to the query url, a session token lets us request that we don't
  /// get any previously retrieved questions (since the token was created/reset).
  static String? _token;

  /// The QuestionProvider to update when new questions are fetched.
  final QuestionProvider _provider;

  /// URL containing the query parameters specified in the QuestionRetriever
  /// constructor. This doesn't include a session token (just query params).
  late final String _queryUrl;

  /// Creates a QuestionRetriever which, when fetchAndUpdateQuestions() is
  /// called, will update the given provider with a list containing amount
  /// QuizQuestions, created from the results of a query to the trivia database.
  /// The given category, difficulty, and type are specified by their respective
  /// arguments.
  /// Parameters:
  /// - provider: the QuestionProvider to update on fetchAndUpdateQuestions()
  /// - amount: number of question to retrieve (defaults to 10 and must be >0)
  /// - category: category of questions to retrieve (defaults to null, meaning
  ///   all categories are included in query result)
  /// - difficulty: difficulty of questions to retrieve (defaults to null,
  ///   meaning all difficulties are included)
  /// - type: type of questions to retrieve (defaults to null, meaning all types
  ///   are included)
  QuestionRetriever(this._provider,
      {int amount = 10,
      QuestionCategory? category,
      QuestionDifficulty? difficulty,
      QuestionType? type}) {
    if (amount <= 0) {
      throw const FormatException('amount must be >0');
    }
    _queryUrl = _createQueryUrl(amount, category, difficulty, type);
  }

  /// Queries the trivia database with the query from this object, updating the
  /// provider with a parsed list of QuizQuestions returned by the API (if
  /// successful). Will wait and requery when rate limit encountered. On non-
  /// rate-limit error, will set the provider question list to empty and will
  /// reset the token.
  /// Throws: Exception if API calling encountered non-rate-limit error. This
  /// should be caught and handled the loading screen that calls this method.
  fetchAndUpdateQuestions() async {
    var client = http.Client();
    // Append a session token to our query url (either the current token or a
    // new one if it's null)
    if (_token == null) {
      // Get a new token from the API
      _token = await _fetchToken();
      if (_token == null) {
        // We failed at getting a token
        _provider.updateQuestions([]);
        return Future.error(Exception('Failed API call (unable to get token)'));
      }
    }
    final String urlWithToken = '$_queryUrl&token=$_token';

    try {
      // Send query and get response
      var response = await client.get(Uri.parse(urlWithToken));
      var responseMap =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

      final int responseCode = responseMap['response_code'];

      // Check for rate limit response code - if so, wait then try query again
      if (responseCode == _rateLimitCode) {
        sleep(const Duration(milliseconds: _rateLimitRetryRate));
        return fetchAndUpdateQuestions();
      } else if (responseCode != _successCode) {
        resetQuestionRetrieverToken();
        _provider.updateQuestions([]);
        return Future.error(Exception('Failed API call'));
      }

      // Parse json to quiz questions and update provider's question list (which
      // also notifies listeners)
      _provider.updateQuestions(_parseQuestions(responseMap));
      //return true;
    } catch (_) {
      // Reset token and empty the provider's question list on failure.
      resetQuestionRetrieverToken();
      _provider.updateQuestions([]);
      return Future.error(Exception('Failed API call'));
    } finally {
      client.close();
    }
  }

  /// Retrieve and return a new session token from the trivia API. Will keep
  /// requerying on rate limit errors until success or non-rate-limit error.
  /// Returns: the newly fetched token, or null on retrieval failure.
  Future<String?> _fetchToken() async {
    var client = http.Client();
    try {
      // Request token and get response json map
      var response = await client.get(Uri.parse(_tokenRequestUrl));
      var responseMap =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

      final int responseCode = responseMap['response_code'];

      // The API is unclear as to whether fetching tokens is rate limited. It
      // appears to not be (at least there's no 5 second wait), but still check
      // and retry on rate limit response code.
      if (responseCode == _rateLimitCode) {
        sleep(const Duration(milliseconds: _rateLimitRetryRate));
        return _fetchToken();
      } else if (responseCode != _successCode) {
        return null;
      }

      return responseMap['token'];
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }

  /// Translate parameters into appropriate text to append to query url.
  /// A null parameter corresponds to 'any' for that attribute, which is the
  /// API default if no value is provided for an attribute. These translations
  /// also treat any .unknown enum values like it would null. Note this uses
  /// the base64 encoding option.
  /// Parameters:
  /// - amount: the number of questions to retrieve
  /// - category: the category of questions to retrieve
  /// - difficulty: the difficulty of questions to retrieve
  /// - type: the type of questions to retrieve
  /// Returns: URL which represents a call to the trivia API with all of the
  /// specified values.
  String _createQueryUrl(int amount, QuestionCategory? category,
      QuestionDifficulty? difficulty, QuestionType? type) {
    int? categoryId = categoryToId(category);
    String categoryIdString = categoryId == null ? '' : '&category=$categoryId';
    String difficultyString =
        difficulty == null || difficulty == QuestionDifficulty.unknown
            ? ''
            : '&difficulty=${difficulty.name}';
    String typeString = type == null || type == QuestionType.unknown
        ? ''
        : '&type=${type.name}';

    return 'https://opentdb.com/api.php?encode=base64&amount=$amount$categoryIdString$difficultyString$typeString';
  }

  /// Parses a base64-encoded json map of questions recieved from the trivia API
  /// call into a list of QuizQuestions.
  /// Parameters:
  /// - base64json: base64-encoded json map of questions from the trivia API
  /// Returns: parsed list of QuizQuestions
  List<QuizQuestion> _parseQuestions(Map<String, dynamic> base64json) {
    // Combine base64 and utf8 decoders into one - we create this so we can do
    // base64ToString.decode(x) instead of utf8.decode(base64.decode(x))
    Codec<String, String> base64ToString = utf8.fuse(base64);

    // Parse response json map into list of QuizQuestions
    List<QuizQuestion> parsedQuestions = [];
    for (var questionData in base64json['results']) {
      QuestionType type =
          stringToType(base64ToString.decode(questionData['type']));

      String correctAnswer =
          base64ToString.decode(questionData['correct_answer']);

      // Parse wrong answers + correct answer into one list. Conditionally parse on type
      // so we can have 'True' always before 'False' for boolean questions, but
      // multiple choice answers shuffled
      List<String> allAnswers;
      if (type == QuestionType.boolean) {
        allAnswers = ['True', 'False'];
        assert(allAnswers.contains(correctAnswer));
      } else {
        allAnswers = [correctAnswer];
        for (var answer in questionData['incorrect_answers']) {
          allAnswers.add(base64ToString.decode(answer));
        }
        allAnswers.shuffle();
      }

      // Parse data into quiz question, add it to our questions list
      QuizQuestion question = QuizQuestion(
          type,
          stringToDifficulty(base64ToString.decode(questionData['difficulty'])),
          stringToCategory(base64ToString.decode(questionData['category'])),
          base64ToString.decode(questionData['question']),
          correctAnswer,
          allAnswers);

      parsedQuestions.add(question);
    }
    return parsedQuestions;
  }
}

/// Reset the QuestionRetriever class's session token, allowing for previously
/// seen questions to be fetched again. This should be called at the end of each
/// trivia game.
void resetQuestionRetrieverToken() {
  QuestionRetriever._token =
      null; // Nullify token so fetchAndUpdateQuestions will get new token
}
