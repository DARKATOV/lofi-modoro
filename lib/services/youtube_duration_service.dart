// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'dart:convert';

import 'package:http/http.dart' as http;

/// Duración mínima para aceptar un vídeo suelto de YouTube como música de
/// fondo: un bloque de foco dura 25 minutos (ver issue #20).
const minYoutubeTrackDuration = Duration(minutes: 25);

/// Convierte una duración ISO 8601 de la API de datos de YouTube (p. ej.
/// `PT1H2M10S`, `PT45M`, `PT38S`) en una [Duration]. Devuelve null si el
/// formato no se reconoce.
Duration? parseIso8601Duration(String iso) {
  final m = RegExp(r'^PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?$').firstMatch(iso);
  if (m == null || (m.group(1) == null && m.group(2) == null && m.group(3) == null)) {
    return null;
  }
  final hours = int.tryParse(m.group(1) ?? '0') ?? 0;
  final minutes = int.tryParse(m.group(2) ?? '0') ?? 0;
  final seconds = int.tryParse(m.group(3) ?? '0') ?? 0;
  return Duration(hours: hours, minutes: minutes, seconds: seconds);
}

/// Consulta la duración real de un vídeo de YouTube con la API de datos de
/// YouTube v3 (`videos.list`, `part=contentDetails`).
///
/// Hace falta una clave de API de Google Cloud (consola → "API y servicios"
/// → credenciales → clave de API, con la "YouTube Data API v3" habilitada).
/// Esa clave nunca se escribe en el código ni se sube al repositorio: se
/// pasa al compilar con `--dart-define=YOUTUBE_API_KEY=...` (ver
/// `.github/workflows/` para el build de CI y `HANDOFF.md` para el paso a
/// paso). Sin clave configurada, [isConfigured] es false y toda consulta
/// devuelve null.
class YoutubeDurationService {
  /// [client] y [apiKey] solo se pasan en pruebas; en la app se usan los
  /// valores por defecto (cliente HTTP real y la clave de compilación).
  YoutubeDurationService({http.Client? client, String? apiKey})
      : _client = client ?? http.Client(),
        _apiKey = apiKey ?? _envApiKey;

  final http.Client _client;
  final String _apiKey;

  static const _envApiKey = String.fromEnvironment('YOUTUBE_API_KEY');

  bool get isConfigured => _apiKey.isNotEmpty;

  /// Duración del vídeo [videoId], o null si no se ha podido comprobar (sin
  /// clave configurada, error de red, cuota agotada o vídeo no encontrado).
  Future<Duration?> fetchDuration(String videoId) async {
    if (!isConfigured) return null;
    final uri = Uri.https('www.googleapis.com', '/youtube/v3/videos', {
      'part': 'contentDetails',
      'id': videoId,
      'key': _apiKey,
    });
    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final items = json['items'] as List?;
      if (items == null || items.isEmpty) return null;
      final details =
          (items.first as Map<String, dynamic>)['contentDetails'] as Map<String, dynamic>?;
      final iso = details?['duration'] as String?;
      if (iso == null) return null;
      return parseIso8601Duration(iso);
    } catch (_) {
      return null;
    }
  }
}
