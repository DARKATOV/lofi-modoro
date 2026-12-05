// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

/// Una fuente de música de YouTube / YouTube Music: un vídeo (o directo)
/// y/o una lista de reproducción.
class LofiStation {
  const LofiStation({
    required this.name,
    this.subtitle = '',
    this.videoId,
    this.playlistId,
  }) : assert(videoId != null || playlistId != null);

  final String name;
  final String subtitle;
  final String? videoId;
  final String? playlistId;

  Map<String, dynamic> toJson() => {
        'name': name,
        'subtitle': subtitle,
        'videoId': videoId,
        'playlistId': playlistId,
      };

  factory LofiStation.fromJson(Map<String, dynamic> j) => LofiStation(
        name: j['name'] as String,
        subtitle: j['subtitle'] as String? ?? '',
        videoId: j['videoId'] as String?,
        playlistId: j['playlistId'] as String?,
      );
}

/// Emisoras por defecto: directos oficiales 24/7 del canal Lofi Girl
/// (IDs comprobados el 5 dic 2026 en youtube.com/@LofiGirl/streams).
/// OJO: Lofi Girl cambia el ID cuando reinicia un directo; si alguno sale
/// "Video unavailable", coge el nuevo ID de esa página y cámbialo aquí.
/// Se reproducen con el reproductor embebido oficial de YouTube; la app no
/// descarga ni redistribuye el audio.
const defaultStations = <LofiStation>[
  LofiStation(
    name: 'lofi hip hop radio 📚',
    subtitle: 'Lofi Girl · beats to relax/study to',
    videoId: 'rFZHOHl-L8A',
  ),
  LofiStation(
    name: 'jazz lofi radio 🎷',
    subtitle: 'Lofi Girl · beats to chill/study to',
    videoId: 'E2vONfzoyRI',
  ),
  LofiStation(
    name: 'relaxing piano radio 🎹',
    subtitle: 'Lofi Girl · calm music to focus to',
    videoId: 'N0snMcR6aaA',
  ),
  LofiStation(
    name: 'chill guitar radio 🎸',
    subtitle: 'Lofi Girl · music to study/relax to',
    videoId: 'E_XmwjgRLz8',
  ),
  LofiStation(
    name: 'lofi hip hop radio 💤',
    subtitle: 'Lofi Girl · beats to sleep/chill to',
    videoId: 'JD-kMIpDfnY',
  ),
  LofiStation(
    name: 'synthwave radio 🌌',
    subtitle: 'Lofi Girl · beats to chill/game to',
    videoId: '4xDzrJKXOOY',
  ),
];

/// Extrae vídeo y/o lista de un enlace de YouTube o YouTube Music.
/// Acepta: youtube.com/watch?v=…&list=…, music.youtube.com/watch?v=…,
/// music.youtube.com/playlist?list=…, youtu.be/…, /live/…, o un ID suelto.
LofiStation? parseYoutubeLink(String input, {String? name}) {
  final text = input.trim();
  if (text.isEmpty) return null;

  final idPattern = RegExp(r'^[A-Za-z0-9_-]{11}$');
  if (idPattern.hasMatch(text)) {
    return LofiStation(name: name ?? 'Mi vídeo', videoId: text);
  }
  if (RegExp(r'^(PL|OL|RD|UU|LL)[A-Za-z0-9_-]{10,}$').hasMatch(text)) {
    return LofiStation(name: name ?? 'Mi lista', playlistId: text);
  }

  final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
  if (uri == null || !uri.host.contains('youtu')) return null;

  String? video = uri.queryParameters['v'];
  final list = uri.queryParameters['list'];
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();

  if (video == null && uri.host.contains('youtu.be') && segments.isNotEmpty) {
    video = segments.first;
  }
  if (video == null &&
      segments.length >= 2 &&
      const {'live', 'shorts', 'embed'}.contains(segments.first)) {
    video = segments[1];
  }
  if (video != null && !idPattern.hasMatch(video)) video = null;

  if (video == null && list == null) return null;
  return LofiStation(
    name: name ?? (list != null ? 'Mi lista' : 'Mi vídeo'),
    videoId: video,
    playlistId: list,
  );
}
