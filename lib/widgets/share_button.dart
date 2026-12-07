// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/share_links.dart';

/// Botón "Compartir" con menú de redes (WhatsApp, Facebook, Instagram, X,
/// Telegram, copiar enlace). No guarda ni envía nada propio: solo copia o
/// abre la plataforma elegida con el enlace y el texto que se le pasen.
///
/// En escritorio (y en la web en general) muestra este menú de enlaces
/// directos. La hoja nativa de compartir del móvil (Web Share API /
/// `share_plus`) queda para cuando la app tenga build nativo (ver
/// HANDOFF.md §3): de momento no hay plataforma móvil que la aproveche.
class ShareButton extends StatelessWidget {
  const ShareButton({
    super.key,
    required this.url,
    required this.text,
    this.tooltip = 'Compartir',
  });

  /// Enlace oficial a compartir. Si es `null`, el botón avisa y no hace nada.
  final String? url;

  /// Texto que acompaña al enlace (ej. "Escuchando {fuente} 🎧").
  final String text;

  final String tooltip;

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _share(BuildContext context, ShareTarget target) async {
    final link = url;
    if (link == null) {
      _snack(context, 'Aún no hay enlace para compartir.');
      return;
    }
    if (target.needsCopy) {
      await Clipboard.setData(ClipboardData(text: '$text $link'));
      if (context.mounted) _snack(context, 'Enlace copiado.');
    }
    final uri = shareUri(target, url: link, text: text);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ShareTarget>(
      tooltip: tooltip,
      icon: const Icon(Icons.share_outlined),
      onSelected: (t) => _share(context, t),
      itemBuilder: (context) => [
        for (final t in ShareTarget.values)
          PopupMenuItem(
            value: t,
            child: Row(
              children: [
                Icon(t == ShareTarget.copy ? Icons.link : Icons.share_outlined,
                    size: 18),
                const SizedBox(width: 10),
                Text(t.label),
              ],
            ),
          ),
      ],
    );
  }
}
