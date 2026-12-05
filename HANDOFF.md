# HANDOFF — Lofi Pomodoro

**Responsable:** Antonio Leonardo Pérez Pereira (DARKATOV) · ATO LABS
**Fecha:** 5 dic 2026 · **Versión:** 0.1.0
**Web:** https://darkatov.github.io/lofi-pomodoro/
**Repo:** https://github.com/DARKATOV/lofi-pomodoro

> Lee primero `CLAUDE.md` (reglas de autoría, derechos y flujo).

## 1. Estado actual
**Hecho (v0.1.0)**
- [x] Temporizador Pomodoro (foco / descanso corto / largo, ciclos configurables, saltar, reiniciar, cuenta atrás en la pestaña).
- [x] Tema actual ("Ahora mismo") + fijar una tarea como tema.
- [x] Checklist: añadir, marcar, reordenar, borrar, limpiar hechas.
- [x] Widget de música: emisoras lofi 24/7 + añadir enlaces de YouTube Music (vídeo o lista).
- [x] Fin de fase → pausa la música + alarma + diálogo para empezar la siguiente.
- [x] Opción: arrancar música al empezar un bloque de foco.
- [x] Persistencia local (navegador).
- [x] CI/CD: análisis + tests + build web + despliegue a GitHub Pages en cada push a `main`.
- [x] Licencia: todos los derechos reservados. Hook anti-coautoría.

**Limitaciones conocidas**
- El código se escribió y desplegó vía CI (sin Flutter local en la sesión de creación): primera prueba manual completa pendiente.
- No hay `pubspec.lock` en el repo: generarlo con `flutter pub get` en local y commitearlo para fijar versiones.
- Los directos de YouTube cambian de ID cuando el canal los reinicia: si una emisora sale "Video unavailable", actualizar su ID en `lib/data/lofi_stations.dart` (ver comentario). Mejora futura: cargar las emisoras desde un JSON remoto o usar listas de reproducción, que no caducan.
- Los anuncios del reproductor dependen de YouTube (sin anuncios solo con YouTube Premium iniciado en el navegador).
- En web, si la pestaña está en segundo plano, el navegador puede retrasar unos segundos la alarma; el tiempo no se desfasa.
- Los navegadores bloquean audio sin interacción previa: la alarma funciona porque el usuario ya pulsó "Empezar".

## 2. Siguientes pasos (backlog sugerido)
1. **Prueba manual** en Chrome, Safari y móvil: temporizador, alarma, pausa de música, listas de YouTube Music.
2. Commitear `pubspec.lock`.
3. Notificaciones del sistema al acabar una fase (web: Notification API; móvil: `flutter_local_notifications`).
4. Estadísticas: pomodoros por día/semana y por tema.
5. Elegir sonido de alarma y volumen; alarma en bucle hasta pulsar "Cerrar".
6. Atajos de teclado (espacio = empezar/pausar).
7. Multiplataforma (ver §3).

## 3. Pasar a multiplataforma
```bash
flutter create --platforms=android,ios,windows,macos,linux --org com.atolabs .
```
Revisar por plataforma:
- **Android/iOS:** `youtube_player_iframe` usa WebView (`webview_flutter`). En iOS añadir `io.flutter.embedded_views_preview` si lo pide la versión; probar reproducción en segundo plano (YouTube la limita fuera de Premium).
- **iOS (Mac + Xcode):** abrir `ios/Runner.xcworkspace`, elegir equipo de firma en *Signing & Capabilities*, y ejecutar en simulador.
- **Windows/macOS/Linux:** `youtube_player_iframe` necesita WebView de escritorio; si no está soportado en la versión usada, abrir la lista en el navegador como alternativa o evaluar un paquete de WebView de escritorio (decisión con ADR).
- Identificador sugerido: `com.atolabs.lofipomodoro`.

## 4. Mapa del código
| Archivo | Qué hace |
|---|---|
| `lib/main.dart` | Providers (`PomodoroController`, `TasksController`, `MusicController`, `AlarmService`) y tema oscuro |
| `lib/screens/home_screen.dart` | Layout responsive (2 columnas ≥ 920 px). Une fin de fase → música en pausa + alarma |
| `lib/state/pomodoro_controller.dart` | Fases, ciclos, ajustes persistidos, `onPhaseFinished` |
| `lib/state/tasks_controller.dart` | Checklist y tema actual (JSON en `shared_preferences`) |
| `lib/state/music_controller.dart` | `YoutubePlayerController`, emisoras, listas propias |
| `lib/data/lofi_stations.dart` | Emisoras por defecto + `parseYoutubeLink()` |
| `lib/services/alarm_service.dart` | Reproduce `assets/sounds/alarm.wav` |
| `.github/workflows/deploy-pages.yml` | CI/CD a GitHub Pages |

## 5. Despliegue
- GitHub Pages con origen **GitHub Actions** (Settings → Pages → Source: GitHub Actions).
- `--base-href` usa el nombre del repo automáticamente; si se renombra el repo, la URL cambia sola.
- Para relanzar sin cambios: Actions → "Build & deploy web (GitHub Pages)" → *Run workflow*.
