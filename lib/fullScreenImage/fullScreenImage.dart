import 'dart:io';
import 'package:flutter/material.dart';

class FullScreenImagePage extends StatelessWidget {
  final File image;

  const FullScreenImagePage({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // full screen with black background
      body: GestureDetector(
        onTap: () => Navigator.pop(context), // tap anywhere to close
        child: Center(
          child: Hero(
            tag: "profileImage",
            child: Image.file(image), // display full image
          ),
        ),
      ),
    );
  }
}
