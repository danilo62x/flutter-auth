import 'package:flutter/foundation.dart';

import 'package:auth/data/repositories/auth_repository.dart';

/// Presentation state for the "complete profile" screen (MVVM).
///
/// Interests are seeded synchronously from the repository so the screen (and
/// its screenshot) renders with content.
class CompleteProfileViewModel extends ChangeNotifier {
  CompleteProfileViewModel({required AuthRepository repository})
      : _repository = repository {
    _interests = repository.seedInterests();
  }

  final AuthRepository _repository;

  late final List<String> _interests;
  final Set<String> _selected = <String>{'Design', 'Tecnologia', 'Fotografia'};
  bool _notifications = true;
  bool _isLoading = false;

  List<String> get interests => _interests;
  Set<String> get selected => _selected;
  int get selectedCount => _selected.length;
  bool get notifications => _notifications;
  bool get isLoading => _isLoading;

  bool isSelected(String interest) => _selected.contains(interest);

  void toggleInterest(String interest) {
    if (_selected.contains(interest)) {
      _selected.remove(interest);
    } else {
      _selected.add(interest);
    }
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    _notifications = value;
    notifyListeners();
  }

  Future<bool> submit({required String name, required String phone}) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.completeProfile(
        name: name.trim(),
        phone: phone.trim(),
        interests: _selected.toList(),
      );
      return true;
    } catch (_) {
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
