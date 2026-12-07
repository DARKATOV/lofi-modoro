// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

enum MusicProvider { youtube, spotify, appleMusic, applePodcasts, amazonMusic }

extension MusicProviderInfo on MusicProvider {
  String get label => switch (this) {
        MusicProvider.youtube => 'YouTube',
        MusicProvider.spotify => 'Spotify',
        MusicProvider.appleMusic => 'Apple Music',
        MusicProvider.applePodcasts => 'Apple Podcasts',
        MusicProvider.amazonMusic => 'Amazon Music',
      };
}

/// Algo que se puede escuchar: lista, álbum, canción o podcast de un servicio.
///
/// - YouTube / YouTube Music: [videoId] y/o [playlistId] (iframe oficial con
///   API de mensajes: play/pausa desde la app).
/// - Resto: [embedUrl] (iframe oficial del servicio). Si es null, el servicio
///   no permite insertarlo y solo se ofrece abrirlo con [openUrl].
class MusicSource {
  const MusicSource({
    required this.id,
    required this.name,
    required this.provider,
    required this.openUrl,
    this.subtitle = '',
    this.isPodcast = false,
    this.isTrack = false,
    this.videoId,
    this.playlistId,
    this.embedUrl,
    this.embedHeight = 352,
  });

  final String id;
  final String name;
  final String subtitle;
  final MusicProvider provider;
  final bool isPodcast;
  final String openUrl;
  final String? videoId;
  final String? playlistId;
  final String? embedUrl;
  final double embedHeight;

  /// true si es una pista, canción o vídeo suelto (no una lista, álbum,
  /// mezcla o episodio). Estas suelen durar pocos minutos, así que cortan más
  /// a menudo con publicidad a mitad de un pomodoro de 25 minutos.
  ///
  /// Para un vídeo suelto de YouTube, [MusicController.addCustom] comprueba
  /// la duración real con la API de datos de YouTube y lo acepta si dura más
  /// de 25 minutos (ver [YoutubeDurationService]); para el resto de
  /// servicios este indicador sigue siendo el único criterio.
  final bool isTrack;

  bool get isYoutube => provider == MusicProvider.youtube;
  bool get isEmbeddable => playerUrl != null;

  /// URL del reproductor insertado. YouTube usa su reproductor oficial con la
  /// API de mensajes activada (enablejsapi=1) para poder pausarlo desde la app.
  String? get playerUrl {
    if (!isYoutube) return embedUrl;
    const base = 'https://www.youtube.com/embed';
    const params = 'enablejsapi=1&rel=0&playsinline=1';
    if (videoId != null && playlistId != null) {
      return '$base/$videoId?list=$playlistId&$params';
    }
    if (playlistId != null) return '$base/videoseries?list=$playlistId&$params';
    return '$base/$videoId?$params';
  }

  double get playerHeight => isYoutube ? 260 : embedHeight;

  MusicSource renamed(String newName) => MusicSource(
        id: id,
        name: newName,
        subtitle: subtitle,
        provider: provider,
        openUrl: openUrl,
        isPodcast: isPodcast,
        isTrack: isTrack,
        videoId: videoId,
        playlistId: playlistId,
        embedUrl: embedUrl,
        embedHeight: embedHeight,
      );
}

// ---------------------------------------------------------------------------
// Fuentes por defecto. Todas son MEZCLAS LARGAS DE UN SOLO VÍDEO, LISTAS o
// PODCASTS (no directos ni pistas cortas sueltas), así que los enlaces no
// caducan cuando un canal reinicia una emisión y, al reproducirse de forma
// continua, cortan menos con publicidad a mitad de un pomodoro de 25
// minutos. No se añaden vídeos, canciones ni episodios sueltos: solo
// mezclas largas, listas, álbumes o programas de podcast completos (ver
// [MusicSource.isTrack] y [MusicController.addCustom], que aplican un
// criterio equivalente a los enlaces que añade cada persona).
//
// Para YouTube se usan mezclas de un solo vídeo (no listas de muchas
// canciones cortas): dentro de una lista, YouTube sigue pasando de una
// canción a otra cada pocos minutos, y cada cambio de canción es una
// oportunidad de anuncio aunque la lista en sí sea muy larga. Un único
// vídeo de varias horas no tiene ese problema. Duraciones comprobadas a
// mano el 7 dic 2026 (sin API: se vio la duración real en la página de
// YouTube, canal oficial @LofiGirl).
// ---------------------------------------------------------------------------

/// Mezcla de un solo vídeo largo de YouTube (no una lista). [durationCheck]
/// es solo documentación de cuándo y cómo se comprobó que dura más de 25
/// min; no se usa en tiempo de ejecución.
MusicSource _ytMix(
  String videoId,
  String name,
  String subtitle, {
  required String durationCheck,
}) =>
    MusicSource(
      id: 'youtube:$videoId',
      name: name,
      subtitle: subtitle,
      provider: MusicProvider.youtube,
      videoId: videoId,
      isTrack: true,
      openUrl: 'https://music.youtube.com/watch?v=$videoId',
    );

