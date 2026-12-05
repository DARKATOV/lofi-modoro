// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../data/music_sources.dart';

/// Filtros de la lista de fuentes.
enum MusicFilter { all, youtube, spotify, apple, podcasts, mine }

extension MusicFilterLabel on MusicFilter {
  String get label => switch (this) {
        MusicFilter.all => 'Todo',
        MusicFilter.youtube => 'YouTube',
        MusicFilter.spotify => 'Spotify',
        MusicFilter.apple => 'Apple Music',
        MusicFilter.podcasts => 'Podcasts',
        MusicFilter.mine => 'Mis enlaces',
      };
}

/// Música de varios servicios.
///
/// - YouTube / YouTube Music: reproductor con API (play/pausa reales y
///   arranque automático al empezar un bloque de foco).
/// - Spotify, Apple Music, Apple Podcasts y Amazon Music: reproductor oficial
///   insertado. Se le da al play dentro del propio reproductor; para pararlo
///   al acabar una fase se recarga el reproductor ([embedGeneration]).
class MusicController extends ChangeNotifier {
  MusicController(this._prefs) {
    final raw = _prefs?.getString(_kCustom);
    if (raw != null) {
      try {
        for (final e in jsonDecode(raw) as List<dynamic>) {
          final m = e as Map<String, dynamic>;
          final s = parseMusicLink(m['link'] as String, name: m['name'] as String?);
          if (s != null) _custom.add(_Custom(m['link'] as String, s));
        }
      } catch (_) {}
    }
    final savedId = _prefs?.getString(_kSelected);
    _current = sources.firstWhere(
      (s) => s.id == savedId,
      orElse: () => defaultSources.first,
    );

    player = YoutubePlayerController(
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: false,
        strictRelatedVideos: true,
        enableCaption: false,
        loop: true,
      ),
    );
    if (_current.isYoutube) _cueYoutube(_current);
  }

  static const _kCustom = 'music.custom.v2';
  static const _kSelected = 'music.selectedId';

  final SharedPreferences? _prefs;
  final List<_Custom> _custom = [];
  late final YoutubePlayerController player;
  late MusicSource _current;
  MusicFilter _filter = MusicFilter.all;
  bool _youtubePlaying = false;
  int _embedGeneration = 0;

  List<MusicSource> get customSources => _custom.map((c) => c.source).toList();
  List<MusicSource> get sources => [...defaultSources, ...customSources];
  MusicSource get current => _current;
  MusicFilter get filter => _filter;

  /// Cambia para forzar que el reproductor insertado se recargue (= se pare).
  int get embedGeneration => _embedGeneration;

  /// Solo YouTube permite controlar el play/pausa desde la app.
  bool get canControlPlayback => _current.isYoutube;
  bool get isPlaying => _current.isYoutube && _youtubePlaying;
  bool isCustom(MusicSource s) => _custom.any((c) => c.source.id == s.id);

  List<MusicSource> get visibleSources => switch (_filter) {
        MusicFilter.all => sources,
        MusicFilter.youtube => sources.where((s) => s.isYoutube).toList(),
        MusicFilter.spotify => sources
            .where((s) => s.provider == MusicProvider.spotify && !s.isPodcast)
            .toList(),
        MusicFilter.apple => sources
            .where((s) => s.provider == MusicProvider.appleMusic)
            .toList(),
        MusicFilter.podcasts => sources.where((s) => s.isPodcast).toList(),
        MusicFilter.mine => customSources,
      };

  void setFilter(MusicFilter f) {
    _filter = f;
    notifyListeners();
  }

  void select(MusicSource s) {
    final wasPlayingYoutube = isPlaying;
    if (_current.isYoutube && !s.isYoutube) {
      player.pauseVideo();
      _youtubePlaying = false;
    }
    _current = s;
    _prefs?.setString(_kSelected, s.id);
    if (s.isYoutube) {
      wasPlayingYoutube ? _loadYoutube(s) : _cueYoutube(s);
    }
    notifyListeners();
  }

  /// Añade un enlace de cualquier servicio soportado. False si no es válido.
  bool addCustom(String link, {String? name}) {
    final s = parseMusicLink(link, name: name);
    if (s == null) return false;
    _custom.removeWhere((c) => c.source.id == s.id);
    _custom.add(_Custom(link.trim(), s));
    _saveCustom();
    _filter = MusicFilter.mine;
    select(s);
    return true;
  }

  void removeCustom(MusicSource s) {
    _custom.removeWhere((c) => c.source.id == s.id);
    _saveCustom();
    if (_current.id == s.id) {
      select(defaultSources.first);
    } else {
      notifyListeners();
    }
  }

  Future<void> play() async {
    if (!_current.isYoutube) return;
    _youtubePlaying = true;
    notifyListeners();
    await player.playVideo();
  }

  /// Para la música sea cual sea el servicio.
  Future<void> pause() async {
    if (_current.isYoutube) {
      _youtubePlaying = false;
      notifyListeners();
      await player.pauseVideo();
    } else {
      _embedGeneration++;
      notifyListeners();
    }
  }

  Future<void> toggle() => isPlaying ? pause() : play();

  void _cueYoutube(MusicSource s) {
    if (s.playlistId != null) {
      player.cuePlaylist(list: [s.playlistId!], listType: ListType.playlist);
    } else if (s.videoId != null) {
      player.cueVideoById(videoId: s.videoId!);
    }
  }

  void _loadYoutube(MusicSource s) {
    if (s.playlistId != null) {
      player.loadPlaylist(list: [s.playlistId!], listType: ListType.playlist);
    } else if (s.videoId != null) {
      player.loadVideoById(videoId: s.videoId!);
    }
  }

  void _saveCustom() {
    _prefs?.setString(
      _kCustom,
      jsonEncode([
        for (final c in _custom) {'link': c.link, 'name': c.source.name},
      ]),
    );
  }

  @override
  void dispose() {
    player.close();
    super.dispose();
  }
}

class _Custom {
  _Custom(this.link, this.source);
  final String link;
  final MusicSource source;
}
