// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../services/weather_service.dart';

enum WeatherStatus { idle, loading, ready, denied, error }

/// Clima del lugar desde donde se conecta la persona.
///
/// No se guarda nada: ni ubicación ni resultados. Solo se pide el permiso del
/// navegador cuando la persona pulsa el botón (o si ya lo había concedido).
class WeatherController extends ChangeNotifier {
  WeatherController(this._service);
  final WeatherService _service;

  WeatherStatus _status = WeatherStatus.idle;
  WeatherData? _data;
  String _place = '';
  String _message = '';
  double? _lat;
  double? _lon;
  Timer? _timer;

  WeatherStatus get status => _status;
  WeatherData? get data => _data;
  String get place => _place;
  String get message => _message;

  /// Si ya hay permiso de ubicación, carga el clima sin preguntar nada.
  Future<void> init() async {
    try {
      final p = await Geolocator.checkPermission();
      if (p == LocationPermission.whileInUse || p == LocationPermission.always) {
        await useDeviceLocation();
      }
    } catch (_) {
      // Sin ubicación disponible: la tarjeta ofrece el botón y la ciudad.
    }
  }

  Future<void> useDeviceLocation() async {
    _set(WeatherStatus.loading);
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        _message =
            'Sin permiso de ubicación. Puedes escribir una ciudad en su lugar.';
        _set(WeatherStatus.denied);
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
      _place = 'Tu ubicación';
      await _load(pos.latitude, pos.longitude);
    } catch (_) {
      _message = 'No se pudo obtener la ubicación. Prueba con una ciudad.';
      _set(WeatherStatus.error);
    }
  }

  Future<void> useCity(String name) async {
    _set(WeatherStatus.loading);
    try {
      final found = await _service.searchCity(name);
      if (found == null) {
        _message = 'No encontré esa ciudad.';
        _set(WeatherStatus.error);
        return;
      }
      _place = found.name;
      await _load(found.latitude, found.longitude);
    } catch (_) {
      _message = 'No se pudo consultar el clima. Revisa la conexión.';
      _set(WeatherStatus.error);
    }
  }

  Future<void> refresh() async {
    final lat = _lat, lon = _lon;
    if (lat == null || lon == null) return;
    try {
      _data = await _service.fetch(lat, lon);
      _set(WeatherStatus.ready);
    } catch (_) {
      // Se mantiene el último dato mostrado.
    }
  }

  Future<void> _load(double lat, double lon) async {
    try {
      _lat = lat;
      _lon = lon;
      _data = await _service.fetch(lat, lon);
      _set(WeatherStatus.ready);
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(minutes: 20), (_) => refresh());
    } catch (_) {
      _message = 'No se pudo consultar el clima. Revisa la conexión.';
      _set(WeatherStatus.error);
    }
  }

  void _set(WeatherStatus s) {
    _status = s;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
