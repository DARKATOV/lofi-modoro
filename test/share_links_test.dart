// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter_test/flutter_test.dart';
import 'package:lofi_pomodoro/services/share_links.dart';

void main() {
  const url = 'https://example.com/app';
  const text = 'Hola mundo';

  test('WhatsApp usa wa.me con el texto y el enlace', () {
    final u = shareUri(ShareTarget.whatsapp, url: url, text: text)!;
    expect(u.host, 'wa.me');
    expect(u.queryParameters['text'], '$text $url');
  });

  test('Facebook, X y Telegram llevan el enlace', () {
    expect(shareUri(ShareTarget.facebook, url: url, text: text)!
        .queryParameters['u'], url);
    expect(shareUri(ShareTarget.x, url: url, text: text)!
        .queryParameters['url'], url);
    expect(shareUri(ShareTarget.telegram, url: url, text: text)!
        .queryParameters['url'], url);
  });

  test('Instagram copia y abre Instagram; copiar no abre nada', () {
    expect(ShareTarget.instagram.needsCopy, isTrue);
    expect(shareUri(ShareTarget.instagram, url: url, text: text)!.host,
        'www.instagram.com');
    expect(shareUri(ShareTarget.copy, url: url, text: text), isNull);
  });
}
