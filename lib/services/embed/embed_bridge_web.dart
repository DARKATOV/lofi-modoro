// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'dart:convert';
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

final List<void Function(Object? data)> _embedMessageHandlers = [];
bool _listeningToEmbeds = false;

/// Avisa a [handler] de cada mensaje (postMessage) que llegue de un
/// reproductor insertado (de momento, solo YouTube los manda), ya
/// decodificado si es JSON. Pensado para enterarse de que una pista o lista
/// ha terminado o ha fallado (issues #4 y #5).
void listenToEmbeds(void Function(Object? data) handler) {
  _embedMessageHandlers.add(handler);
  if (_listeningToEmbeds) return;
  _listeningToEmbeds = true;
  web.window.addEventListener(
    'message',
    (web.Event event) {
      // `window` recibe mensajes de cualquier origen (no solo de nuestros
      // reproductores); lo que no sea el JSON de texto esperado se ignora.
      try {
        final raw = (event as web.MessageEvent).data as JSString;
        final decoded = jsonDecode(raw.toDart);
        for (final h in List.of(_embedMessageHandlers)) {
          h(decoded);
        }
      } catch (_) {
        return;
      }
    }.toJS,
  );
}
