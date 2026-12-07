# HANDOFF — Lofi Modoro

**Responsable:** Antonio Leonardo Pérez Pereira (DARKATOV) · ATO LABS
**Fecha:** 7 dic 2026 · **Versión:** 0.2.0
**Web:** https://darkatov.github.io/lofi-modoro/
**Repo:** https://github.com/DARKATOV/lofi-modoro

> Lee primero `CLAUDE.md` (reglas de autoría, derechos y flujo).

## 1. Estado actual
**Hecho (v0.1.0)**
- [x] Temporizador Pomodoro (foco / descanso corto / largo, ciclos configurables, saltar, reiniciar, cuenta atrás en la pestaña).
- [x] Tema actual ("Ahora mismo") + fijar una tarea como tema.
- [x] Checklist: añadir, marcar, reordenar, borrar, limpiar hechas.
- [x] Música multi-servicio (v0.2.0): listas de YouTube/YouTube Music, Spotify y Apple Music + podcasts populares; enlaces propios de YouTube Music, Spotify, Apple Music, Apple Podcasts y Amazon Music; filtros por servicio.
- [x] Pestaña "Todo" paginada (9 fuentes como mucho por página, ajustado para que la tarjeta quede al ras de la columna de la izquierda) e iconos de la lista unificados (sin parecerse al logo de ningún proveedor).
- [x] Fuentes por defecto sin directos (los directos de YouTube caducaban).
- [x] Fin de fase → para la música en cualquier servicio (YouTube: pausa; iframes: recarga) + alarma + diálogo.
- [x] Opción: arrancar música al empezar un bloque de foco.
- [x] Fondo personalizable (color o imagen local) sin guardar datos: la imagen se usa como URL temporal `blob:` y se libera al cambiarla.
- [x] Pensamiento del día: 40 frases originales (`lib/data/daily_thoughts.dart`), una distinta cada día y sin repetir hasta agotar la lista.
- [x] Persistencia local (navegador) de tareas, tema, ajustes y enlaces (el fondo NO se guarda, a propósito).
- [x] CI/CD: análisis + tests + build web + despliegue a GitHub Pages en cada push a `main`.
- [x] Licencia: todos los derechos reservados. Hook anti-coautoría.
- [x] Renombrada a **Lofi Modoro** (7 dic 2026): repo, package, textos de la app y logo actualizados. Logo nuevo: el mismo tomate-disco con un tocadiscos vintage (plato, brazo y cabezal) alrededor.

**Limitaciones conocidas**
- El código se escribió y desplegó vía CI (sin Flutter local en la sesión de creación): primera prueba manual completa pendiente.
- No hay `pubspec.lock` en el repo: generarlo con `flutter pub get` en local y commitearlo para fijar versiones.
- Los anuncios del reproductor dependen de YouTube (sin anuncios solo con YouTube Premium iniciado en el navegador).
- Spotify, Apple Music y Amazon Music: sin sesión iniciada en el navegador solo suenan avances de 30 s. La app no puede darles al play (solo YouTube tiene API de control usable); al parar se recargan, así que al reanudar empiezan desde el principio.
- Amazon Music no tiene ID público para insertar: hace falta el enlace de Compartir → Insertar. No hay fuentes de Amazon por defecto.
- Fuera de la web (Android/iOS/escritorio) los iframes muestran un aviso y el botón "Abrir en …" (`lib/widgets/embed/embed_frame_stub.dart`). Para la versión nativa: usar `webview_flutter` en ese stub.
- En web, si la pestaña está en segundo plano, el navegador puede retrasar unos segundos la alarma; el tiempo no se desfasa.
- Los navegadores bloquean audio sin interacción previa: la alarma funciona porque el usuario ya pulsó "Empezar".

## 2. Siguientes pasos (backlog sugerido)
1. **Prueba manual** en Chrome, Safari y móvil: temporizador, alarma, pausa de música, listas de YouTube Music.
2. Commitear `pubspec.lock`.
3. Mejorar Spotify con su iFrame API (pausa sin recargar, guardando la posición).
4. Notificaciones del sistema al acabar una fase (web: Notification API; móvil: `flutter_local_notifications`).
5. Estadísticas: pomodoros por día/semana y por tema.
6. Elegir sonido de alarma y volumen; alarma en bucle hasta pulsar "Cerrar".
7. Atajos de teclado (espacio = empezar/pausar).
8. Multiplataforma (ver §3).

## 3. Pasar a multiplataforma
```bash
flutter create --platforms=android,ios,windows,macos,linux --org com.atolabs .
```
Revisar por plataforma:
- **Android/iOS:** implementar `embed_frame_stub.dart` y `embed_bridge_stub.dart` con `webview_flutter` (iframe + `runJavaScript` para postMessage). Probar reproducción en segundo plano (YouTube la limita fuera de Premium).
- **iOS (Mac + Xcode):** abrir `ios/Runner.xcworkspace`, elegir equipo de firma en *Signing & Capabilities*, y ejecutar en simulador.
- **Windows/macOS/Linux:** necesitan WebView de escritorio; mientras tanto funciona el botón "Abrir en …". Elegir paquete de WebView con ADR.
- Identificador sugerido: `com.atolabs.lofimodoro`.

## 4. Mapa del código
| Archivo | Qué hace |
|---|---|
| `lib/main.dart` | Providers (`PomodoroController`, `TasksController`, `MusicController`, `AlarmService`) y tema oscuro |
| `lib/screens/home_screen.dart` | Layout responsive (2 columnas ≥ 920 px). Une fin de fase → música en pausa + alarma |
| `lib/state/pomodoro_controller.dart` | Fases, ciclos, ajustes persistidos, `onPhaseFinished` |
| `lib/state/tasks_controller.dart` | Checklist y tema actual (JSON en `shared_preferences`) |
| `lib/state/music_controller.dart` | Reproductor insertado por servicio (YouTube con `postMessage`), filtros, enlaces propios, `pause()` universal |
| `lib/data/music_sources.dart` | Fuentes por defecto (listas/podcasts) + `parseMusicLink()` para todos los servicios |
| `lib/widgets/embed/` | `EmbedFrame`: iframe en web (`embed_frame_web.dart`) y aviso en nativo (`embed_frame_stub.dart`) |
| `lib/state/appearance_controller.dart` | Fondo (color/imagen), solo en memoria |
| `lib/services/image_picker/` | Selector de imagen: web (`blob:`) y stub nativo (pendiente `image_picker`) |
| `lib/data/daily_thoughts.dart` | Frases y `thoughtOfTheDay()` |
| `lib/services/alarm_service.dart` | Reproduce `assets/sounds/alarm.wav` |
| `.github/workflows/deploy-pages.yml` | CI/CD a GitHub Pages |

## 5. Despliegue
- Se compila con `--no-tree-shake-icons`: con el recorte de la fuente de iconos, varios iconos salían en blanco en web (v0.2.0).
- GitHub Pages con origen **GitHub Actions** (Settings → Pages → Source: GitHub Actions).
- `--base-href` usa el nombre del repo automáticamente; si se renombra el repo, la URL cambia sola.
- Para relanzar sin cambios: Actions → "Build & deploy web (GitHub Pages)" → *Run workflow*.
