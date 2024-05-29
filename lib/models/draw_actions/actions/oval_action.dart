import 'package:flutter/material.dart';

import '../draw_actions.dart';

// Used to represent a line segment drawn by the user
class OvalAction extends DrawAction {
  final Offset start;
  final Offset end;
  final Color color;

  OvalAction(this.start, this.end, this.color);
}
