// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter_test/flutter_test.dart';
import 'package:lofi_modoro/data/music_sources.dart';
import 'package:lofi_modoro/state/music_controller.dart';

void main() {
  group('MusicSource.isTrack (issue #20)', () {
    test('un vídeo suelto de YouTube es pista corta', () {
      final s = parseMusicLink('https://youtu.be/jfKfPfyJRdk')!;
      expect(s.isTrack, isTrue);
    });

    test('una lista de YouTube no es pista corta', () {
      final s =
          parseMusicLink('https://www.youtube.com/playlist?list=PLHD44KRu8Ods')!;
      expect(s.isTrack, isFalse);
    });

    test('un vídeo dentro de una lista no es pista corta', () {
      final s = parseMusicLink(
        'https://music.youtube.com/watch?v=jfKfPfyJRdk&list=PLabcdefghijklmnop',
      )!;
      expect(s.isTrack, isFalse);
    });

    test('una canción suelta de Spotify es pista corta', () {
      final s = parseMusicLink('spotify:track:4u7EnebtmKWzUH433cf5Qv')!;
      expect(s.isTrack, isTrue);
    });

    test('una lista, álbum o podcast de Spotify no es pista corta', () {
      final playlist = parseMusicLink(
        'https://open.spotify.com/playlist/37i9dQZF1DWWQRwui0ExPn',
      )!;
      expect(playlist.isTrack, isFalse);
      final show = parseMusicLink(
        'https://open.spotify.com/show/2hH5wXIG5SCCSxbcbKsyg8',
      )!;
      expect(show.isTrack, isFalse);
    });

    test('una canción suelta de Apple Music es pista corta', () {
      final s = parseMusicLink(
        'https://music.apple.com/es/song/alguna-cancion/1234567890',
      )!;
      expect(s.isTrack, isTrue);
    });

    test('una lista de Apple Music no es pista corta', () {
      final s = parseMusicLink(
        'https://music.apple.com/es/playlist/lo-fi-chill/pl.1d5ead185d8a4a9089f3b952770b762c',
      )!;
      expect(s.isTrack, isFalse);
    });
  });

  group('MusicController.addCustom solo acepta listas/mezclas largas (issue #20)', () {
    test('rechaza un vídeo suelto de YouTube con un mensaje claro', () {
      final m = MusicController(null);
      addTearDown(m.dispose);
      final before = m.sources.length;
      final err = m.addCustom('https://youtu.be/jfKfPfyJRdk');
      expect(err, isNotNull);
      expect(err, contains('canción o vídeo suelto'));
      expect(m.sources.length, before);
    });

    test('rechaza una canción suelta de Spotify', () {
      final m = MusicController(null);
      addTearDown(m.dispose);
      final err = m.addCustom('spotify:track:4u7EnebtmKWzUH433cf5Qv');
      expect(err, isNotNull);
    });

    test('acepta una lista de YouTube', () {
      final m = MusicController(null);
      addTearDown(m.dispose);
      final err =
          m.addCustom('https://www.youtube.com/playlist?list=PLHD44KRu8Ods');
      expect(err, isNull);
      expect(m.current.id, 'youtube:PLHD44KRu8Ods');
    });

    test('enlace no reconocido da el mensaje genérico', () {
      final m = MusicController(null);
      addTearDown(m.dispose);
      final err = m.addCustom('esto no es un enlace');
      expect(err, 'No reconozco ese enlace');
    });
  });
}
