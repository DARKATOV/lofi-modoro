// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter_test/flutter_test.dart';
import 'package:lofi_modoro/data/daily_thoughts.dart';
import 'package:lofi_modoro/data/music_sources.dart';
import 'package:lofi_modoro/state/pomodoro_controller.dart';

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

  group('parseMusicLink', () {
    test('YouTube Music con lista', () {
      final s = parseMusicLink(
        'https://music.youtube.com/watch?v=jfKfPfyJRdk&list=PLabcdefghijklmnop',
      )!;
      expect(s.provider, MusicProvider.youtube);
      expect(s.videoId, 'jfKfPfyJRdk');
      expect(s.playlistId, 'PLabcdefghijklmnop');
    });

    test('lista corta de YouTube', () {
      final s = parseMusicLink('https://www.youtube.com/playlist?list=PLHD44KRu8Ods')!;
      expect(s.playlistId, 'PLHD44KRu8Ods');
    });

    test('youtu.be y /live/', () {
      expect(parseMusicLink('https://youtu.be/jfKfPfyJRdk')!.videoId, 'jfKfPfyJRdk');
      expect(parseMusicLink('youtube.com/live/jfKfPfyJRdk')!.videoId, 'jfKfPfyJRdk');
    });

    test('Spotify lista, podcast y URI', () {
      final p = parseMusicLink(
        'https://open.spotify.com/intl-es/playlist/37i9dQZF1DWWQRwui0ExPn?si=abc',
      )!;
      expect(p.provider, MusicProvider.spotify);
      expect(p.embedUrl, startsWith('https://open.spotify.com/embed/playlist/37i9dQZF1DWWQRwui0ExPn'));
      expect(p.isPodcast, isFalse);
      final show = parseMusicLink('https://open.spotify.com/show/2hH5wXIG5SCCSxbcbKsyg8')!;
      expect(show.isPodcast, isTrue);
      expect(parseMusicLink('spotify:album:4AEoJIz3jMwwtIHzRawsli')!.embedUrl,
          contains('/embed/album/'));
    });

    test('código iframe de Spotify', () {
      final s = parseMusicLink(
        '<iframe style="border-radius:12px" src="https://open.spotify.com/embed/playlist/0vvXsWCC9xrXsKd4FyS8kM?utm_source=generator" width="100%"></iframe>',
      )!;
      expect(s.id, 'spotify:playlist:0vvXsWCC9xrXsKd4FyS8kM');
    });

    test('Apple Music y Apple Podcasts', () {
      final a = parseMusicLink(
        'https://music.apple.com/es/playlist/lo-fi-chill/pl.1d5ead185d8a4a9089f3b952770b762c',
      )!;
      expect(a.provider, MusicProvider.appleMusic);
      expect(a.embedUrl,
          'https://embed.music.apple.com/es/playlist/lo-fi-chill/pl.1d5ead185d8a4a9089f3b952770b762c');
      final p = parseMusicLink('https://podcasts.apple.com/es/podcast/la-ruina/id1234')!;
      expect(p.isPodcast, isTrue);
      expect(p.embedUrl, startsWith('https://embed.podcasts.apple.com/'));
    });

    test('Amazon Music: embed sí, enlace normal solo abrir', () {
      final e = parseMusicLink(
        'https://music.amazon.com/embed/B0FB2X29S2/?id=buw78Nut1c&marketplaceId=ATVPDKIKX0DER&musicTerritory=US',
      )!;
      expect(e.provider, MusicProvider.amazonMusic);
      expect(e.isEmbeddable, isTrue);
      final n = parseMusicLink('https://music.amazon.es/playlists/B0ABCDEF12')!;
      expect(n.isEmbeddable, isFalse);
    });

    test('URL del reproductor de YouTube', () {
      expect(parseMusicLink('https://www.youtube.com/playlist?list=PLHD44KRu8Ods')!.playerUrl,
          'https://www.youtube.com/embed/videoseries?list=PLHD44KRu8Ods&enablejsapi=1&rel=0&playsinline=1');
      expect(parseMusicLink('https://youtu.be/jfKfPfyJRdk')!.playerUrl,
          startsWith('https://www.youtube.com/embed/jfKfPfyJRdk?enablejsapi=1'));
    });

    test('rechaza basura', () {
      expect(parseMusicLink('hola'), isNull);
      expect(parseMusicLink('https://example.com/watch?v=jfKfPfyJRdk'), isNull);
    });

    test('fuentes por defecto: sin directos e IDs únicos', () {
      final ids = defaultSources.map((s) => s.id).toSet();
      expect(ids.length, defaultSources.length);
      // Las de YouTube son mezclas de un solo vídeo largo (videoId), no
      // listas de muchas canciones cortas (playlistId): dentro de una
      // lista, YouTube sigue cambiando de canción cada pocos minutos, así
      // que una lista no evita los cortes con publicidad igual que un
      // único vídeo largo.
      for (final s in defaultSources.where((s) => s.isYoutube)) {
        expect(s.videoId, isNotNull, reason: s.name);
        expect(s.playlistId, isNull, reason: s.name);
      }
      expect(defaultSources.where((s) => s.isPodcast).length, greaterThanOrEqualTo(5));
    });
  });

  group('Pensamiento del día', () {
    test('mismo pensamiento todo el día', () {
      expect(thoughtOfTheDay(DateTime(2026, 12, 5, 8)),
          thoughtOfTheDay(DateTime(2026, 12, 5, 23, 59)));
    });

    test('distinto cada día durante un año', () {
      var prev = thoughtOfTheDay(DateTime(2026, 1, 1));
      for (var i = 1; i < 366; i++) {
        final t = thoughtOfTheDay(DateTime(2026, 1, 1).add(Duration(days: i)));
        expect(t, isNot(prev));
        prev = t;
      }
    });

    test('recorre toda la lista antes de repetir', () {
      final seen = {
        for (var i = 0; i < dailyThoughts.length; i++)
          thoughtOfTheDay(DateTime(2027, 3, 1).add(Duration(days: i))),
      };
      expect(seen.length, dailyThoughts.length);
    });
  });
}
