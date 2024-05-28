import 'package:final_project/models/category.dart';
import 'package:final_project/models/difficulty.dart';
import 'package:final_project/models/question_type.dart';

// *******************************************************************
// Helper methods for converting to/from responses from the trivia API
// *******************************************************************

/// Lookup the meaning of the response code from a trivia API call.
/// Parameters:
/// - responseCode: the response code from a call to the trivia API
/// Returns: String description of responseCode
String lookupCode(int responseCode) {
  return switch (responseCode) {
    0 => 'Success',
    1 => 'No results (not enough questions for query)',
    2 => 'Invalid query parameter',
    3 => 'Session token not found',
    4 => 'Session token empty (all questions returned for query)',
    5 => 'Rate limit reached',
    _ => 'Unknown error'
  };
}

/// Convert text from a trivia API call to its respective QuestionType.
/// Parameters:
/// - type: text representation of a question type (returned by the API)
/// Returns: QuestionType interpretation of type
QuestionType stringToType(String type) {
  return switch (type) {
    'multiple' => QuestionType.multiple,
    'boolean' => QuestionType.boolean,
    _ => QuestionType.unknown
  };
}

/// Convert difficulty from a trivia API call to its respective
/// QuestionDifficulty.
/// Parameters:
/// - diff: text representation of a question difficulty (returned by the API)
/// Returns: QuestionDifficulty interpretation of diff
QuestionDifficulty stringToDifficulty(String diff) {
  return switch (diff) {
    'easy' => QuestionDifficulty.easy,
    'medium' => QuestionDifficulty.medium,
    'hard' => QuestionDifficulty.hard,
    _ => QuestionDifficulty.unknown
  };
}

/// Convert category from a trivia API call to its respective QuestionCategory.
/// Parameters:
/// - diff: text representation of a question category (returned by the API)
/// Returns: QuestionCategoryinterpretation of category
QuestionCategory stringToCategory(String category) {
  return switch (category) {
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

/// Lookup category id correpsonding to the given cateogry. When querying, the
/// trivia API represents each category as a number passed to the 'category='
/// part of the query url.
/// Parameters:
/// - category: the QuestionCategory to lookup
/// Returns: the integer category id the API assigns to the corresponding
/// category. QuestionCategory.unknown and null are interpreted as 'any'
/// category, and will return null (the API should exclude the 'category='
/// query parameter in this case).
int? categoryToId(QuestionCategory? category) {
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
