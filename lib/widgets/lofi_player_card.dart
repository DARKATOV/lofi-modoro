// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../data/music_sources.dart';
import '../state/music_controller.dart';
import 'embed/embed_frame.dart';

/// Widget de música: YouTube / YouTube Music, Spotify, Apple Music,
/// Amazon Music y podcasts, con los reproductores oficiales de cada servicio.
class LofiPlayerCard extends StatelessWidget {
  const LofiPlayerCard({super.key});

  IconData _icon(MusicSource s) {
    if (s.isPodcast) return Icons.podcasts;
    return switch (s.provider) {
      MusicProvider.youtube => Icons.smart_display,
      MusicProvider.spotify => Icons.graphic_eq,
      MusicProvider.appleMusic => Icons.music_note,
      MusicProvider.applePodcasts => Icons.podcasts,
      MusicProvider.amazonMusic => Icons.library_music,
    };
  }

  @override
  Widget build(BuildContext context) {
    final music = context.watch<MusicController>();
    final current = music.current;
    final list = music.visibleSources;
    final small = Theme.of(context).textTheme.bodySmall;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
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
                    icon: Icon(music.isPlaying ? Icons.pause : Icons.play_arrow),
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
                IconButton(
                  tooltip: 'Añadir enlace',
                  onPressed: () => _showAddDialog(context),
                  icon: const Icon(Icons.playlist_add),
                ),
              ],
            ),
          ),

          // YouTube se mantiene siempre montado (oculto si no toca) para no
          // perder el controlador; los demás servicios usan su iframe.
          Offstage(
            offstage: !current.isYoutube,
            child: YoutubePlayer(controller: music.player, aspectRatio: 16 / 9),
          ),
          if (!current.isYoutube)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: current.embedUrl != null
                  ? EmbedFrame(
                      key: ValueKey('${current.id}#${music.embedGeneration}'),
                      url: current.embedUrl!,
                      height: current.embedHeight,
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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Text(
              'Se usan los reproductores oficiales de cada servicio. '
              'YouTube: los anuncios los pone YouTube (sin anuncios con Premium). '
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
                  'Amazon Music solo se reproduce aquí con el enlace de '
                  'Compartir → Insertar; con un enlace normal se abre en su app.',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final ok = music.addCustom(
                  link.text,
                  name: name.text.trim().isEmpty ? null : name.text.trim(),
                );
                if (ok) {
                  Navigator.pop(ctx);
                } else {
                  setState(() => error = 'No reconozco ese enlace');
                }
              },
              child: const Text('Añadir'),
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
