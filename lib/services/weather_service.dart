// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'dart:convert';

import 'package:http/http.dart' as http;

/// Tipo de tiempo, para elegir icono y texto en español.
enum WeatherKind { clear, partly, cloudy, fog, drizzle, rain, snow, showers, storm }

/// Lugar encontrado al buscar una ciudad.
class GeoPlace {
  const GeoPlace(this.name, this.latitude, this.longitude);
  final String name;
  final double latitude;
  final double longitude;
}

/// Clima actual y datos del día. Nada de esto se guarda.
class WeatherData {
  const WeatherData({
    required this.temperature,
    required this.apparent,
    required this.windKmh,
    required this.windDegrees,
    required this.weatherCode,
    required this.isDay,
    required this.sunrise,
    required this.sunset,
    required this.uvMax,
  });

  final double temperature;
  final double apparent;
  final double windKmh;
  final int windDegrees;
  final int weatherCode;
  final bool isDay;

  /// Horas locales del lugar, en formato HH:mm.
  final String sunrise;
  final String sunset;

  /// Índice UV máximo previsto hoy.
  final double uvMax;

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final cur = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;
    String hhmm(String iso) => iso.substring(iso.length - 5);
    return WeatherData(
      temperature: (cur['temperature_2m'] as num).toDouble(),
      apparent: (cur['apparent_temperature'] as num).toDouble(),
      windKmh: (cur['wind_speed_10m'] as num).toDouble(),
      windDegrees: (cur['wind_direction_10m'] as num).round(),
      weatherCode: (cur['weather_code'] as num).toInt(),
      isDay: (cur['is_day'] as num) == 1,
      sunrise: hhmm((daily['sunrise'] as List).first as String),
      sunset: hhmm((daily['sunset'] as List).first as String),
      uvMax: ((daily['uv_index_max'] as List).first as num).toDouble(),
    );
  }

  WeatherKind get kind => weatherKindOf(weatherCode);
  String get description => weatherText(kind);
  String get windDirection => compassOf(windDegrees);
  String get uvLevel => uvLevelOf(uvMax);

  /// El índice UV como porcentaje de la escala habitual (0–11).
  int get uvPercent => ((uvMax / 11) * 100).clamp(0, 100).round();
}

WeatherKind weatherKindOf(int code) {
  if (code == 0) return WeatherKind.clear;
  if (code <= 2) return WeatherKind.partly;
  if (code == 3) return WeatherKind.cloudy;
  if (code == 45 || code == 48) return WeatherKind.fog;
  if (code >= 51 && code <= 57) return WeatherKind.drizzle;
  if ((code >= 61 && code <= 67)) return WeatherKind.rain;
  if (code >= 71 && code <= 77) return WeatherKind.snow;
  if (code >= 80 && code <= 82) return WeatherKind.showers;
  if (code == 85 || code == 86) return WeatherKind.snow;
  if (code >= 95) return WeatherKind.storm;
  return WeatherKind.cloudy;
}

String weatherText(WeatherKind k) => switch (k) {
      WeatherKind.clear => 'Despejado',
      WeatherKind.partly => 'Parcialmente nublado',
      WeatherKind.cloudy => 'Nublado',
      WeatherKind.fog => 'Niebla',
      WeatherKind.drizzle => 'Llovizna',
      WeatherKind.rain => 'Lluvia',
      WeatherKind.snow => 'Nieve',
      WeatherKind.showers => 'Chubascos',
      WeatherKind.storm => 'Tormenta',
    };

String compassOf(int degrees) {
  const names = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];
  return names[(((degrees % 360) + 22.5) ~/ 45) % 8];
}

String uvLevelOf(double uv) {
  if (uv < 3) return 'bajo';
  if (uv < 6) return 'moderado';
  if (uv < 8) return 'alto';
  if (uv < 11) return 'muy alto';
  return 'extremo';
}

/// Cliente de Open-Meteo (sin clave). Recibe solo las coordenadas o el
/// nombre de la ciudad escrita; no se guarda nada.
class WeatherService {
  WeatherService([http.Client? client]) : _client = client ?? http.Client();
  final http.Client _client;

  Future<WeatherData> fetch(double lat, double lon) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': lat.toStringAsFixed(3),
      'longitude': lon.toStringAsFixed(3),
      'current':
          'temperature_2m,apparent_temperature,is_day,weather_code,wind_speed_10m,wind_direction_10m',
      'daily': 'sunrise,sunset,uv_index_max',
      'timezone': 'auto',
      'forecast_days': '1',
      'wind_speed_unit': 'kmh',
    });
    final res = await _client.get(uri).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      throw Exception('Open-Meteo respondió ${res.statusCode}');
    }
    return WeatherData.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<GeoPlace?> searchCity(String name) async {
    final q = name.trim();
    if (q.isEmpty) return null;
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': q,
      'count': '1',
      'language': 'es',
      'format': 'json',
    });
    final res = await _client.get(uri).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return null;
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    final results = json['results'] as List?;
    if (results == null || results.isEmpty) return null;
    final r = results.first as Map<String, dynamic>;
    return GeoPlace(
      r['name'] as String,
      (r['latitude'] as num).toDouble(),
      (r['longitude'] as num).toDouble(),
    );
  }
}
