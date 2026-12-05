// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

/// Selector de imagen local para el fondo. La imagen NO se sube ni se guarda:
/// solo se referencia en memoria mientras la pestaña está abierta.
library;

export 'image_picker_stub.dart'
    if (dart.library.js_interop) 'image_picker_web.dart';
