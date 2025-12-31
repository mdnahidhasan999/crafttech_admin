
import 'package:flutter/material.dart';

class AppSnackBar {
  static SnackBar _custom(String message, Color color, IconData icon) {
    return SnackBar(
      content: Row(
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
    );
  }

  static void show(
      BuildContext context,
      String message, {
        Color background = Colors.black87,
        IconData icon = Icons.info,
      }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      _custom(message, background, icon),
    );
  }

  static void success(BuildContext context, String message) {
    show(context, message, background: Colors.green, icon: Icons.check_circle);
  }

  static void error(BuildContext context, String message) {
    show(context, message, background: Colors.red, icon: Icons.error);
  }

  static void warning(BuildContext context, String message) {
    show(context, message,
        background: Colors.orange, icon: Icons.warning_rounded);
  }
}
