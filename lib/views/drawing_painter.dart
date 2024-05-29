import 'dart:ui';

import 'package:final_project/models/draw_actions/draw_actions.dart';
import 'package:final_project/models/drawing.dart';
import 'package:final_project/providers/drawing_provider.dart';
import 'package:flutter/material.dart';

class DrawingPainter extends CustomPainter {
  final Drawing _drawing;
  final DrawingProvider _provider;

  DrawingPainter(DrawingProvider provider)
      : _drawing = provider.drawing,
        _provider = provider;

  // This method paints the drawing onto the canvas with the given size.
  // This method clips the canvas to the given size to ensure that drawing actions
  // do not extend beyond the boundaries. it iterates through all the draw actions in the
  // drawing provider and paints each action on the canvas. Finally, it paints
  // the pending action to show the live drawing in progress.
  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.clipRect(rect); // make sure we don't scribble outside the lines.

    final erasePaint = Paint()..blendMode = BlendMode.clear;
    canvas.drawRect(rect, erasePaint);

    for (final action in _provider.drawing.drawActions) {
      _paintAction(canvas, action, size);
    }

    _paintAction(canvas, _provider.pendingAction, size);
  }

  // This method paints the given drawAction onto the canvas. It determines the type of
  // DrawAction via switch statements and performs the appropriate painting operation
  // on the canvas.
  void _paintAction(Canvas canvas, DrawAction action, Size size) {
    final Rect rect = Offset.zero & size;
    final erasePaint = Paint()..blendMode = BlendMode.clear;

    switch (action) {
      case NullAction _:
        break;
      case ClearAction _:
        canvas.drawRect(rect, erasePaint);
        break;
      case LineAction lineAction:
        final paint = Paint()
          ..color = lineAction.color
          ..strokeWidth = 2;
        canvas.drawLine(lineAction.point1, lineAction.point2, paint);
        break;
      case OvalAction ovalAction:
        final paint = Paint()
          ..color = ovalAction.color
          ..strokeWidth = 2;
        canvas.drawOval(
            Rect.fromPoints(ovalAction.start, ovalAction.end), paint);
      case StrokeAction strokeAction:
        final paint = Paint()
          ..color = strokeAction.color
          ..strokeWidth = 2;
        canvas.drawPoints(PointMode.points, strokeAction.points, paint);
      default:
        throw UnimplementedError('Action not implemented: $action');
    }
  }

  // The covariant keyword in Dart is used to relax the restrictions on parameter
  // types when overriding methods in subclasses. The @override annotation is legal
  // because it overrides the shouldRepaint method from the superclass CustomPainter.
  // The use of covariant in the method signature allows the parameter type
  // of the oldDelegate parameter to be a subtype of CustomPainter, specifically
  // DrawingPainter, without violating the method signature required by the superclass.
  @override
  bool shouldRepaint(covariant DrawingPainter oldDelegate) {
    return oldDelegate._drawing != _drawing;
  }
}
