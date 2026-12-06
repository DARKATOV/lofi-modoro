// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter_test/flutter_test.dart';
import 'package:lofi_pomodoro/state/music_controller.dart';

void main() {
  group('MusicController · paginación de "Todo"', () {
    test('por defecto muestra como mucho 9 fuentes', () {
      final m = MusicController(null);
      expect(m.filter, MusicFilter.all);
      expect(m.pageSize, MusicController.maxPageSize);
      expect(m.pagedSources.length, lessThanOrEqualTo(9));
      expect(m.pagedSources.length, 9);
    });

    test('el resto de pestañas no se pagina', () {
      final m = MusicController(null);
      m.setFilter(MusicFilter.youtube);
      expect(m.pageCount, 1);
      expect(m.pagedSources, m.visibleSources);
    });

    test('setPageSize nunca pasa de 9 y reinicia a la página 1', () {
      final m = MusicController(null);
      m.setPageSize(20);
      expect(m.pageSize, MusicController.maxPageSize);

      m.setPageSize(5);
      expect(m.pageSize, 5);
      m.nextPage();
      expect(m.page, 1);

      m.setPageSize(5); // mismo tamaño: no reinicia la página
      expect(m.page, 1);
      m.setPageSize(3); // tamaño distinto: vuelve a la página 1
      expect(m.page, 0);
    });

    test('nextPage / prevPage recorren toda la lista sin salirse', () {
      final m = MusicController(null);
      m.setPageSize(5);
      final total = m.visibleSources.length;
      final pages = (total / 5).ceil();
      expect(m.pageCount, pages);

      for (var i = 1; i < pages; i++) {
        m.nextPage();
      }
      expect(m.page, pages - 1);
      m.nextPage(); // no hay página siguiente: se queda igual
      expect(m.page, pages - 1);

      // Vuelve al principio para recorrer todas las páginas desde la 1.
      for (var i = 0; i < pages; i++) {
        m.prevPage();
      }
      expect(m.page, 0);

      final seen = <String>{};
      for (var i = 0; i < pages; i++) {
        seen.addAll(m.pagedSources.map((s) => s.id));
        m.nextPage();
      }
      expect(seen.length, total);

      // ya en la última página: prevPage repetido no debe bajar de 0
      for (var i = 0; i < pages + 2; i++) {
        m.prevPage();
      }
      expect(m.page, 0);
    });

    test('cambiar de filtro vuelve a la página 1', () {
      final m = MusicController(null);
      m.setPageSize(5);
      m.nextPage();
      expect(m.page, 1);
      m.setFilter(MusicFilter.spotify);
      m.setFilter(MusicFilter.all);
      expect(m.page, 0);
    });
  });
}
