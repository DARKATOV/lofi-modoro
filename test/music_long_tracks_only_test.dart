// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lofi_modoro/data/music_sources.dart';
import 'package:lofi_modoro/services/youtube_duration_service.dart';
import 'package:lofi_modoro/state/music_controller.dart';

/// Cliente falso que responde como la API de datos de YouTube
/// (`videos.list`, `part=contentDetails`) con la duración ISO 8601 dada.
http.Client _fakeYoutubeApi(String durationIso, {int statusCode = 200}) {
  return MockClient((request) async {
    final body = jsonEncode({
      'items': [
        {
          'contentDetails': {'duration': durationIso},
        },
      ],
    });
    return http.Response(body, statusCode);
  });
}

void main() {
  group('parseIso8601Duration', () {
    test('horas, minutos y segundos', () {
      expect(parseIso8601Duration('PT1H2M10S'), const Duration(hours: 1, minutes: 2, seconds: 10));
    });
    test('solo minutos', () {
      expect(parseIso8601Duration('PT45M'), const Duration(minutes: 45));
    });
    test('solo segundos', () {
      expect(parseIso8601Duration('PT38S'), const Duration(seconds: 38));
    });
    test('formato no reconocido da null', () {
      expect(parseIso8601Duration('no-es-iso-8601'), isNull);
    });
  });

  group('YoutubeDurationService', () {
    test('sin clave de API no consulta nada (isConfigured es false)', () async {
      final s = YoutubeDurationService(apiKey: '');
      expect(s.isConfigured, isFalse);
      expect(await s.fetchDuration('jfKfPfyJRdk'), isNull);
    });

    test('con clave, interpreta la duración de la respuesta', () async {
      final s = YoutubeDurationService(
        apiKey: 'clave-de-prueba',
        client: _fakeYoutubeApi('PT1H30M'),
      );
      expect(s.isConfigured, isTrue);
      expect(await s.fetchDuration('abc'), const Duration(hours: 1, minutes: 30));
    });

    test('si la API falla, devuelve null (no se puede verificar)', () async {
      final s = YoutubeDurationService(
        apiKey: 'clave-de-prueba',
        client: _fakeYoutubeApi('PT10M', statusCode: 403),
      );
      expect(await s.fetchDuration('abc'), isNull);
    });
  });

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

  group('MusicController.addCustom solo acepta listas/mezclas largas o '
      'vídeos de más de 25 min (issue #20)', () {
    test('sin clave de API, rechaza un vídeo suelto de YouTube sin poder '
        'comprobar su duración', () async {
      final m = MusicController(
        null,
        youtubeDuration: YoutubeDurationService(apiKey: ''),
      );
      addTearDown(m.dispose);
      final before = m.sources.length;
      final err = await m.addCustom('https://youtu.be/jfKfPfyJRdk');
      expect(err, isNotNull);
      expect(err, contains('No se ha podido comprobar'));
      expect(m.sources.length, before);
    });

    test('con clave de API, rechaza un vídeo suelto de menos de 25 min con '
        'la duración real en el mensaje', () async {
      final m = MusicController(
        null,
        youtubeDuration: YoutubeDurationService(
          apiKey: 'clave-de-prueba',
          client: _fakeYoutubeApi('PT12M30S'),
        ),
      );
      addTearDown(m.dispose);
      final err = await m.addCustom('https://youtu.be/jfKfPfyJRdk');
      expect(err, isNotNull);
      expect(err, contains('12min'));
      expect(err, contains('menos de 25'));
    });

    test('con clave de API, acepta un vídeo suelto de más de 25 min real', () async {
      final m = MusicController(
        null,
        youtubeDuration: YoutubeDurationService(
          apiKey: 'clave-de-prueba',
          client: _fakeYoutubeApi('PT1H10M'),
        ),
      );
      addTearDown(m.dispose);
      final err = await m.addCustom('https://youtu.be/jfKfPfyJRdk');
      expect(err, isNull);
      expect(m.current.id, 'youtube:jfKfPfyJRdk');
    });

    test('rechaza una canción suelta de Spotify (sin API de duración)', () async {
      final m = MusicController(null);
      addTearDown(m.dispose);
      final err = await m.addCustom('spotify:track:4u7EnebtmKWzUH433cf5Qv');
      expect(err, isNotNull);
    });

    test('acepta una lista de YouTube', () async {
      final m = MusicController(null);
      addTearDown(m.dispose);
      final err =
          await m.addCustom('https://www.youtube.com/playlist?list=PLHD44KRu8Ods');
      expect(err, isNull);
      expect(m.current.id, 'youtube:PLHD44KRu8Ods');
    });

    test('enlace no reconocido da el mensaje genérico', () async {
      final m = MusicController(null);
      addTearDown(m.dispose);
      final err = await m.addCustom('esto no es un enlace');
      expect(err, 'No reconozco ese enlace');
    });
  });
}
