// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/music_sources.dart';
import '../state/music_controller.dart';
import 'embed/embed_frame.dart';
import 'share_button.dart';

/// Widget de música: YouTube / YouTube Music, Spotify, Apple Music,
/// Amazon Music y podcasts, con los reproductores oficiales de cada servicio.
///
/// [targetHeight], si se da, es el alto (en logical pixels) que debería medir
/// la tarjeta para quedar al ras de la columna de la izquierda. Se usa solo
/// para calcular cuántas fuentes caben en la pestaña "Todo" (como mucho
/// [MusicController.maxPageSize], con paginación para ver el resto).
class LofiPlayerCard extends StatefulWidget {
  const LofiPlayerCard({super.key, this.targetHeight});

  final double? targetHeight;

  @override
  State<LofiPlayerCard> createState() => _LofiPlayerCardState();
}

class _LofiPlayerCardState extends State<LofiPlayerCard> {
  /// Alto aproximado de una fila de la lista (ListTile denso + divisor).
  static const _itemHeight = 56.0;

  /// Sitio reservado para los controles de página ("‹ Página X de Y ›"),
  /// se muestren o no: así el cálculo no depende de si al final se muestran.
  static const _paginationReserve = 40.0;

  final _aboveListKey = GlobalKey();
  final _belowListKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _recalculatePageSize());
  }

  @override
  void didUpdateWidget(covariant LofiPlayerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _recalculatePageSize());
  }

  void _recalculatePageSize() {
    if (!mounted) return;
    final target = widget.targetHeight;
    if (target == null) {
      context.read<MusicController>().setPageSize(MusicController.maxPageSize);
      return;
    }
    final aboveHeight =
        (_aboveListKey.currentContext?.findRenderObject() as RenderBox?)
                ?.size
                .height ??
            0;
    final belowHeight =
        (_belowListKey.currentContext?.findRenderObject() as RenderBox?)
                ?.size
                .height ??
            0;
    final available =
        target - aboveHeight - belowHeight - _paginationReserve;
    final fit = (available / _itemHeight).floor();
    context.read<MusicController>().setPageSize(fit);
  }

  IconData _icon(MusicSource s) => s.isPodcast ? Icons.podcasts : Icons.music_note;

  /// Avisa (una vez) si el cambio automático de fuente dejó un mensaje
  /// (fuente fallida → siguiente proveedor, o cola agotada; issue #5).
  void _showNoticeIfAny(MusicController music) {
    final notice = music.lastNotice;
    if (notice == null || !mounted) return;
    music.dismissNotice();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(notice)));
  }

  @override
  Widget build(BuildContext context) {
    final music = context.watch<MusicController>();
    final current = music.current;
    final list = music.pagedSources;
    final small = Theme.of(context).textTheme.bodySmall;
    final showPagination = music.filter == MusicFilter.all && music.pageCount > 1;

    WidgetsBinding.instance.addPostFrameCallback((_) => _recalculatePageSize());
    WidgetsBinding.instance.addPostFrameCallback((_) => _showNoticeIfAny(music));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            key: _aboveListKey,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                child: Row(
                  children: [
                    const Icon(Icons.headphones),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(current.name,
                              style: Theme.of(context).textTheme.titleMedium,
                              overflow: TextOverflow.ellipsis),
                          Text(current.subtitle, style: small),
                        ],
                      ),
                    ),
                    if (music.canControlPlayback)
                      IconButton.filledTonal(
                        tooltip: music.isPlaying ? 'Pausar' : 'Reproducir',
                        onPressed: music.toggle,
                        icon: Icon(
                            music.isPlaying ? Icons.pause : Icons.play_arrow),
                      )
                    else
                      IconButton.filledTonal(
                        tooltip: 'Parar',
                        onPressed: music.pause,
                        icon: const Icon(Icons.stop),
                      ),
                    IconButton(
                      tooltip: 'Abrir en ${current.provider.label}',
                      onPressed: () => launchUrl(
                        Uri.parse(current.openUrl),
                        mode: LaunchMode.externalApplication,
                      ),
                      icon: const Icon(Icons.open_in_new),
                    ),
                    ShareButton(
                      url: current.openUrl,
                      text: 'Escuchando ${current.name} 🎧',
                      tooltip: 'Compartir lo que suena',
                    ),
                    IconButton(
                      tooltip: 'Añadir enlace',
                      onPressed: () => _showAddDialog(context),
                      icon: const Icon(Icons.playlist_add),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: current.playerUrl != null
                    ? EmbedFrame(
                        key: ValueKey('${current.id}#${music.playerGeneration}'),
                        url: current.playerUrl!,
                        height: current.playerHeight,
                      )
                    : _NotEmbeddable(source: current),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final f in MusicFilter.values)
                      ChoiceChip(
                        label: Text(f.label),
                        selected: music.filter == f,
                        onSelected: (_) => music.setFilter(f),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Aún no has añadido enlaces. Pulsa el botón de añadir y pega un '
                'enlace de YouTube Music, Spotify, Apple Music o Amazon Music.',
                style: small,
              ),
            ),
          for (final s in list)
            ListTile(
              dense: true,
              selected: s.id == current.id,
              leading: Icon(_icon(s)),
              title: Text(s.name),
              subtitle: Text(s.subtitle),
              trailing: music.isCustom(s)
                  ? IconButton(
                      tooltip: 'Quitar',
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => music.removeCustom(s),
                    )
                  : null,
              onTap: () => music.select(s),
            ),
          if (showPagination)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Página anterior',
                    onPressed: music.page > 0 ? music.prevPage : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text('Página ${music.page + 1} de ${music.pageCount}',
                      style: small),
                  IconButton(
                    tooltip: 'Página siguiente',
                    onPressed:
                        music.page + 1 < music.pageCount ? music.nextPage : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
          Padding(
            key: _belowListKey,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Text(
              'Se usan los reproductores oficiales de cada servicio. '
              'YouTube: play/pausa desde aquí; los anuncios los pone YouTube (sin anuncios con Premium). '
              'Spotify, Apple Music y Amazon Music: canciones completas si tienes '
              'la sesión iniciada en este navegador; si no, avances de 30 s. '
              'Los podcasts se oyen completos. Al acabar cada fase la música se para.',
              style: small,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final link = TextEditingController();
    final name = TextEditingController();
    final music = context.read<MusicController>();
    String? error;
    bool checking = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Añadir música o podcast'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: link,
                  autofocus: true,
                  maxLines: 2,
                  minLines: 1,
                  decoration: InputDecoration(
                    labelText: 'Enlace o código de "Insertar"',
                    hintText: 'https://open.spotify.com/playlist/…',
                    errorText: error,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: name,
                  decoration:
                      const InputDecoration(labelText: 'Nombre (opcional)'),
                ),
                const SizedBox(height: 12),
                Text(
                  'Vale: YouTube / YouTube Music, Spotify (listas, álbumes, '
                  'podcasts), Apple Music, Apple Podcasts y Amazon Music. '
                  'Un vídeo suelto de YouTube también vale si dura más de 25 '
                  'minutos (se comprueba la duración real). Amazon Music '
                  'solo se reproduce aquí con el enlace de Compartir → '
                  'Insertar; con un enlace normal se abre en su app.',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: checking ? null : () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: checking
                  ? null
                  : () async {
                      setState(() {
                        checking = true;
                        error = null;
                      });
                      final err = await music.addCustom(
                        link.text,
                        name: name.text.trim().isEmpty ? null : name.text.trim(),
                      );
                      if (!ctx.mounted) return;
                      if (err == null) {
                        Navigator.pop(ctx);
                      } else {
                        setState(() {
                          checking = false;
                          error = err;
                        });
                      }
                    },
              child: Text(checking ? 'Comprobando…' : 'Añadir'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotEmbeddable extends StatelessWidget {
  const _NotEmbeddable({required this.source});
  final MusicSource source;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '${source.provider.label} no deja reproducir este enlace dentro '
              'de otra web.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => launchUrl(
                Uri.parse(source.openUrl),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.open_in_new),
              label: Text('Abrir en ${source.provider.label}'),
            ),
          ],
        ),
      );
}
