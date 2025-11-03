import 'package:flutter/material.dart';

/// Tappable app title used in AppBar. On tap it navigates back to the root route.
class AppTitle extends StatelessWidget {
  final String text;
  const AppTitle({Key? key, this.text = 'App Nghe Nhạc'}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 22,
          color: Colors.white,
        ),
      ),
    );
  }
}
