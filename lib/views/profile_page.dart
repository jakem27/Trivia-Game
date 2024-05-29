import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:final_project/providers/drawing_provider.dart';
import 'package:final_project/views/palette.dart';
import 'package:final_project/views/draw_area.dart';
import 'dart:typed_data';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';

class ProfilePage extends StatefulWidget {
  final double width;
  final double height;

  const ProfilePage({
    super.key,
    required this.width,
    required this.height,
  });

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final GlobalKey _globalKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final drawingProvider =
        Provider.of<DrawingProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile',
          semanticsLabel: 'This is a Drawing App',
        ),
        actions: <Widget>[
          Semantics(
            label: 'Clear button',
            child: IconButton(
              onPressed: () => drawingProvider.clear(),
              icon: const Icon(
                Icons.close,
                semanticLabel: 'Close Button',
              ),
            ),
          ),
          Semantics(
            label: 'Undo button',
            child: IconButton(
              onPressed: () => drawingProvider.undo(),
              icon: const Icon(
                Icons.undo,
                semanticLabel: 'Undo Button',
              ),
            ),
          ),
          Semantics(
            label: 'Redo button',
            child: IconButton(
              onPressed: () => drawingProvider.redo(),
              icon: const Icon(
                Icons.redo,
                semanticLabel: 'Redo Button',
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () async {
              await _captureAndSaveDrawing();
              Navigator.pop(
                  context, true); // return true to indicate the image is saved
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: Palette(context),
      ),
      body: Center(
        child: RepaintBoundary(
          key: _globalKey,
          child: DrawArea(width: widget.width, height: widget.height),
        ),
      ),
    );
  }

  Future<void> _captureAndSaveDrawing() async {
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
      debugPrint('Error capturing and saving drawing: $e');
    }
  }
}