MusicSource _spotify(String type, String spId, String name, String subtitle) =>
    MusicSource(
      id: 'spotify:$type:$spId',
      name: name,
      subtitle: subtitle,
      provider: MusicProvider.spotify,
      isPodcast: type == 'show' || type == 'episode',
      isTrack: type == 'track',
      openUrl: 'https://open.spotify.com/$type/$spId',
      embedUrl: 'https://open.spotify.com/embed/$type/$spId?theme=0',
    );

MusicSource _apple(String path, String name, String subtitle) => MusicSource(
      id: 'apple:$path',
      name: name,
      subtitle: subtitle,
      provider: MusicProvider.appleMusic,
      openUrl: 'https://music.apple.com/$path',
      embedUrl: 'https://embed.music.apple.com/$path',
      embedHeight: 450,
    );

final defaultSources = <MusicSource>[
  // YouTube — mezclas largas de un solo vídeo del canal oficial @LofiGirl
  // (antes eran listas de canciones cortas; ver comentario de arriba).
  _ytMix('8b3fqIBrNW0', 'lofi hip hop 📚', 'Lofi Girl · beats to relax/study to',
      durationCheck: '4h 05min, 7 dic 2026'),
  _ytMix('CBSlu_VMS9U', 'relaxing jazz 🌹', 'Lofi Girl · cozy music to study/chill',
      durationCheck: '3h 01min, 7 dic 2026'),
  _ytMix('3G3vzexbf64', 'relaxing piano 🎹', 'Lofi Girl · calm music to focus',
      durationCheck: '3h 00min, 7 dic 2026'),
  _ytMix('8Wpy_DOeaP8', 'acoustic guitar 🎸', 'Lofi Girl · chill music for work',
      durationCheck: '1h 02min, 7 dic 2026'),
  _ytMix('nx32Ue0AAA0', 'lofi rain 🌧️', 'Lofi Girl · lluvia y beats',
      durationCheck: '8h 00min, 7 dic 2026'),
  _ytMix('R_K7UqHplyA', 'synthwave 🌌', 'Lofi Girl · beats to chill/game to',
      durationCheck: '1h 00min, 7 dic 2026'),
  _ytMix('UJs6__K7gSY', 'sleep ambient 💤', 'Lofi Girl · relaxing music to sleep',
      durationCheck: '8h 00min, 7 dic 2026'),

  // Spotify — música
  _spotify('playlist', '0vvXsWCC9xrXsKd4FyS8kM', 'Lofi Girl',
      'Spotify · beats to relax/study to'),
  _spotify('playlist', '37i9dQZF1DWWQRwui0ExPn', 'lofi beats',
      'Spotify · lista oficial'),
  _spotify('playlist', '37i9dQZF1DWYoYGBbGKurt', 'lofi chill',
      'Spotify · lista oficial'),

  // Apple Music — listas oficiales de Apple
  _apple('es/playlist/lo-fi-chill/pl.1d5ead185d8a4a9089f3b952770b762c',
      'Lo-Fi Chill', 'Apple Music · lista oficial'),
  _apple('es/playlist/lo-fi-high-focus/pl.58ef457d679b4842921df41ed4e9e494',
      'Lo-Fi / High Focus', 'Apple Music · lista oficial'),

  // Podcasts populares en España (Spotify)
  _spotify('show', '2hH5wXIG5SCCSxbcbKsyg8', 'La Ruina', 'Podcast · comedia'),
  _spotify('show', '1jXeGsr1X2gpss332C8cAw', 'Nadie Sabe Nada',
      'Podcast · humor (SER)'),
  _spotify('show', '6V1DDzXVZg6wFXFo0SanY2', 'Estirando el chicle',
      'Podcast · humor y conversación'),
  _spotify('show', '0sGGLIDnnijRPLef7InllD', 'Entiende Tu Mente',
      'Podcast · psicología'),
  _spotify('show', '2xV7Vx7NQgAC8vMt2vZNnE', 'El Podcast de Marian Rojas Estapé',
      'Podcast · bienestar'),
  _spotify('show', '5iKz9gAsyuQ1xLG6MFLtQg', 'The Wild Project',
      'Podcast · entrevistas'),
];

// ---------------------------------------------------------------------------
// Parser de enlaces pegados por el usuario.
// ---------------------------------------------------------------------------

final _ytId = RegExp(r'^[A-Za-z0-9_-]{11}$');
final _ytList = RegExp(r'^(PL|OL|RD|UU|LL)[A-Za-z0-9_-]{10,}$');
final _iframeSrc = RegExp(r'''src\s*=\s*["']([^"']+)["']''');

