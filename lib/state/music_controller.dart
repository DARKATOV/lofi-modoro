// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/music_sources.dart';
import '../services/embed/embed_bridge.dart';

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

/// Música de varios servicios, siempre con su reproductor oficial insertado.
///
/// - YouTube / YouTube Music: play y pausa desde la app (API de mensajes del
///   reproductor) y arranque automático al empezar un bloque de foco.
/// - Spotify, Apple Music, Apple Podcasts y Amazon Music: se le da al play
///   dentro del propio reproductor; para pararlo se recarga ([playerGeneration]).
class MusicController extends ChangeNotifier {
  MusicController(this._prefs) {
    final raw = _prefs?.getString(_kCustom);
    if (raw != null) {
      try {
        for (final e in jsonDecode(raw) as List<dynamic>) {
          final m = e as Map<String, dynamic>;
          final link = m['link'] as String;
          final s = parseMusicLink(link, name: m['name'] as String?);
          if (s != null) _custom.add(_Custom(link, s));
        }
      } catch (_) {}
    }
    final savedId = _prefs?.getString(_kSelected);
    _current = sources.firstWhere(
      (s) => s.id == savedId,
      orElse: () => defaultSources.first,
    );
  }

  static const _kCustom = 'music.custom.v2';
  static const _kSelected = 'music.selectedId';

  static String _ytCommand(String func) =>
      jsonEncode({'event': 'command', 'func': func, 'args': <Object>[]});

  final SharedPreferences? _prefs;
  final List<_Custom> _custom = [];
  late MusicSource _current;
  MusicFilter _filter = MusicFilter.all;
  bool _youtubePlaying = false;
  int _playerGeneration = 0;

  /// Paginación de la pestaña "Todo": como mezcla las fuentes de todos los
  /// proveedores, puede ser muy larga. Se muestra como mucho [_pageSize] a la
  /// vez (máximo [maxPageSize]) para que la tarjeta no quede mucho más alta
  /// que el resto de tarjetas de la columna izquierda.
  static const maxPageSize = 9;
  int _pageSize = maxPageSize;
  int _page = 0;

  List<MusicSource> get customSources => _custom.map((c) => c.source).toList();
  List<MusicSource> get sources => [...defaultSources, ...customSources];
  MusicSource get current => _current;
  MusicFilter get filter => _filter;

  int get pageSize => _pageSize;

  /// Número de páginas de la pestaña "Todo" (1 en el resto de pestañas).
  int get pageCount {
    if (_filter != MusicFilter.all) return 1;
    final total = visibleSources.length;
    if (total == 0) return 1;
    return (total / _pageSize).ceil();
  }

  /// Página actual (0-indexada), ajustada por si cambió el tamaño de página.
  int get page => _page.clamp(0, pageCount - 1);

  /// Fuentes a mostrar: en "Todo" solo la página actual; en el resto, todas.
  List<MusicSource> get pagedSources {
    if (_filter != MusicFilter.all) return visibleSources;
    final start = page * _pageSize;
    return visibleSources.skip(start).take(_pageSize).toList();
  }

  /// La UI mide cuánto sitio tiene disponible y propone un tamaño de página
  /// (como mucho [maxPageSize]). Si cambia, se vuelve a la primera página.
  void setPageSize(int size) {
    final clamped = size.clamp(1, maxPageSize);
    if (clamped == _pageSize) return;
    _pageSize = clamped;
    _page = 0;
    notifyListeners();
  }

  void nextPage() {
    if (page + 1 >= pageCount) return;
    _page = page + 1;
    notifyListeners();
  }

  void prevPage() {
    if (page <= 0) return;
    _page = page - 1;
    notifyListeners();
  }

  /// Cambia para forzar que el reproductor se recargue (= se pare).
  int get playerGeneration => _playerGeneration;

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
    _page = 0;
    notifyListeners();
  }

  void select(MusicSource s) {
    _current = s;
    _youtubePlaying = false;
    _prefs?.setString(_kSelected, s.id);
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
    _page = 0;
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
    postToEmbeds(_ytCommand('playVideo'));
    notifyListeners();
  }

  /// Para la música sea cual sea el servicio.
  Future<void> pause() async {
    if (_current.isYoutube) {
      _youtubePlaying = false;
      postToEmbeds(_ytCommand('pauseVideo'));
    } else {
      _playerGeneration++;
    }
    notifyListeners();
  }

  Future<void> toggle() => isPlaying ? pause() : play();

  void _saveCustom() {
    _prefs?.setString(
      _kCustom,
      jsonEncode([
        for (final c in _custom) {'link': c.link, 'name': c.source.name},
      ]),
    );
  }
}

class _Custom {
  _Custom(this.link, this.source);
  final String link;
  final MusicSource source;
}
