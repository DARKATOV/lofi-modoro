// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/appearance_controller.dart';

/// Panel para cambiar el fondo: color o imagen propia (no se guarda).
Future<void> showBackgroundSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => const _BackgroundSheet(),
  );
}

class _BackgroundSheet extends StatelessWidget {
  const _BackgroundSheet();

  @override
  Widget build(BuildContext context) {
    final look = context.watch<AppearanceController>();
    final small = Theme.of(context).textTheme.bodySmall;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Fondo', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Text('Color', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in AppearanceController.presetColors)
                  InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => look.setColor(c),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: look.color == c && !look.hasImage
                              ? Colors.white
                              : Colors.white24,
                          width: look.color == c && !look.hasImage ? 3 : 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Imagen', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: look.canPickImage ? look.pickImage : null,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(look.hasImage ? 'Cambiar imagen' : 'Elegir imagen'),
                ),
                if (look.hasImage)
                  OutlinedButton.icon(
                    onPressed: look.clearImage,
                    icon: const Icon(Icons.hide_image_outlined),
                    label: const Text('Quitar imagen'),
                  ),
                TextButton(
                  onPressed: look.reset,
                  child: const Text('Restablecer'),
                ),
              ],
            ),
            if (look.hasImage) ...[
              const SizedBox(height: 12),
              Text('Oscurecer imagen', style: small),
              Slider(
                value: look.dim,
                max: 0.8,
                divisions: 16,
                label: '${(look.dim * 100).round()} %',
                onChanged: look.setDim,
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.lock_outline, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'No se guarda nada: la imagen no sale de tu equipo y al '
                    'recargar la página vuelve el fondo por defecto.',
                    style: small,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
