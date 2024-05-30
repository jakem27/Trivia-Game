import 'dart:ui'; // Import for using dart:ui functionalities like ByteData
import 'package:final_project/providers/drawing_provider.dart'; // Import for DrawingProvider to manage drawing state
import 'package:flutter/material.dart'; // Import for Flutter Material package
import 'package:flutter/rendering.dart'; // Import for rendering-related functionalities
import 'package:flutter/services.dart'; // Import for system services like ByteData
import 'package:provider/provider.dart'; // Import for Provider package to manage state
import 'dart:typed_data'; // Import for using Uint8List
import 'package:final_project/providers/profile_pic_provider.dart'; // Import for ProfilePicProvider to manage profile picture state
import 'package:final_project/views/palette.dart'; // Import for Palette widget
import 'package:final_project/views/draw_area.dart'; // Import for DrawArea widget

class ProfilePage extends StatefulWidget {
  final double width; // Width of the drawing area
  final double height; // Height of the drawing area

  const ProfilePage({
    super.key,
    required this.width,
    required this.height,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Global key used to capture the drawing area as an image
  final GlobalKey _globalKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    // Access the ProfilePicProvider to manage profile picture state
    final profilePicProvider = Provider.of<ProfilePicProvider>(context, listen: false);
    // Access the DrawingProvider to manage drawing state
    final drawingProvider = Provider.of<DrawingProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile',
          semanticsLabel:
              'This is a screen where you can draw your profile picture. Hit the save button in the top right corner to exit anytime',
        ),
        actions: <Widget>[
          // Button to clear the drawing area
          Semantics(
            label: 'Clear button',
            child: IconButton(
              onPressed: () => drawingProvider.clear(), // Calls clear method in DrawingProvider
              icon: const Icon(
                Icons.close,
                semanticLabel: 'Clear Button',
              ),
            ),
          ),
          // Button to undo the last drawing action
          Semantics(
            label: 'Undo button',
            child: IconButton(
              onPressed: () => drawingProvider.undo(), // Calls undo method in DrawingProvider
              icon: const Icon(
                Icons.undo,
                semanticLabel: 'Undo Button',
              ),
            ),
          ),
          // Button to redo the last undone drawing action
          Semantics(
            label: 'Redo button',
            child: IconButton(
              onPressed: () => drawingProvider.redo(), // Calls redo method in DrawingProvider
              icon: const Icon(
                Icons.redo,
                semanticLabel: 'Redo Button',
              ),
            ),
          ),
          // Button to save the drawing and return to the previous screen
          IconButton(
            icon: const Icon(
              Icons.save,
              semanticLabel: 'Save and back button',
            ),
            onPressed: () async {
              await _captureAndSaveDrawing(profilePicProvider); // Captures and saves the drawing to ProfilePicProvider
              if(context.mounted) {
                Navigator.pop(context, true); // Returns to the previous screen with a true value
              }
            },
          ),
        ],
      ),
      // Drawer widget to display the Palette for color selection
      drawer: Drawer(
        child: Palette(context),
      ),
      // Center widget to center the drawing area on the screen
      body: Center(
        child: RepaintBoundary(
          key: _globalKey, // Key used for capturing the drawing area as an image
          child: DrawArea(width: widget.width, height: widget.height), // Drawing area widget with specified width and height
        ),
      ),
    );
  }

  // Function to capture the drawing and save it to the ProfilePicProvider
  Future<void> _captureAndSaveDrawing(ProfilePicProvider profilePicProvider) async {
    try {
      // Get the boundary of the drawing area
      RenderRepaintBoundary boundary = _globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      // Capture the image from the boundary
      var image = await boundary.toImage();
      // Convert the image to ByteData in PNG format
      ByteData? byteData = await image.toByteData(format: ImageByteFormat.png);
      // Convert ByteData to Uint8List
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      // Update the profile picture in the provider with the captured image
      profilePicProvider.updateProfilePic(newImage: pngBytes);
      debugPrint('Image saved to provider'); // Log success message
    } catch (e) {
      debugPrint('Error saving image: $e'); // Log error message if any exception occurs
    }
  }
}
