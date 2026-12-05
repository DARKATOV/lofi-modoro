// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

/// Destinos al compartir algo (la app, y más adelante la canción).
///
/// No se guarda ni se envía nada a nadie: solo se construye la dirección de
/// la plataforma a la que se redirige a la persona.
enum ShareTarget { whatsapp, facebook, instagram, x, telegram, copy }

extension ShareTargetLabel on ShareTarget {
  String get label => switch (this) {
        ShareTarget.whatsapp => 'WhatsApp',
        ShareTarget.facebook => 'Facebook',
        ShareTarget.instagram => 'Instagram',
        ShareTarget.x => 'X',
        ShareTarget.telegram => 'Telegram',
        ShareTarget.copy => 'Copiar enlace',
      };

  /// Instagram no tiene dirección web para compartir: se copia el enlace y se
  /// abre Instagram para pegarlo.
  bool get needsCopy =>
      this == ShareTarget.instagram || this == ShareTarget.copy;
}

/// Dirección a abrir para compartir [url] con [text] en [target].
/// Devuelve `null` si el destino solo copia al portapapeles.
Uri? shareUri(ShareTarget target, {required String url, required String text}) {
  switch (target) {
    case ShareTarget.whatsapp:
      return Uri.https('wa.me', '/', {'text': '$text $url'});
    case ShareTarget.facebook:
      return Uri.https('www.facebook.com', '/sharer/sharer.php', {'u': url});
    case ShareTarget.x:
      return Uri.https('x.com', '/intent/post', {'text': text, 'url': url});
    case ShareTarget.telegram:
      return Uri.https('t.me', '/share/url', {'url': url, 'text': text});
    case ShareTarget.instagram:
      return Uri.https('www.instagram.com', '/');
    case ShareTarget.copy:
      return null;
  }
}
