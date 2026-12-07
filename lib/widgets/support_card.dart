// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/app_links.dart';
import '../services/share_links.dart';

/// Recuadro bajo el pensamiento del día: invitar a un café, comentar y
/// compartir la app. Los botones de compartir son de la APP, no de la música.
class SupportCard extends StatelessWidget {
  const SupportCard({super.key});

  static const shareText = 'Descubre Lofi Modoro: un Pomodoro con música lofi 🎧';

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _open(BuildContext context, String? url) async {
    if (url == null) {
      _snack(context, 'Aún no hay enlace. Llegará pronto.');
      return;
    }
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> _share(BuildContext context, ShareTarget target) async {
    final url = AppLinks.appUrl;
    if (url == null) {
      _snack(context, 'Aún no hay enlace para compartir. Llegará pronto.');
      return;
    }
    if (target.needsCopy) {
      await Clipboard.setData(ClipboardData(text: '$shareText $url'));
      if (context.mounted) _snack(context, 'Enlace copiado.');
    }
    final uri = shareUri(target, url: url, text: shareText);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Dos filas parejas de 3 botones (en vez de un `Wrap` que, según el
  /// ancho, puede dejar la última fila con un único botón suelto).
  Widget _shareGrid(BuildContext context) {
    const perRow = 3;
    final targets = ShareTarget.values;
    final rows = <Widget>[];
    for (var i = 0; i < targets.length; i += perRow) {
      final chunk = targets.skip(i).take(perRow).toList();
      if (i > 0) rows.add(const SizedBox(height: 8));
      rows.add(
        Row(
          children: [
            for (final t in chunk) ...[
              if (t != chunk.first) const SizedBox(width: 8),
              Expanded(child: _shareButton(context, t)),
            ],
          ],
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _shareButton(BuildContext context, ShareTarget t) {
    return ActionChip(
      avatar: Icon(
        t == ShareTarget.copy ? Icons.link : Icons.share_outlined,
        size: 18,
      ),
      label: Text(t.label, overflow: TextOverflow.ellipsis),
      onPressed: () => _share(context, t),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.favorite_border, color: scheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('¿Te gusta Lofi Modoro?',
                        style: text.titleSmall),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: () => _open(context, AppLinks.coffeeUrl),
                    icon: const Icon(Icons.coffee_outlined),
                    label: const Text('Invitar a un café'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _open(context, AppLinks.feedbackUrl),
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text('Dejar un comentario'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text('Compartir la app', style: text.labelMedium),
              const SizedBox(height: 8),
              _shareGrid(context),
            ],
          ),
        ),
      ),
    );
  }
}
