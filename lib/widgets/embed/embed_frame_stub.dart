// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter/material.dart';

/// Plataformas no web: de momento sin iframe. La tarjeta de música muestra el
/// botón "Abrir en …" para escuchar en la app del servicio.
class EmbedFrame extends StatelessWidget {
  const EmbedFrame({super.key, required this.url, required this.height});

  final String url;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'Reproductor insertado disponible en la versión web.\n'
            'Usa "Abrir" para escucharlo en su app.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      );
}
