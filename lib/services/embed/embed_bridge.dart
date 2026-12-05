// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

/// Envía mensajes (postMessage) a los reproductores insertados en la página.
/// En web habla con los iframes; en otras plataformas no hace nada.
library;

export 'embed_bridge_stub.dart'
    if (dart.library.js_interop) 'embed_bridge_web.dart';
