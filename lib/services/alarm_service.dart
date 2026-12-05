// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:audioplayers/audioplayers.dart';

/// Alarma al terminar cada fase. Sonido propio generado para el proyecto
/// (assets/sounds/alarm.wav), sin licencias de terceros.
class AlarmService {
  AlarmService() {
    _player.setReleaseMode(ReleaseMode.stop);
  }

  final AudioPlayer _player = AudioPlayer();

  Future<void> ring() async {
    await _player.stop();
    await _player.play(AssetSource('sounds/alarm.wav'), volume: 1.0);
  }

  Future<void> stop() => _player.stop();

  void dispose() => _player.dispose();
}
