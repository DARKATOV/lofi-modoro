// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Iframes de reproductores montados ahora mismo.
final Set<web.HTMLIFrameElement> liveEmbedFrames = {};

/// Manda [message] a todos los reproductores montados.
void postToEmbeds(String message) {
  for (final frame in liveEmbedFrames) {
    frame.contentWindow?.postMessage(message.toJS, '*'.toJS);
  }
}
