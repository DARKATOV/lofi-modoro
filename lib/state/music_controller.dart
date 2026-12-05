// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../data/lofi_stations.dart';

/// Envuelve el reproductor embebido oficial de YouTube (IFrame API).
/// Sirve tanto para enlaces de YouTube como de YouTube Music (mismos IDs).
class MusicController extends ChangeNotifier {
  MusicController(this._prefs) {
    final raw = _prefs?.getString(_kCustom);
    if (raw != null) {
      try {
        _custom.addAll((jsonDecode(raw) as List<dynamic>)
            .map((e) => LofiStation.fromJson(e as Map<String, dynamic>)));
      } catch (_) {}
    }
    final savedIndex = _prefs?.getInt(_kSelected) ?? 0;
    _selected = savedIndex.clamp(0, stations.length - 1);

    player = YoutubePlayerController(
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: false,
        strictRelatedVideos: true,
        enableCaption: false,
        loop: true,
      ),
    );
    _cue(current);
  }

  static const _kCustom = 'music.custom';
  static const _kSelected = 'music.selected';

  final SharedPreferences? _prefs;
  final List<LofiStation> _custom = [];
  late final YoutubePlayerController player;
  int _selected = 0;
  bool _wantsPlaying = false;

  List<LofiStation> get stations => [...defaultStations, ..._custom];
  int get selectedIndex => _selected;
  LofiStation get current => stations[_selected];
  bool get isPlaying => _wantsPlaying;
  bool isCustom(int index) => index >= defaultStations.length;

  void select(int index) {
    if (index < 0 || index >= stations.length) return;
    _selected = index;
    _prefs?.setInt(_kSelected, index);
    if (_wantsPlaying) {
      _load(current);
    } else {
      _cue(current);
    }
    notifyListeners();
  }

  /// Añade un enlace de YouTube / YouTube Music. Devuelve false si no es válido.
  bool addCustom(String link, {String? name}) {
    final station = parseYoutubeLink(link, name: name);
    if (station == null) return false;
    _custom.add(station);
    _saveCustom();
    select(stations.length - 1);
    return true;
  }

  void removeCustom(int index) {
    if (!isCustom(index)) return;
    _custom.removeAt(index - defaultStations.length);
    _saveCustom();
    if (_selected >= stations.length) _selected = 0;
    select(_selected);
  }

  Future<void> play() async {
    _wantsPlaying = true;
    notifyListeners();
    await player.playVideo();
  }

  Future<void> pause() async {
    _wantsPlaying = false;
    notifyListeners();
    await player.pauseVideo();
  }

  Future<void> toggle() => _wantsPlaying ? pause() : play();

  void _cue(LofiStation s) {
    if (s.playlistId != null) {
      player.cuePlaylist(list: [s.playlistId!], listType: ListType.playlist);
    } else {
      player.cueVideoById(videoId: s.videoId!);
    }
  }

  void _load(LofiStation s) {
    if (s.playlistId != null) {
      player.loadPlaylist(list: [s.playlistId!], listType: ListType.playlist);
    } else {
      player.loadVideoById(videoId: s.videoId!);
    }
  }

  void _saveCustom() {
    _prefs?.setString(
      _kCustom,
      jsonEncode(_custom.map((s) => s.toJson()).toList()),
    );
  }

  @override
  void dispose() {
    player.close();
    super.dispose();
  }
}
