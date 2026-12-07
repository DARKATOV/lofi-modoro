// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter_test/flutter_test.dart';
import 'package:lofi_modoro/data/music_sources.dart';
import 'package:lofi_modoro/state/music_controller.dart';

void main() {
  group('MusicController · reproducción automática (issue #4)', () {
    test('autoContinue está activo por defecto', () {
      final m = MusicController(null);
      addTearDown(m.dispose);
      expect(m.autoContinue, isTrue);
    });

    test('setAutoContinue cambia el valor y avisa a los listeners', () {
      final m = MusicController(null);
      addTearDown(m.dispose);
      var notified = false;
      m.addListener(() => notified = true);
      m.setAutoContinue(false);
      expect(m.autoContinue, isFalse);
      expect(notified, isTrue);
    });

    test('advanceToNext pasa a la siguiente fuente de la lista completa', () {
      final m = MusicController(null);
      addTearDown(m.dispose);
      final list = m.sources;
      expect(list.length, greaterThan(1));
      final first = m.current;
      m.advanceToNext();
      expect(m.current.id, list[1].id);
      expect(m.current.id, isNot(first.id));
    });

    test('advanceToNext da la vuelta al llegar al final de la lista', () {
      final m = MusicController(null);
      addTearDown(m.dispose);
      final list = m.sources;
      m.select(list.last);
      m.advanceToNext();
      expect(m.current.id, list.first.id);
    });
  });

  group('MusicController · cambio automático de proveedor (issue #5)', () {
    test('el orden de proveedores por defecto es YouTube → Spotify → Apple', () {
      final m = MusicController(null);
      addTearDown(m.dispose);
      expect(m.fallbackOrder, [
        MusicProvider.youtube,
        MusicProvider.spotify,
        MusicProvider.appleMusic,
      ]);
    });

    test('un fallo pasa al siguiente proveedor de la cola', () {
      final m = MusicController(null);
      addTearDown(m.dispose);
      final youtubeSource =
          m.sources.firstWhere((s) => s.provider == MusicProvider.youtube);
      m.select(youtubeSource);
      m.handlePlaybackFailure();
      expect(m.current.provider, MusicProvider.spotify);
      expect(m.lastNotice, isNotNull);
    });

    test('da como mucho una vuelta a la cola sin entrar en bucle', () {
      final m = MusicController(null);
      addTearDown(m.dispose);
      // No hay fuentes de Amazon Music por defecto: si es el único proveedor
      // de la cola, no hay a dónde cambiar y debe avisar sin repetir.
      m.setFallbackOrder([MusicProvider.amazonMusic]);
      final youtubeSource =
          m.sources.firstWhere((s) => s.provider == MusicProvider.youtube);
      m.select(youtubeSource);
      final before = m.current.id;
      m.handlePlaybackFailure();
      expect(m.current.id, before);
      expect(m.lastNotice, isNotNull);
    });

    test('dismissNotice limpia el aviso', () {
      final m = MusicController(null);
      addTearDown(m.dispose);
      final youtubeSource =
          m.sources.firstWhere((s) => s.provider == MusicProvider.youtube);
      m.select(youtubeSource);
      m.handlePlaybackFailure();
      expect(m.lastNotice, isNotNull);
      m.dismissNotice();
      expect(m.lastNotice, isNull);
    });

    test('setFallbackOrder se guarda y se puede volver a leer', () {
      final m = MusicController(null);
      addTearDown(m.dispose);
      m.setFallbackOrder([MusicProvider.spotify, MusicProvider.youtube]);
      expect(m.fallbackOrder, [MusicProvider.spotify, MusicProvider.youtube]);
    });
  });
}
