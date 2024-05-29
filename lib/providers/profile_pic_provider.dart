import 'dart:typed_data';

import 'package:flutter/material.dart';

class ProfilePicProvider extends ChangeNotifier {
  Uint8List? _imageData;

  Uint8List? get profilePic => _imageData;

  void updateProfilePic({required Uint8List newImage}) {
    _imageData = newImage;
    notifyListeners();
  }

  void removeProfilePic() {
    _imageData = null;
    notifyListeners();
  }
}
