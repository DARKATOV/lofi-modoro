// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter_test/flutter_test.dart';
import 'package:lofi_pomodoro/services/weather_service.dart';

void main() {
  final json = {
    'current': {
      'temperature_2m': 11.4,
      'apparent_temperature': 9.2,
      'is_day': 1,
      'weather_code': 3,
      'wind_speed_10m': 14.6,
      'wind_direction_10m': 225,
    },
    'daily': {
      'sunrise': ['2026-12-05T08:35'],
      'sunset': ['2026-12-05T18:02'],
      'uv_index_max': [2.4],
    },
  };

  test('interpreta la respuesta de Open-Meteo', () {
    final d = WeatherData.fromJson(json);
    expect(d.temperature, 11.4);
    expect(d.sunrise, '08:35');
    expect(d.sunset, '18:02');
    expect(d.windKmh, 14.6);
    expect(d.windDirection, 'SO');
    expect(d.description, 'Nublado');
    expect(d.uvLevel, 'bajo');
    expect(d.uvPercent, 22);
  });

  test('niveles de UV y rosa de los vientos', () {
    expect(uvLevelOf(4), 'moderado');
    expect(uvLevelOf(7), 'alto');
    expect(uvLevelOf(9), 'muy alto');
    expect(uvLevelOf(12), 'extremo');
    expect(compassOf(0), 'N');
    expect(compassOf(359), 'N');
    expect(compassOf(90), 'E');
  });

  test('códigos de tiempo', () {
    expect(weatherKindOf(0), WeatherKind.clear);
    expect(weatherKindOf(61), WeatherKind.rain);
    expect(weatherKindOf(95), WeatherKind.storm);
  });
}