/// Convierte un enlace (o el código `<iframe>` de "Insertar") de YouTube,
/// YouTube Music, Spotify, Apple Music, Apple Podcasts o Amazon Music en una
/// fuente reproducible. Devuelve null si no lo reconoce.
MusicSource? parseMusicLink(String input, {String? name}) {
  var text = input.trim();
  if (text.isEmpty) return null;

  final iframe = _iframeSrc.firstMatch(text);
  if (iframe != null) text = iframe.group(1)!.replaceAll('&amp;', '&');

  // spotify:playlist:ID
  final spUri = RegExp(r'^spotify:(playlist|album|track|show|episode|artist):([A-Za-z0-9]+)$')
      .firstMatch(text);
  if (spUri != null) {
    return _spotify(spUri.group(1)!, spUri.group(2)!, name ?? 'Mi Spotify', 'Spotify');
  }

  if (_ytId.hasMatch(text)) return _youtube(video: text, name: name);
  if (_ytList.hasMatch(text)) return _youtube(list: text, name: name);

  final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
  if (uri == null || uri.host.isEmpty) return null;
  final host = uri.host.toLowerCase();
  final segs = uri.pathSegments.where((s) => s.isNotEmpty).toList();

  // YouTube / YouTube Music
  if (host.contains('youtube.com') || host.contains('youtu.be')) {
    String? video = uri.queryParameters['v'];
    final list = uri.queryParameters['list'];
    if (video == null && host.contains('youtu.be') && segs.isNotEmpty) {
      video = segs.first;
    }
    if (video == null &&
        segs.length >= 2 &&
        const {'live', 'shorts', 'embed'}.contains(segs.first)) {
      video = segs[1];
    }
    if (video != null && !_ytId.hasMatch(video)) video = null;
    if (video == null && list == null) return null;
    return _youtube(video: video, list: list, name: name);
  }

  // Spotify (admite /intl-es/ y /embed/)
  if (host == 'open.spotify.com') {
    final s = segs
        .where((p) => !p.startsWith('intl-') && p != 'embed' && p != 'user')
        .toList();
    const types = {'playlist', 'album', 'track', 'show', 'episode', 'artist'};
    for (var i = 0; i < s.length - 1; i++) {
      if (types.contains(s[i])) {
        return _spotify(s[i], s[i + 1], name ?? 'Mi Spotify', 'Spotify');
      }
    }
    return null;
  }

  // Apple Music / Apple Podcasts
  if (host == 'music.apple.com' || host == 'embed.music.apple.com') {
    final path = segs.join('/');
    final q = uri.hasQuery ? '?${uri.query}' : '';
    return MusicSource(
      id: 'apple:$path$q',
      name: name ?? 'Mi Apple Music',
      subtitle: 'Apple Music',
      provider: MusicProvider.appleMusic,
      isTrack: segs.contains('song'),
      openUrl: 'https://music.apple.com/$path$q',
      embedUrl: 'https://embed.music.apple.com/$path$q',
      embedHeight: segs.contains('song') ? 175 : 450,
    );
  }
  if (host == 'podcasts.apple.com' || host == 'embed.podcasts.apple.com') {
    final path = segs.join('/');
    final q = uri.hasQuery ? '?${uri.query}' : '';
    return MusicSource(
      id: 'applepod:$path$q',
      name: name ?? 'Mi podcast',
      subtitle: 'Apple Podcasts',
      provider: MusicProvider.applePodcasts,
      isPodcast: true,
      openUrl: 'https://podcasts.apple.com/$path$q',
      embedUrl: 'https://embed.podcasts.apple.com/$path$q',
      embedHeight: 450,
    );
  }

  // Amazon Music: solo se puede insertar con el enlace de "Compartir → Insertar"
  // (music.amazon.xx/embed/...). Cualquier otro enlace se abre en Amazon Music.
  if (host.startsWith('music.amazon.')) {
    final isEmbed = segs.isNotEmpty && segs.first == 'embed';
    return MusicSource(
      id: 'amazon:${uri.path}${uri.hasQuery ? '?${uri.query}' : ''}',
      name: name ?? 'Mi Amazon Music',
      subtitle: isEmbed ? 'Amazon Music' : 'Amazon Music · se abre en la app',
      provider: MusicProvider.amazonMusic,
      isPodcast: segs.contains('podcasts'),
      isTrack: segs.contains('tracks'),
      openUrl: uri.toString(),
      embedUrl: isEmbed ? uri.toString() : null,
    );
  }

  return null;
}

MusicSource _youtube({String? video, String? list, String? name}) {
  final openUrl = list != null
      ? 'https://music.youtube.com/playlist?list=$list'
      : 'https://music.youtube.com/watch?v=$video';
  return MusicSource(
    id: 'youtube:${list ?? video}',
    name: name ?? (list != null ? 'Mi lista de YouTube' : 'Mi vídeo de YouTube'),
    subtitle: 'YouTube Music',
    provider: MusicProvider.youtube,
    isTrack: list == null,
    videoId: video,
    playlistId: list,
    openUrl: openUrl,
  );
}
