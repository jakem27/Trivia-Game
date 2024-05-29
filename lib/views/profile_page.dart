import 'dart:ui';
import 'package:final_project/providers/drawing_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'dart:typed_data';
import 'package:final_project/providers/profile_pic_provider.dart';
import 'package:final_project/views/palette.dart';
import 'package:final_project/views/draw_area.dart';

class ProfilePage extends StatefulWidget {
  final double width;
  final double height;

  const ProfilePage({
    super.key,
    required this.width,
    required this.height,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final GlobalKey _globalKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final profilePicProvider =
        Provider.of<ProfilePicProvider>(context, listen: false);

    final drawingProvider =
        Provider.of<DrawingProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile',
          semanticsLabel:
              'This is a screen where you can draw your profile picture. Hit the save button in the top right corner to exit anytime',
        ),
        actions: <Widget>[
          Semantics(
            label: 'Clear button',
            child: IconButton(
              onPressed: () => drawingProvider.clear(),
              icon: const Icon(
                Icons.close,
                semanticLabel: 'Clear Button',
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
            icon: const Icon(
              Icons.save,
              semanticLabel: 'Save and back button',
            ),
            onPressed: () async {
              await _captureAndSaveDrawing(profilePicProvider);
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

  Future<void> _captureAndSaveDrawing(
      ProfilePicProvider profilePicProvider) async {
    try {
      RenderRepaintBoundary boundary = _globalKey.currentContext!
          .findRenderObject() as RenderRepaintBoundary;
      var image = await boundary.toImage();
      ByteData? byteData = await image.toByteData(format: ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      profilePicProvider.updateProfilePic(newImage: pngBytes);
      debugPrint('Image saved to provider');
    } catch (e) {
      debugPrint('Error saving image: $e');
    }
  }
}
