// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter/material.dart';

import '../services/image_picker/image_picker.dart';

/// Fondo de la app: color o imagen propia.
///
/// A propósito NO se guarda nada (ni en el navegador ni en ningún servidor):
/// al recargar la página vuelve el fondo por defecto.
class AppearanceController extends ChangeNotifier {
  static const defaultColor = Color(0xFF120E1C);

  static const presetColors = <Color>[
    Color(0xFF120E1C), // morado noche (por defecto)
    Color(0xFF0E1A24), // azul medianoche
    Color(0xFF10201A), // verde bosque
    Color(0xFF241510), // café
    Color(0xFF2A1020), // vino
    Color(0xFF1C1C1C), // grafito
    Color(0xFF3A2E4F), // lavanda oscura
    Color(0xFF16323A), // petróleo
  ];

  Color _color = defaultColor;
  bool _colorChosen = false;
  String? _imageUrl;
  double _dim = 0.45;

  Color get color => _color;

  /// `true` si la persona ha elegido un color: las tarjetas se vuelven
  /// algo transparentes para que se vea el color de fondo.
  bool get colorChosen => _colorChosen;

  /// Opacidad de las tarjetas cuando se ha elegido un color.
  static const translucentCardAlpha = 0.68;
  String? get imageUrl => _imageUrl;
  bool get hasImage => _imageUrl != null;
  bool get canPickImage => canPickBackgroundImage;

  /// Oscurecimiento sobre la imagen para que se lea bien el texto (0–0.8).
  double get dim => _dim;

  void setColor(Color c) {
    _color = c;
    _colorChosen = true;
    notifyListeners();
  }

  void setDim(double v) {
    _dim = v.clamp(0.0, 0.8);
    notifyListeners();
  }

  Future<void> pickImage() async {
    final url = await pickBackgroundImage();
    if (url == null) return;
    final old = _imageUrl;
    _imageUrl = url;
    notifyListeners();
    if (old != null) releaseBackgroundImage(old);
  }

  void clearImage() {
    final old = _imageUrl;
    _imageUrl = null;
    notifyListeners();
    if (old != null) releaseBackgroundImage(old);
  }

  void reset() {
    clearImage();
    _color = defaultColor;
    _colorChosen = false;
    _dim = 0.45;
    notifyListeners();
  }
}
