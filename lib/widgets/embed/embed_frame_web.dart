// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import '../../services/embed/embed_bridge_web.dart';

class EmbedFrame extends StatefulWidget {
  const EmbedFrame({super.key, required this.url, required this.height});

  final String url;
  final double height;

  @override
  State<EmbedFrame> createState() => _EmbedFrameState();
}

class _EmbedFrameState extends State<EmbedFrame> {
  static int _counter = 0;
  late final String _viewType;
  late final web.HTMLIFrameElement _frame;

  @override
  void initState() {
    super.initState();
    _viewType = 'lofi-embed-${_counter++}';
    _frame = web.HTMLIFrameElement()
      ..src = widget.url
      ..allow = 'autoplay *; encrypted-media *; fullscreen *; clipboard-write'
      ..setAttribute('loading', 'lazy');
    _frame.style
      ..border = 'none'
      ..width = '100%'
      ..height = '100%'
      ..borderRadius = '12px';
    liveEmbedFrames.add(_frame);
    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
      (int viewId) => _frame,
    );
  }

  @override
  void didUpdateWidget(covariant EmbedFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) _frame.src = widget.url;
  }

  @override
  void dispose() {
    // Vaciar el iframe corta el audio al instante.
    liveEmbedFrames.remove(_frame);
    _frame.src = 'about:blank';
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: widget.height,
        child: HtmlElementView(viewType: _viewType),
      );
}
