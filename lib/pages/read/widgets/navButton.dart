import 'package:flutter/material.dart';

import '../read_controller.dart';

Widget buildNavButton({
  required IconData icon,
  required String label,
  required VoidCallback onPressed,
  required ReadTheme theme,
  bool isRight = false,
}) {
  return GestureDetector(
    onTap: onPressed,
    child: Container(
      height: 44,
      decoration: BoxDecoration(
        color: theme.text.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.text.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isRight) const SizedBox(width: 4),
          Icon(icon, color: theme.text, size: 20),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: theme.text, fontSize: 14)),
          if (!isRight) const SizedBox(width: 4),
        ],
      ),
    ),
  );
}