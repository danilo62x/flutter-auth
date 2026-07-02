import 'package:flutter/foundation.dart';

import 'package:auth/data/repositories/auth_repository.dart';
import 'package:auth/domain/models/password_strength.dart';

/// Presentation state for the "new password" screen (MVVM).
class ResetPasswordViewModel extends ChangeNotifier {
  ResetPasswordViewModel({
    required AuthRepository repository,
    String seedPassword = '',
    String? seedConfirm,
  })  : _repository = repository,
        _password = seedPassword,
        _confirm = seedConfirm ?? seedPassword {
    _strength = PasswordStrength.of(seedPassword);
  }

  final AuthRepository _repository;

  String _password;
  String _confirm;
  late PasswordStrength _strength;
  bool _isLoading = false;
  String? _error;

  PasswordStrength get strength => _strength;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool get hasMinLength => _password.length >= 8;
  bool get hasUpper => RegExp(r'[A-Z]').hasMatch(_password);
  bool get hasNumber => RegExp(r'[0-9]').hasMatch(_password);
  bool get hasSpecial =>
      RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(_password);
  bool get passwordsMatch => _password.isNotEmpty && _password == _confirm;

  bool get canSubmit =>
      hasMinLength && hasUpper && hasNumber && passwordsMatch && !_isLoading;

  void updatePassword(String value) {
    _password = value;
    _strength = PasswordStrength.of(value);
    notifyListeners();
  }

  void updateConfirm(String value) {
    _confirm = value;
    notifyListeners();
  }

  Future<bool> submit() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.resetPassword(
        email: '',
        code: '',
        newPassword: _password,
      );
      return true;
    } catch (_) {
      _error = 'Não foi possível redefinir a senha.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
