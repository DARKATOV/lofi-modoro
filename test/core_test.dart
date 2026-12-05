// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter_test/flutter_test.dart';
import 'package:lofi_pomodoro/data/lofi_stations.dart';
import 'package:lofi_pomodoro/state/pomodoro_controller.dart';

void main() {
  group('PomodoroController', () {
    test('empieza en foco con 25 min', () {
      final c = PomodoroController(null);
      expect(c.phase, PomodoroPhase.focus);
      expect(c.remaining, const Duration(minutes: 25));
    });

    test('cicla foco → corto y cada 4 focos → largo', () {
      final c = PomodoroController(null);
      for (var i = 1; i <= 4; i++) {
        c.skip(); // termina foco
        expect(
          c.phase,
          i == 4 ? PomodoroPhase.longBreak : PomodoroPhase.shortBreak,
        );
        c.skip(); // termina descanso
        expect(c.phase, PomodoroPhase.focus);
      }
    });

    test('al agotarse el tiempo avisa del fin de fase', () {
      var now = DateTime(2026, 1, 1, 10);
      final c = PomodoroController(null, clock: () => now);
      PomodoroPhase? finished;
      c.onPhaseFinished = (p) => finished = p;
      c.start();
      now = now.add(const Duration(minutes: 25, seconds: 1));
      c.tick();
      expect(finished, PomodoroPhase.focus);
      expect(c.phase, PomodoroPhase.shortBreak);
      expect(c.isRunning, isFalse);
    });

    test('formatDuration', () {
      expect(formatDuration(const Duration(minutes: 5)), '05:00');
      expect(formatDuration(const Duration(seconds: 61)), '01:01');
    });
  });

  group('parseYoutubeLink', () {
    test('YouTube Music con lista', () {
      final s = parseYoutubeLink(
        'https://music.youtube.com/watch?v=jfKfPfyJRdk&list=PLabcdefghijklmnop',
      )!;
      expect(s.videoId, 'jfKfPfyJRdk');
      expect(s.playlistId, 'PLabcdefghijklmnop');
    });

    test('playlist suelta', () {
      final s = parseYoutubeLink(
        'https://music.youtube.com/playlist?list=PLabcdefghijklmnop',
      )!;
      expect(s.videoId, isNull);
      expect(s.playlistId, 'PLabcdefghijklmnop');
    });

    test('youtu.be y /live/', () {
      expect(parseYoutubeLink('https://youtu.be/jfKfPfyJRdk')!.videoId,
          'jfKfPfyJRdk');
      expect(parseYoutubeLink('youtube.com/live/jfKfPfyJRdk')!.videoId,
          'jfKfPfyJRdk');
    });

    test('rechaza basura', () {
      expect(parseYoutubeLink('hola'), isNull);
      expect(parseYoutubeLink('https://example.com/watch?v=jfKfPfyJRdk'), isNull);
    });
  });
}
