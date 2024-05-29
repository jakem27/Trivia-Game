import 'package:flutter/material.dart';

import '../models/draw_actions/draw_actions.dart';
import '../models/drawing.dart';
import '../models/tools.dart';

class DrawingProvider extends ChangeNotifier {
  Drawing?
      _drawing; // used to create a cached drawing via replay of past actions
  DrawAction _pendingAction = NullAction();
  Tools _toolSelected = Tools.none;
  Color _colorSelected = Colors.blue;

  final List<DrawAction> _pastActions;
  final List<DrawAction> _futureActions;

  final double width;
  final double height;

  DrawingProvider({required this.width, required this.height})
      : _pastActions = [],
        _futureActions = [];

  Drawing get drawing {
    if (_drawing == null) {
      _createCachedDrawing();
    }
    return _drawing!;
  }

  // This method is a setter for the _pendingAction field. It sets
  // pendingAction to the specified DrawAction and acts a cue for Flutter
  // for the next action to be drawn.
  set pendingAction(DrawAction action) {
    _pendingAction = action;
    _invalidateAndNotify();
  }

  DrawAction get pendingAction => _pendingAction;

  // This method sets the drawing tool to the one passed in to the setter.
  // This allows a user to instantly shift between drawing tools.
  set toolSelected(Tools aTool) {
    _toolSelected = aTool;
    _invalidateAndNotify();
  }

  Tools get toolSelected => _toolSelected;

  // This method sets the color of the drawing to a new color passed into the setter.
  // This allows users to seamlessly shift between colors.
  // We call this method everytime we pick a new color from the Paletter,
  set colorSelected(Color color) {
    _colorSelected = color;
    _invalidateAndNotify();
  }

  Color get colorSelected => _colorSelected;

  // This method returns a cached drawing containing all the actions from pastActions
  // or all the actions since the last ClearAction in pastActions.
  _createCachedDrawing() {
    int lastClearAction = _pastActions.indexOf(ClearAction());
    if (lastClearAction == -1) {
      _drawing = Drawing(_pastActions, width: width, height: height);
    } else {
      _drawing = Drawing(_pastActions.sublist(lastClearAction),
          width: width, height: height);
    }
  }

  // This method sets the _drawing field to null. It means that everytime
  // it is the called, the current drawing is set to null, and whenever a user
  // tries to draw again, a new drawing is started. It also notifies Listeners,
  // informing all Consumers of the Provider of the drawing changes.
  _invalidateAndNotify() {
    _drawing = null;
    notifyListeners();
  }

  // This method adds a Drawing to our list of DrawingActions. Everytime we
  // add something, we clear the redo stack.
  add(DrawAction action) {
    // Push to pastActions
    if (_pastActions.isNotEmpty && _pastActions.last == ClearAction()) {
      _pastActions.clear();
      _pastActions.addAll(_futureActions);
    }
    _pastActions.add(action);
    _futureActions.clear();
    _invalidateAndNotify();
  }

  // This method undo's any change a user makes. If they accidentally clear their drawing,
  // this method handles undoing that by popping actions from pastActions and pushing them
  // onto futureActions
  undo() {
    if (_pastActions.isNotEmpty) {
      debugPrint(_pastActions.last.toString());
      if (_pastActions.last is ClearAction) {
        debugPrint('Pressed undo after clear, step 1');
        int lastNonClear = _futureActions.length - 1;
        debugPrint('Last non-clear: $lastNonClear');
        while (lastNonClear >= 0 &&
            _futureActions.elementAt(lastNonClear) == ClearAction()) {
          lastNonClear -= 1;
        }
        _pastActions.addAll(_futureActions.sublist(0, lastNonClear + 1));
        debugPrint('Past actions after clear: ${_pastActions.toString()}');
        _futureActions.clear();
        _futureActions.add(ClearAction());
      } else {
        _futureActions.add(_pastActions.last);
        _pastActions.removeLast();
      }
    }
    _invalidateAndNotify();
  }

  // This method redo's an undo action. However, pressing this button
  // is redundant when something has been drawn after pressing the undo button.
  redo() {
    // Pop off from futureActions and push to pastActions
    if (_futureActions.isNotEmpty) {
      _pastActions.add(_futureActions.removeLast());
    }
    _invalidateAndNotify();
  }

  // This method clears all the drawings from the canvas by clearing out the
  // undo stack. However, this action is undo-able and on tapping the undo button,
  // one can revert back to the pre-clea() canvas.
  clear() {
    _futureActions.clear();
    _futureActions.addAll(_pastActions);
    _pastActions.clear();
    _pastActions.add(ClearAction());
    debugPrint(_futureActions.toString());
    debugPrint(_pastActions.toString());
    _invalidateAndNotify();
  }
}
