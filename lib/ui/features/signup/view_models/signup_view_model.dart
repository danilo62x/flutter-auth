import 'package:flutter/foundation.dart';

import 'package:auth/data/repositories/auth_repository.dart';
import 'package:auth/domain/models/password_strength.dart';

/// Presentation state for the sign-up screen (MVVM).
class SignupViewModel extends ChangeNotifier {
  SignupViewModel({
    required AuthRepository repository,
    String seedPassword = '',
    bool seedAccepted = false,
  })  : _repository = repository,
        _password = seedPassword,
        _acceptTerms = seedAccepted {
    _strength = PasswordStrength.of(seedPassword);
  }

  final AuthRepository _repository;

  String _password;
  late PasswordStrength _strength;
  bool _acceptTerms;
  bool _isLoading = false;
  String? _error;

  PasswordStrength get strength => _strength;
  bool get acceptTerms => _acceptTerms;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get canSubmit => _acceptTerms && !_isLoading;

  void updatePassword(String value) {
    _password = value;
    _strength = PasswordStrength.of(value);
    notifyListeners();
  }

  void toggleTerms(bool? value) {
    _acceptTerms = value ?? false;
    notifyListeners();
  }

  Future<bool> submit({required String name, required String email}) async {
    if (name.trim().isEmpty || email.trim().isEmpty || _password.isEmpty) {
      _error = 'Preencha todos os campos.';
      notifyListeners();
      return false;
    }
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.register(
        name: name.trim(),
        email: email.trim(),
        password: _password,
      );
      return true;
    } catch (_) {
      _error = 'Não foi possível criar a conta.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
