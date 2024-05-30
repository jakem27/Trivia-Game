import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:final_project/models/draw_actions/draw_actions.dart';
import 'package:final_project/models/tools.dart';
import 'package:final_project/providers/drawing_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:final_project/views/draw_area.dart';
import 'package:final_project/views/drawing_painter.dart';

class DrawAreaState extends State<DrawArea> {
  // GlobalKey to capture the state of the CustomPaint widget
  final GlobalKey _globalKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: _globalKey,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Consumer<DrawingProvider>(
          builder: (context, drawingProvider, unchangingChild) {
            // CustomPaint widget to draw on canvas
            return CustomPaint(
              size: Size(widget.width, widget.height),
              painter: DrawingPainter(drawingProvider),
              child: GestureDetector(
                  // Gesture detection for drawing actions
                  onPanStart: (details) => _panStart(details, drawingProvider),
                  onPanUpdate: (details) =>
                      _panUpdate(details, drawingProvider),
                  onPanEnd: (details) => _panEnd(details, drawingProvider),
                  child: Semantics(
                    // Accessibility semantics
                    label: 'This is the drawing canvas. It is black in color.',
                    child: Container(
                        width: widget.width,
                        height: widget.height,
                        color: Colors.transparent,
                        child: unchangingChild),
                  )),
            );
          },
        ),
      ),
    );
  }

  // Method to handle start of drawing action
  void _panStart(DragStartDetails details, DrawingProvider drawingProvider) {
    final currentTool = drawingProvider.toolSelected;

    switch (currentTool) {
      case Tools.none:
        drawingProvider.pendingAction = NullAction();
        break;
      case Tools.line:
        drawingProvider.pendingAction = LineAction(
          details.localPosition,
          details.localPosition,
          drawingProvider.colorSelected,
        );
        break;
      case Tools.oval:
        drawingProvider.pendingAction = OvalAction(details.localPosition,
            details.localPosition, drawingProvider.colorSelected);
      case Tools.stroke:
        drawingProvider.pendingAction = StrokeAction(
            [details.localPosition], drawingProvider.colorSelected);
      default:
        throw UnimplementedError('Tool not implemented: $currentTool');
    }
  }

  // Method to handle ongoing drawing action
  void _panUpdate(DragUpdateDetails details, DrawingProvider drawingProvider) {
    final currentTool = drawingProvider.toolSelected;

    switch (currentTool) {
      case Tools.none:
        break;
      case Tools.line:
        final pendingAction = drawingProvider.pendingAction as LineAction;
        drawingProvider.pendingAction = LineAction(
          pendingAction.point1,
          details.localPosition,
          pendingAction.color,
        );
      case Tools.oval:
        final pendingAction = drawingProvider.pendingAction as OvalAction;
        drawingProvider.pendingAction = OvalAction(
            pendingAction.start, details.localPosition, pendingAction.color);
        break;
      case Tools.stroke:
        final pendingAction = drawingProvider.pendingAction as StrokeAction;
        pendingAction.points.add(details.localPosition);
        drawingProvider.pendingAction =
            StrokeAction(pendingAction.points, pendingAction.color);
      default:
        throw UnimplementedError('Tool not implemented: $currentTool');
    }
  }

  // Method to handle end of drawing action
  void _panEnd(DragEndDetails details, DrawingProvider drawingProvider) {
    final currentTool = drawingProvider.toolSelected;
    switch (currentTool) {
      case Tools.none:
        break;
      case Tools.line:
        final pendingAction = drawingProvider.pendingAction as LineAction;
        drawingProvider.add(pendingAction);
      case Tools.oval:
        final pendingAction = drawingProvider.pendingAction as OvalAction;
        drawingProvider.add(pendingAction);
      case Tools.stroke:
        final pendingAction = drawingProvider.pendingAction as StrokeAction;
        drawingProvider.add(pendingAction);
      default:
        throw UnimplementedError('Tool not implemented: $currentTool');
    }
    drawingProvider.pendingAction = NullAction();
  }

  // Method to save the drawing as an image
  Future<void> saveDrawing() async {
    try {
      RenderRepaintBoundary boundary = _globalKey.currentContext!
          .findRenderObject() as RenderRepaintBoundary;
      var image = await boundary.toImage();
      ByteData? byteData = await image.toByteData(format: ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/profile_pic.png';
      final imgFile = File(path);
      await imgFile.writeAsBytes(pngBytes);
      debugPrint('Image saved to $path');
    } catch (e) {
      debugPrint('Error saving image: $e');
    }
  }
}
