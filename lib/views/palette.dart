import 'package:final_project/models/tools.dart';
import 'package:final_project/providers/drawing_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Palette extends StatelessWidget {
  Palette(BuildContext context, {super.key});
  double? screenHeight;
  double? screenWidth;

  // This class builds a palette for the drawing app. It is divided into two sections,
  // the top section is for choosing the drawing tool and the bottom half is for choosing
  // the color. When a user picks a color, the button for the color increases in size.
  // When a user chooses a tool, the tool is highlighted with the current color of the
  // provider.
  @override
  Widget build(BuildContext context) {
    screenHeight = MediaQuery.of(context).size.height;
    screenWidth = MediaQuery.of(context).size.width;
    return Consumer<DrawingProvider>(
      builder: (context, drawingProvider, unchangingChild) => ListView(
        scrollDirection: Axis.vertical,
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Tools and Colors',
              style: TextStyle(fontSize: 24),
              textAlign: TextAlign.center,
            ),
          ),
          const Divider(),
          _buildToolButton(
              name: 'Line',
              icon: Icons.timeline_sharp,
              tool: Tools.line,
              provider: drawingProvider),
          _buildToolButton(
              name: 'Stroke',
              icon: Icons.brush,
              tool: Tools.stroke,
              provider: drawingProvider),
          _buildToolButton(
              name: 'Oval',
              icon: Icons.circle,
              tool: Tools.oval,
              provider: drawingProvider),
          // Add missing tools here
          const Divider(),
          Semantics(
              label: 'Red color button',
              child: _buildColorButton('Red', Colors.red, drawingProvider)),
          Semantics(
              label: 'Green color button',
              child: _buildColorButton('Green', Colors.green, drawingProvider)),
          // Add more colors here
          Semantics(
              label: 'Blue color button',
              child: _buildColorButton('Blue', Colors.blue, drawingProvider)),
          Semantics(
              label: 'Black color button',
              child: _buildColorButton('Black', Colors.black, drawingProvider)),
          Semantics(
              label: 'Yellow color button',
              child:
                  _buildColorButton('Yellow', Colors.yellow, drawingProvider)),
          Semantics(
              label: 'Brown color button',
              child: _buildColorButton('Brown', Colors.brown, drawingProvider)),
          Semantics(
              label: 'Pink color button',
              child: _buildColorButton('Pink', Colors.pink, drawingProvider)),
          Semantics(
              label: 'Purple color button',
              child:
                  _buildColorButton('Purple', Colors.purple, drawingProvider)),
          Semantics(
              label: 'Teal color button',
              child: _buildColorButton('Teal', Colors.teal, drawingProvider))
        ],
      ),
    );
  }

  // This method allows the user to select the drawing tool using an InkWell widget. If the tool is already
  // selected, this tool is de-selected. The tool selected is highlighted in the current color of the provider
  // to help the user see which tool is selected.
  Widget _buildToolButton({
    required String name,
    required IconData icon,
    required Tools tool,
    required DrawingProvider provider,
  }) {
    return Semantics(
      label:
          '$name tool button. ${provider.toolSelected == tool ? 'Selected' : 'Not selected'}',
      child: InkWell(
        onTap: () {
          if (provider.toolSelected == Tools.none) {
            provider.toolSelected = tool;
          } else if (provider.toolSelected == tool) {
            provider.toolSelected = Tools.none;
          } else {
            provider.toolSelected = tool;
          }
        },
        child: Padding(
          padding: EdgeInsets.all(screenHeight! / 35),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 24.0,
                color: provider.toolSelected == tool
                    ? provider.colorSelected
                    : Colors.black,
              ),
              Text(
                name,
                style: TextStyle(
                  fontSize: 12.0,
                  color: provider.toolSelected == tool
                      ? provider.colorSelected
                      : Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // This method builds a single AnimatedContainer button for the user to select the color for drawing.
  // The default color selected is blue. Everytime the user selects a color, the button for the color enlarges
  // so that there's a clear distinction between that color and the rest.
  Widget _buildColorButton(String name, Color color, DrawingProvider provider) {
    return Semantics(
      label:
          '${name} color button. ${provider.colorSelected == color ? 'Selected' : 'Not selected'}',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        width: screenWidth! *
            0.7272727, // a manual calculation to fit the width of the palette.
        decoration: const BoxDecoration(color: Colors.transparent),
        transform: Matrix4.identity()
          ..scale(provider.colorSelected == color ? 1.2 : 0.8),
        child: InkWell(
          onTap: () {
            if (provider.colorSelected == Colors.blue) {
              provider.colorSelected = color;
            } else if (provider.colorSelected == color) {
              provider.colorSelected = color;
            } else {
              provider.colorSelected = color;
            }
          },
          child: Padding(
            padding: EdgeInsets.all(screenHeight! / 35),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.circle,
                  size: 24.0,
                  color: color,
                ),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 12.0,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
