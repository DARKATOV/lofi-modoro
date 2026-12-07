// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/music_sources.dart';
import '../services/embed/embed_bridge.dart';
import '../services/youtube_duration_service.dart';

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
  MusicController(this._prefs, {YoutubeDurationService? youtubeDuration})
      : _youtubeDuration = youtubeDuration ?? YoutubeDurationService() {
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
    autoContinue = _prefs?.getBool(_kAutoContinue) ?? true;
    fallbackOrder = _decodeProviderOrder(_prefs?.getString(_kFallbackOrder)) ??
        const [
          MusicProvider.youtube,
          MusicProvider.spotify,
          MusicProvider.appleMusic,
        ];
    listenToEmbeds(_onEmbedMessage);
    if (_current.isYoutube) _subscribeIfYoutube();
  }

  static const _kCustom = 'music.custom.v2';
  static const _kSelected = 'music.selectedId';
  static const _kAutoContinue = 'music.autoContinue';
  static const _kFallbackOrder = 'music.fallbackOrder';

  static String _ytCommand(String func, {List<Object> args = const []}) =>
      jsonEncode({'event': 'command', 'func': func, 'args': args});

  /// Mensaje de suscripción del reproductor de YouTube (API de mensajes):
  /// hace falta mandarlo para que empiece a avisar de sus cambios de estado.
  static String _ytListening() =>
      jsonEncode({'event': 'listening', 'id': 'widget', 'channel': 'widget'});

  static List<MusicProvider>? _decodeProviderOrder(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final order = <MusicProvider>[];
    for (final name in raw.split(',')) {
      try {
        order.add(MusicProvider.values.byName(name));
      } catch (_) {}
    }
    return order.isEmpty ? null : order;
  }

  final SharedPreferences? _prefs;
  final YoutubeDurationService _youtubeDuration;
  final List<_Custom> _custom = [];
  late MusicSource _current;
  MusicFilter _filter = MusicFilter.all;
  bool _youtubePlaying = false;
  int _playerGeneration = 0;
  Timer? _previewTimer;

  /// Si está activo, al terminar una fuente (o agotarse su vista previa) se
  /// pasa sola a la siguiente, sin tocar nada (issue #4).
  late bool autoContinue;

  /// Orden de proveedores de reserva cuando la fuente actual falla o da
  /// error: se prueba el siguiente de la lista (issue #5).
  late List<MusicProvider> fallbackOrder;

  /// Último aviso de cambio automático de fuente (fallo o fin de la cola),
  /// para que la UI lo muestre una vez y lo descarte.
  String? lastNotice;

  void dismissNotice() {
    if (lastNotice == null) return;
    lastNotice = null;
    notifyListeners();
  }

  void setAutoContinue(bool value) {
    if (autoContinue == value) return;
    autoContinue = value;
    _prefs?.setBool(_kAutoContinue, value);
    _previewTimer?.cancel();
    notifyListeners();
  }

  void setFallbackOrder(List<MusicProvider> order) {
    fallbackOrder = List.unmodifiable(order);
    _prefs?.setString(
      _kFallbackOrder,
      fallbackOrder.map((p) => p.name).join(','),
    );
    notifyListeners();
  }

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
    _previewTimer?.cancel();
    notifyListeners();
    if (s.isYoutube) {
      _subscribeIfYoutube();
    } else {
      _armPreviewTimerIfNeeded();
    }
  }

  /// Pasa a la siguiente fuente de la lista completa (issue #4). Con una
  /// sola fuente, la relanza (bucle) en vez de quedarse parada.
  void advanceToNext() {
    final list = sources;
    if (list.isEmpty) return;
    if (list.length == 1) {
      _loopCurrent();
      return;
    }
    final i = list.indexWhere((s) => s.id == _current.id);
    final nextIndex = i < 0 ? 0 : (i + 1) % list.length;
    select(list[nextIndex]);
  }

  /// La fuente actual ha fallado o se ha agotado su vista previa: prueba el
  /// siguiente proveedor de [fallbackOrder] (issue #5). Como mucho da una
  /// vuelta completa a la cola antes de rendirse, para no entrar en bucle.
  void handlePlaybackFailure() {
    final order = fallbackOrder;
    if (order.isEmpty) {
      lastNotice = 'No se pudo seguir reproduciendo.';
      notifyListeners();
      return;
    }
    final startIndex = order.indexOf(_current.provider);
    final base = startIndex < 0 ? 0 : startIndex;
    for (var step = 1; step <= order.length; step++) {
      final provider = order[(base + step) % order.length];
      final candidate = sources.firstWhere(
        (s) => s.provider == provider && s.id != _current.id,
        orElse: () => _current,
      );
      if (candidate.id != _current.id) {
        lastNotice = 'Esa fuente ha fallado: paso a ${provider.label}.';
        select(candidate);
        return;
      }
    }
    lastNotice = 'No se pudo seguir reproduciendo: todas las fuentes han fallado.';
    notifyListeners();
  }

  void _loopCurrent() {
    _playerGeneration++;
    notifyListeners();
    if (_current.isYoutube) {
      _subscribeIfYoutube();
      Future.delayed(const Duration(milliseconds: 800), play);
    } else {
      _armPreviewTimerIfNeeded();
    }
  }

  /// Manda la suscripción a eventos de estado/error de YouTube. Se repite
  /// tras un pequeño margen porque no hay forma de saber si el iframe ya
  /// terminó de cargar (ver HANDOFF.md: pendiente de probar a mano).
  void _subscribeIfYoutube() {
    Future.delayed(const Duration(milliseconds: 700), () {
      postToEmbeds(_ytListening());
      postToEmbeds(_ytCommand('addEventListener', args: const ['onStateChange']));
      postToEmbeds(_ytCommand('addEventListener', args: const ['onError']));
    });
  }

  /// Spotify, Apple Music y Amazon Music no avisan cuando se acaba la vista
  /// previa de 30 s (sin sesión iniciada en el navegador): se asume ese
  /// tiempo como margen prudente, solo si [autoContinue] está activo. Si hay
  /// sesión iniciada y suena la canción completa, este aviso no hace nada
  /// porque para entonces ya se habrá elegido otra fuente de forma normal.
  void _armPreviewTimerIfNeeded() {
    if (!autoContinue || _current.isYoutube || _current.isPodcast) return;
    _previewTimer = Timer(const Duration(seconds: 30), () {
      handlePlaybackFailure();
    });
  }

  /// Mensaje recibido del reproductor insertado de YouTube (API de mensajes).
  void _onEmbedMessage(Object? data) {
    if (!_current.isYoutube || data is! Map) return;
    final event = data['event'];
    if (event == 'onError') {
      handlePlaybackFailure();
      return;
    }
    int? state;
    final info = data['info'];
    if (event == 'onStateChange' && info is int) {
      state = info;
    } else if (event == 'infoDelivery' &&
        info is Map &&
        info['playerState'] is int) {
      state = info['playerState'] as int;
    }
    if (state == 0) {
      // Vídeo o lista terminada.
      _youtubePlaying = false;
      if (autoContinue) {
        advanceToNext();
      } else {
        notifyListeners();
      }
    }
  }

  /// Añade un enlace de cualquier servicio soportado.
  ///
  /// Devuelve null si se añadió bien, o un mensaje de error si el enlace no
  /// se reconoce o es una pista/canción/vídeo suelto demasiado corta (solo
  /// se aceptan listas, álbumes, mezclas largas, episodios de podcast
  /// completos, o vídeos sueltos de YouTube de más de 25 minutos reales,
  /// para que la música no se corte con publicidad a mitad de un pomodoro).
  ///
  /// Para un vídeo suelto de YouTube, comprueba la duración real con la
  /// API de datos de YouTube (ver [YoutubeDurationService]); si no hay
  /// clave de API configurada o la consulta falla, se rechaza igual que
  /// antes, de forma conservadora. Para una canción suelta de Spotify o
  /// Apple Music no hay forma sencilla de comprobar la duración real sin
  /// credenciales más complejas (OAuth / token firmado), así que de momento
  /// se siguen rechazando sin excepción.
  Future<String?> addCustom(String link, {String? name}) async {
    final s = parseMusicLink(link, name: name);
    if (s == null) return 'No reconozco ese enlace';
    if (s.isTrack) {
      if (s.isYoutube && s.videoId != null) {
        final duration = await _youtubeDuration.fetchDuration(s.videoId!);
        if (duration == null) {
          return 'No se ha podido comprobar la duración de ese vídeo de '
              'YouTube, así que no se añade: pega una lista, álbum, mezcla '
              'larga o episodio de podcast, o un vídeo suelto de más de 25 '
              'minutos.';
        }
        if (duration < minYoutubeTrackDuration) {
          return 'Ese vídeo dura ${_formatDuration(duration)}, menos de 25 '
              'minutos: pega una lista, álbum, mezcla larga o episodio de '
              'podcast, o un vídeo suelto más largo.';
        }
        // Vídeo suelto pero de más de 25 minutos reales: se acepta.
      } else {
        return 'Pega una lista, álbum, mezcla larga o episodio de podcast, '
            'no una canción o vídeo suelto: duran poco y cortan más con '
            'publicidad.';
      }
    }
    _custom.removeWhere((c) => c.source.id == s.id);
    _custom.add(_Custom(link.trim(), s));
    _saveCustom();
    _filter = MusicFilter.mine;
    _page = 0;
    select(s);
    return null;
  }

  static String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}min';
    return '${m}min';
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
    _previewTimer?.cancel();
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

  @override
  void dispose() {
    _previewTimer?.cancel();
    super.dispose();
  }
}

class _Custom {
  _Custom(this.link, this.source);
  final String link;
  final MusicSource source;
}
