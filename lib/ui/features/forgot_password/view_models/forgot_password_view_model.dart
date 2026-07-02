import 'package:flutter/foundation.dart';

import 'package:auth/data/repositories/auth_repository.dart';

/// Presentation state for the "forgot password" screen (MVVM).
class ForgotPasswordViewModel extends ChangeNotifier {
  ForgotPasswordViewModel({required AuthRepository repository})
      : _repository = repository;

  final AuthRepository _repository;

  bool _isLoading = false;
  bool _sent = false;
  String? _error;

  bool get isLoading => _isLoading;
  bool get sent => _sent;
  String? get error => _error;

  Future<bool> submit(String email) async {
    if (email.trim().isEmpty) {
      _error = 'Informe seu e-mail.';
      notifyListeners();
      return false;
    }
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.requestPasswordReset(email.trim());
      _sent = true;
      return true;
    } catch (_) {
      _error = 'Não foi possível enviar. Tente novamente.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
