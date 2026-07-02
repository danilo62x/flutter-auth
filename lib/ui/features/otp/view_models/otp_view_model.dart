import 'dart:async';

import 'package:flutter/foundation.dart';

/// Presentation state for the OTP verification screen (MVVM).
///
/// Owns the resend countdown. The timer is cancelled in [dispose] so tests and
/// route changes never leave a pending timer.
class OtpViewModel extends ChangeNotifier {
  OtpViewModel({int seconds = 42, this.length = 5}) : _secondsLeft = seconds {
    _startTimer();
  }

  final int length;
  int _secondsLeft;
  bool _isVerifying = false;
  Timer? _timer;

  int get secondsLeft => _secondsLeft;
  bool get canResend => _secondsLeft <= 0;
  bool get isVerifying => _isVerifying;

  /// `m:ss` formatted countdown, e.g. `0:38`.
  String get formatted {
    final minutes = _secondsLeft ~/ 60;
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 0) {
        timer.cancel();
        return;
      }
      _secondsLeft--;
      notifyListeners();
    });
  }

  void resend() {
    _secondsLeft = 42;
    _startTimer();
    notifyListeners();
  }

  Future<bool> verify(String code) async {
    _isVerifying = true;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return code.length >= 4;
    } finally {
      _isVerifying = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
