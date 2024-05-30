import 'package:final_project/providers/question_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:final_project/providers/score_provider.dart';
import 'package:final_project/providers/drawing_provider.dart';
import 'package:final_project/providers/profile_pic_provider.dart';
import 'package:final_project/views/main_screen.dart';

void main() {
  const drawAreaWidth = 400.0;
  const drawAreaHeight = 400.0;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ScoreProvider()),
        ChangeNotifierProvider(
            create: (_) =>
                DrawingProvider(width: drawAreaWidth, height: drawAreaHeight)),
        ChangeNotifierProvider(create: (_) => ProfilePicProvider()),
        ChangeNotifierProvider(create: (_) => QuestionProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const MainScreen(),
      routes: {
        '/home': (context) => const MainScreen(),
      },
    );
  }
}
