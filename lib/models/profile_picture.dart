import 'package:flutter/material.dart';

class ProfilePicture extends StatelessWidget {
  final ImageProvider image;
  final VoidCallback onPressed;

  const ProfilePicture(
      {super.key, required this.image, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: ClipOval(
        child: Container(
          width: 100.0,
          height: 100.0,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: image,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}
