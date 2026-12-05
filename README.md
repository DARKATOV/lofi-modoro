# 🍅 Lofi Pomodoro

Temporizador Pomodoro sencillo con checklist, "tema de ahora" y música lofi integrada.
Hecho en **Flutter**: hoy se publica como **app web** y el mismo código está preparado para Android, iOS, Windows, macOS y Linux.

**▶ Pruébala:** https://darkatov.github.io/lofi-pomodoro/

---

## Funciones

| Función | Detalle |
|---|---|
| ⏱️ Pomodoro | Foco 25 min · descanso corto 5 · descanso largo 15 cada 4 pomodoros (todo configurable en ⚙️). La cuenta atrás se ve también en el título de la pestaña. |
| 🎯 Tema actual | Campo "Ahora mismo" para escribir en qué estás. Se muestra encima del reloj. También puedes fijar cualquier tarea como tema con el icono 🎯. |
| ✅ Checklist | Añadir, marcar, reordenar (arrastrar), borrar y limpiar las hechas. |
| 🎧 Música lofi | Reproductor oficial de YouTube con emisoras lofi 24/7 y botón para añadir tus listas de **YouTube Music** pegando el enlace. |
| 🔔 Alarma | Al acabar cada fase **se para la música y suena una alarma** (sonido propio del proyecto), con aviso para empezar la siguiente fase. |
| 💾 Guardado local | Tareas, tema, ajustes y listas se guardan en el navegador (sin cuentas ni servidores). |

### Sobre música, derechos y anuncios
- La música **no se aloja ni se descarga**: se reproduce con el reproductor embebido oficial de YouTube, así que escucharla es como hacerlo en YouTube. Las emisoras por defecto son los directos 24/7 del canal Lofi Girl; se cambian en `lib/data/lofi_stations.dart`.
- **Anuncios:** la app no añade anuncios, pero los del reproductor los decide YouTube y no se pueden quitar desde el código (lo prohíben sus condiciones). Si tienes **YouTube Premium** con sesión iniciada en el navegador, no salen.
- El sonido de alarma (`assets/sounds/alarm.wav`) está generado para este proyecto: sin licencias de terceros.

## Stack
- Flutter (canal stable) · Dart 3
- `provider` (estado con `ChangeNotifier`), `shared_preferences` (persistencia), `youtube_player_iframe` (YouTube IFrame API), `audioplayers` (alarma)
- CI/CD: GitHub Actions → GitHub Pages (`.github/workflows/deploy-pages.yml`)

## Estructura
```
lib/
  main.dart                      # Arranque, providers y tema
  screens/home_screen.dart       # Pantalla única; conecta fin de fase → pausa música + alarma
  state/pomodoro_controller.dart # Lógica del temporizador (sin desfase en pestañas en segundo plano)
  state/tasks_controller.dart    # Checklist + tema actual
  state/music_controller.dart    # Reproductor YouTube / YouTube Music
  services/alarm_service.dart    # Alarma
  data/lofi_stations.dart        # Emisoras por defecto + parser de enlaces
  widgets/                       # Tarjetas de UI y ajustes
test/core_test.dart              # Tests de temporizador y parser de enlaces
web/                             # index.html, manifest, iconos (PWA)
```

## Desarrollo local
Necesitas el [SDK de Flutter](https://docs.flutter.dev/get-started/install) (stable).

```bash
git clone https://github.com/DARKATOV/lofi-pomodoro.git
cd lofi-pomodoro
git config core.hooksPath .githooks   # activa la regla de autoría (ver CLAUDE.md)
flutter pub get
flutter run -d chrome                 # app web en local
flutter test                          # tests
```

## Despliegue
Cada push a `main` ejecuta análisis, tests y `flutter build web`, y publica en GitHub Pages automáticamente.

## Otras plataformas (siguiente fase)
```bash
flutter create --platforms=android,ios,windows,macos,linux .
```
Genera las carpetas nativas sin tocar `lib/`. Ver `HANDOFF.md` para los pasos y lo que hay que revisar en cada plataforma.

---

© 2026 Antonio Leonardo Pérez Pereira (**DARKATOV**) · ATO LABS. **Todos los derechos reservados.** Ver [LICENSE](LICENSE).
