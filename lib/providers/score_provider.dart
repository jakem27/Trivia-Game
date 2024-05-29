import 'package:flutter/material.dart';

class ScoreProvider extends ChangeNotifier {
  int _streakHighscore = 0;
  int _speedHighscore = 0;

  int get streakHighscore => _streakHighscore;
  int get speedHighscore => _speedHighscore;

  void updateStreakHighscore({required int newScore}) {
    if (newScore > _streakHighscore) {
      _streakHighscore = newScore;
    }
    notifyListeners();
  }

  void updateSpeedHighscore({required int newScore}) {
    if (newScore > _speedHighscore) {
      _speedHighscore = newScore;
    }
    notifyListeners();
  }

  void resetScores() {
    _speedHighscore = 0;
    _streakHighscore = 0;
    notifyListeners();
  }
}
