import 'package:auth/data/models/user_api_model.dart';
import 'package:auth/data/services/auth_api_service.dart';
import 'package:auth/domain/models/user.dart';

/// Single source of truth for the authenticated user.
///
/// The demo paths fabricate sessions so the template runs with no backend.
/// Swap each body for the commented lines to hit a real API.
class AuthRepository {
  AuthRepository({required AuthApiService api}) : _api = api;

  final AuthApiService _api;
  User? _current;

  User? get currentUser => _current;

  /// Underlying HTTP service, exposed for real backend wiring.
  AuthApiService get api => _api;

  /// Synchronous seed so ViewModels can render content without awaiting I/O
  /// (used by the "complete profile" screen and its screenshot).
  List<String> seedInterests() => const <String>[
        'Tecnologia',
        'Design',
        'Negócios',
        'Marketing',
        'Finanças',
        'Educação',
        'Saúde',
        'Viagens',
        'Esportes',
        'Música',
        'Fotografia',
        'Jogos',
      ];

  Future<User> login({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final model = UserApiModel(id: 'u1', fullName: _nameFromEmail(email), email: email);
    _current = model.toDomain();
    return _current!;

    // Real backend:
    // final model = await _api.login(email: email, password: password);
    // _current = model.toDomain();
    // return _current!;
  }

  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final model = UserApiModel(id: 'u2', fullName: name, email: email);
    _current = model.toDomain();
    return _current!;

    // Real backend:
    // final model = await _api.register(name: name, email: email, password: password);
  }

  Future<void> requestPasswordReset(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    // await _api.requestPasswordReset(email);
  }

  Future<bool> verifyCode({required String email, required String code}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return code.length >= 4;
    // return _api.verifyCode(email: email, code: code);
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    // await _api.resetPassword(email: email, code: code, newPassword: newPassword);
  }

  Future<User> completeProfile({
    required String name,
    required String phone,
    required List<String> interests,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final model = UserApiModel(
      id: _current?.id ?? 'u1',
      fullName: name,
      email: _current?.email ?? 'novo@email.com',
    );
    _current = model.toDomain();
    return _current!;

    // Real backend:
    // final model = await _api.updateProfile(
    //   id: _current!.id, name: name, phone: phone, interests: interests);
  }

  void logout() => _current = null;

  String _nameFromEmail(String email) {
    final base = email.split('@').first.replaceAll(RegExp(r'[._]'), ' ').trim();
    if (base.isEmpty) return 'Usuário';
    return base
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
