// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

bool get canPickBackgroundImage => true;

/// Abre el selector de archivos del navegador y devuelve una URL temporal
/// (blob:) de la imagen elegida, o null si se cancela. La imagen no sale del
/// equipo y desaparece al recargar la página.
Future<String?> pickBackgroundImage() {
  final completer = Completer<String?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/*';

  input.addEventListener(
    'change',
    ((web.Event _) {
      if (completer.isCompleted) return;
      final files = input.files;
      final file = (files == null || files.length == 0) ? null : files.item(0);
      completer.complete(file == null ? null : web.URL.createObjectURL(file));
    }).toJS,
  );
  input.addEventListener(
    'cancel',
    ((web.Event _) {
      if (!completer.isCompleted) completer.complete(null);
    }).toJS,
  );
  input.click();
  return completer.future;
}

/// Libera la memoria de una imagen elegida antes.
void releaseBackgroundImage(String url) => web.URL.revokeObjectURL(url);
