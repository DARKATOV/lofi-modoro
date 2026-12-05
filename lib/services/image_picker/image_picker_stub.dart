// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

/// Fuera de la web aún no hay selector (ver HANDOFF: usar image_picker).
bool get canPickBackgroundImage => false;

Future<String?> pickBackgroundImage() async => null;

void releaseBackgroundImage(String url) {}
