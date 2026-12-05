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
| 🎧 Música y podcasts | Listas lofi de **YouTube / YouTube Music**, **Spotify** y **Apple Music**, y podcasts populares (La Ruina, Nadie Sabe Nada, Estirando el chicle, Entiende Tu Mente…). Puedes añadir tus enlaces de YouTube Music, Spotify, Apple Music, Apple Podcasts o **Amazon Music**. Filtros por servicio. |
| 🖼️ Fondo | Elige un color o una imagen de tu equipo (botón 🖼️). **No se guarda nada**: la imagen no sale del navegador y al recargar vuelve el fondo por defecto. |
| 💬 Pensamiento del día | Recuadro abajo con un pensamiento motivador original, distinto cada día. |
| 🔔 Alarma | Al acabar cada fase **se para la música y suena una alarma** (sonido propio del proyecto), con aviso para empezar la siguiente fase. |
| 💾 Guardado local | Tareas, tema, ajustes y listas se guardan en el navegador (sin cuentas ni servidores). |

### Sobre música, derechos y anuncios
- Nada se aloja ni se descarga: se usan los **reproductores oficiales** de cada servicio insertados en la página.
- Las fuentes por defecto son **listas y podcasts, no directos**, así que no caducan (los directos de YouTube cambian de ID al reiniciarse). Se editan en `lib/data/music_sources.dart`.
- **YouTube:** la app controla play/pausa y puede arrancar la música al empezar un bloque de foco. Los anuncios los pone YouTube y no se pueden quitar desde el código (lo prohíben sus condiciones); con **YouTube Premium** iniciado en el navegador no salen.
- **Spotify / Apple Music / Amazon Music:** se le da al play dentro de su reproductor. Con sesión iniciada en el navegador suenan las canciones completas; sin sesión, avances de 30 s. Los podcasts se oyen completos.
- **Amazon Music** solo se puede reproducir dentro de la web con el enlace de **Compartir → Insertar**; con un enlace normal la app ofrece "Abrir en Amazon Music".
- Al acabar cada fase **se para la música en todos los servicios** (YouTube se pausa; los demás reproductores se recargan) y suena la alarma.
- El sonido de alarma (`assets/sounds/alarm.wav`) está generado para este proyecto: sin licencias de terceros.

## Stack
- Flutter (canal stable) · Dart 3
- `provider` (estado con `ChangeNotifier`), `shared_preferences` (persistencia), `web` (reproductores oficiales insertados: YouTube con API de mensajes, Spotify, Apple, Amazon), `url_launcher` (abrir en la app del servicio), `audioplayers` (alarma)
- CI/CD: GitHub Actions → GitHub Pages (`.github/workflows/deploy-pages.yml`)

## Estructura
```
lib/
  main.dart                      # Arranque, providers y tema
  screens/home_screen.dart       # Pantalla única; conecta fin de fase → pausa música + alarma
  state/pomodoro_controller.dart # Lógica del temporizador (sin desfase en pestañas en segundo plano)
  state/tasks_controller.dart    # Checklist + tema actual
  state/music_controller.dart    # Música multi-servicio (YouTube con API + iframes)
  services/alarm_service.dart    # Alarma
  data/music_sources.dart        # Fuentes por defecto + parser de enlaces de todos los servicios
  widgets/                       # Tarjetas de UI y ajustes (embed/ = iframe web + stub)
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
