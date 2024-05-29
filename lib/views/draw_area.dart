import 'package:flutter/material.dart';
import 'package:final_project/models/draw_area_state.dart';

class DrawArea extends StatefulWidget {
  const DrawArea({super.key, required this.width, required this.height});

  final double width, height;

  @override
  State<DrawArea> createState() => DrawAreaState();
}
