// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter_test/flutter_test.dart';
import 'package:lofi_pomodoro/state/appearance_controller.dart';

void main() {
  group('AppearanceController', () {
    test('por defecto no hay color elegido', () {
      final a = AppearanceController();
      expect(a.colorChosen, isFalse);
    });

    test('elegir un color activa la transparencia y reset la quita', () {
      final a = AppearanceController();
      a.setColor(AppearanceController.presetColors[2]);
      expect(a.colorChosen, isTrue);
      a.reset();
      expect(a.colorChosen, isFalse);
      expect(a.color, AppearanceController.defaultColor);
    });
  });
}
