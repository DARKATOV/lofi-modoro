// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../state/music_controller.dart';

/// Widget de música: reproductor embebido de YouTube + emisoras lofi +
/// enlaces propios de YouTube Music.
class LofiPlayerCard extends StatelessWidget {
  const LofiPlayerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final music = context.watch<MusicController>();
    final stations = music.stations;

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
                  child: Text('Música lofi',
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                IconButton.filledTonal(
                  tooltip: music.isPlaying ? 'Pausar música' : 'Reproducir música',
                  onPressed: music.toggle,
                  icon: Icon(music.isPlaying ? Icons.pause : Icons.play_arrow),
                ),
                IconButton(
                  tooltip: 'Añadir enlace de YouTube Music',
                  onPressed: () => _showAddDialog(context),
                  icon: const Icon(Icons.playlist_add),
                ),
              ],
            ),
          ),
          YoutubePlayer(controller: music.player, aspectRatio: 16 / 9),
          for (var i = 0; i < stations.length; i++)
            ListTile(
              dense: true,
              selected: i == music.selectedIndex,
              leading: Icon(
                i == music.selectedIndex ? Icons.graphic_eq : Icons.radio,
              ),
              title: Text(stations[i].name),
              subtitle: stations[i].subtitle.isEmpty
                  ? null
                  : Text(stations[i].subtitle),
              trailing: music.isCustom(i)
                  ? IconButton(
                      tooltip: 'Quitar',
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => music.removeCustom(i),
                    )
                  : null,
              onTap: () => music.select(i),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Text(
              'Reproductor oficial de YouTube. Los anuncios los decide YouTube; '
              'con YouTube Premium iniciado en este navegador no aparecen.',
              style: Theme.of(context).textTheme.bodySmall,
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
          title: const Text('Añadir lista de YouTube Music'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: link,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'Enlace',
                    hintText: 'https://music.youtube.com/playlist?list=…',
                    errorText: error,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Nombre (opcional)'),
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
                  setState(() => error = 'No reconozco ese enlace de YouTube');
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
