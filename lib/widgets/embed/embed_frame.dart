// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

/// Reproductor insertado (iframe) de Spotify, Apple Music o Amazon Music.
/// En web usa un iframe real; en el resto de plataformas, por ahora, un aviso
/// con botón para abrir el servicio (ver HANDOFF §3).
library;

export 'embed_frame_stub.dart'
    if (dart.library.js_interop) 'embed_frame_web.dart';
