/// Pure domain helper that scores a password from 0 (empty) to 4 (strong).
///
/// Kept UI-agnostic on purpose: the presentation layer maps [score] to colors.
enum PasswordStrength {
  empty(0, 'Muito fraca'),
  weak(1, 'Fraca'),
  fair(2, 'Razoável'),
  good(3, 'Boa'),
  strong(4, 'Forte');

  const PasswordStrength(this.score, this.label);

  /// 0..4 — how many strength segments should be filled.
  final int score;

  /// Human readable label (pt-BR).
  final String label;

  /// Derives the strength from a raw [password].
  static PasswordStrength of(String password) {
    if (password.isEmpty) return PasswordStrength.empty;
    var score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(password)) score++;
    return PasswordStrength.values[password.isEmpty ? 0 : score.clamp(1, 4)];
  }
}
