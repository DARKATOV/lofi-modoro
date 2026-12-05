// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PomodoroPhase { focus, shortBreak, longBreak }

extension PomodoroPhaseLabel on PomodoroPhase {
  String get label => switch (this) {
        PomodoroPhase.focus => 'Foco',
        PomodoroPhase.shortBreak => 'Descanso corto',
        PomodoroPhase.longBreak => 'Descanso largo',
      };
}

/// Lógica del temporizador. Calcula el tiempo restante contra una hora de fin
/// (no contando ticks) para que no se desfase si el navegador ralentiza la
/// pestaña en segundo plano.
class PomodoroController extends ChangeNotifier {
  PomodoroController(this._prefs, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now {
    focusMinutes = _prefs?.getInt(_kFocus) ?? 25;
    shortBreakMinutes = _prefs?.getInt(_kShort) ?? 5;
    longBreakMinutes = _prefs?.getInt(_kLong) ?? 15;
    sessionsBeforeLongBreak = _prefs?.getInt(_kEvery) ?? 4;
    autoPlayMusic = _prefs?.getBool(_kAutoMusic) ?? true;
    _remaining = durationOf(_phase);
  }

  static const _kFocus = 'pomo.focus';
  static const _kShort = 'pomo.short';
  static const _kLong = 'pomo.long';
  static const _kEvery = 'pomo.every';
  static const _kAutoMusic = 'pomo.autoMusic';

  final SharedPreferences? _prefs;
  final DateTime Function() _clock;

  late int focusMinutes;
  late int shortBreakMinutes;
  late int longBreakMinutes;
  late int sessionsBeforeLongBreak;
  late bool autoPlayMusic;

  PomodoroPhase _phase = PomodoroPhase.focus;
  late Duration _remaining;
  DateTime? _endsAt;
  Timer? _ticker;
  int _completedFocus = 0;

  /// Se llama cuando una fase termina sola (no al saltarla a mano).
  void Function(PomodoroPhase finished)? onPhaseFinished;

  PomodoroPhase get phase => _phase;
  Duration get remaining => _remaining;
  bool get isRunning => _endsAt != null;
  int get completedFocusSessions => _completedFocus;

  double get progress {
    final total = durationOf(_phase).inMilliseconds;
    if (total == 0) return 0;
    return 1 - (_remaining.inMilliseconds / total).clamp(0.0, 1.0);
  }

  Duration durationOf(PomodoroPhase p) => Duration(
        minutes: switch (p) {
          PomodoroPhase.focus => focusMinutes,
          PomodoroPhase.shortBreak => shortBreakMinutes,
          PomodoroPhase.longBreak => longBreakMinutes,
        },
      );

  void start() {
    if (isRunning) return;
    _endsAt = _clock().add(_remaining);
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => tick());
    notifyListeners();
  }

  void pause() {
    if (!isRunning) return;
    tick();
    _ticker?.cancel();
    _ticker = null;
    _endsAt = null;
    notifyListeners();
  }

  void toggle() => isRunning ? pause() : start();

  void reset() {
    _stop();
    _remaining = durationOf(_phase);
    notifyListeners();
  }

  void skip() => _advance(finishedNaturally: false);

  void selectPhase(PomodoroPhase p) {
    _stop();
    _phase = p;
    _remaining = durationOf(p);
    notifyListeners();
  }

  @visibleForTesting
  void tick() {
    final end = _endsAt;
    if (end == null) return;
    final left = end.difference(_clock());
    if (left <= Duration.zero) {
      _advance(finishedNaturally: true);
    } else {
      _remaining = left;
      notifyListeners();
    }
  }

  void _advance({required bool finishedNaturally}) {
    final finished = _phase;
    _stop();
    if (finished == PomodoroPhase.focus) {
      _completedFocus++;
      _phase = _completedFocus % sessionsBeforeLongBreak == 0
          ? PomodoroPhase.longBreak
          : PomodoroPhase.shortBreak;
    } else {
      _phase = PomodoroPhase.focus;
    }
    _remaining = durationOf(_phase);
    notifyListeners();
    if (finishedNaturally) onPhaseFinished?.call(finished);
  }

  void _stop() {
    _ticker?.cancel();
    _ticker = null;
    _endsAt = null;
  }

  void updateSettings({
    required int focus,
    required int shortBreak,
    required int longBreak,
    required int every,
    required bool autoMusic,
  }) {
    focusMinutes = focus;
    shortBreakMinutes = shortBreak;
    longBreakMinutes = longBreak;
    sessionsBeforeLongBreak = every;
    autoPlayMusic = autoMusic;
    _prefs?.setInt(_kFocus, focus);
    _prefs?.setInt(_kShort, shortBreak);
    _prefs?.setInt(_kLong, longBreak);
    _prefs?.setInt(_kEvery, every);
    _prefs?.setBool(_kAutoMusic, autoMusic);
    if (!isRunning) _remaining = durationOf(_phase);
    notifyListeners();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}

String formatDuration(Duration d) {
  final total = (d.inMilliseconds / 1000).ceil();
  final m = (total ~/ 60).toString().padLeft(2, '0');
  final s = (total % 60).toString().padLeft(2, '0');
  return '$m:$s';
}
