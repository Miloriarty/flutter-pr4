import 'package:flutter/material.dart';

class PasswordStrength {
  final String label;
  final Color color;
  final double value;

  const PasswordStrength(this.label, this.color, this.value);

  static PasswordStrength of(String password) {
    var score = 0;
    if (password.length >= 12) score++;
    if (password.length >= 20) score++;
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^a-zA-Z0-9]').hasMatch(password)) score++;

    if (score <= 2) return const PasswordStrength('Слабый', Colors.red, 0.33);
    if (score <= 4) return const PasswordStrength('Средний', Colors.orange, 0.66);
    return const PasswordStrength('Надёжный', Colors.green, 1);
  }
}
