# HANDOFF — Lofi Modoro

**Responsable:** Antonio Leonardo Pérez Pereira (DARKATOV) · ATO LABS
**Fecha:** 7 dic 2026 · **Versión:** 0.3.1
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
- [x] Layout: el pensamiento del día pasa a la columna izquierda (debajo del clima) y el recuadro de apoyo a la derecha (debajo del reproductor); se sigue ajustando el alto del reproductor para que ambas columnas terminen al ras, ahora descontando también el alto del recuadro de apoyo.
- [x] Issue #6 — Compartir lo que suena: botón "Compartir" en la cabecera del reproductor (WhatsApp, Facebook, Instagram, X, Telegram, copiar enlace), con el enlace oficial de la fuente actual. No guarda ni manda nada propio. La hoja nativa de compartir en móvil queda para cuando haya build nativo (§3).
- [x] Issue #4 — Reproducción automática: ajuste "Continuar sola al terminar la música" (activado por defecto). YouTube avisa de fin de vídeo/lista y error por la API de mensajes (`lib/services/embed/embed_bridge_web.dart` + `MusicController._onEmbedMessage`); Spotify/Apple/Amazon, sin eventos propios, usan un margen de 30 s. Con una sola fuente, la relanza en bucle.
- [x] Issue #5 — Cambio automático de proveedor: al fallar o agotarse la fuente actual, `MusicController.handlePlaybackFailure()` prueba el siguiente proveedor de `fallbackOrder` (por defecto YouTube → Spotify → Apple Music), como mucho una vuelta a la cola, y avisa con un snackbar. El orden no tiene aún editor en Ajustes (queda en el backlog).
- [x] Issue #20 — Solo listas/mezclas largas: `MusicSource.isTrack` marca una fuente como pista/canción/vídeo suelto (vídeo de YouTube sin lista, canción de Spotify, canción de Apple Music), y `MusicController.addCustom()` rechaza añadirlas con un mensaje explicando el motivo. Las fuentes por defecto ya eran todas listas/podcasts, así que no cambian; el filtro afecta a los enlaces que añade cada persona en "Mis enlaces".
- [x] Issue #XX — Duración real para vídeos sueltos de YouTube: `YoutubeDurationService` (`lib/services/youtube_duration_service.dart`) consulta la API de datos de YouTube v3 (`videos.list`, `part=contentDetails`) y `MusicController.addCustom()` ahora acepta un vídeo suelto de YouTube si dura de verdad más de 25 minutos, en vez de rechazar cualquier vídeo sin lista. Sin clave de API configurada (o si la consulta falla), se sigue rechazando de forma conservadora, igual que antes. Spotify y Apple Music siguen sin comprobación real de duración (harían falta credenciales más complejas: OAuth o token firmado) y se rechazan sin excepción. **Pendiente antes de que esto tenga efecto real:** crear la clave de API y configurar el secreto `YOUTUBE_API_KEY` en GitHub (ver §5).
- [x] Fuentes de YouTube por defecto → mezclas de un solo vídeo largo: las 7 fuentes de YouTube (lofi hip hop, jazz, piano, guitarra, lluvia, synthwave, sleep) dejan de ser *listas* de Lofi Girl (muchas canciones cortas, cada cambio de canción es una oportunidad de anuncio) y pasan a ser **mezclas de un solo vídeo** de 1 a 8 horas del mismo canal oficial `@LofiGirl`, así que no hay ningún cambio de pista durante el pomodoro. IDs y duración comprobados a mano el 7 dic 2026 (viendo la página de YouTube; sin API, porque la clave aún no está configurada). Spotify y Apple Music siguen siendo listas normales (no se encontró un equivalente de "mezcla de un solo track" ahí): ese caso queda en el backlog si hace falta.

**Limitaciones conocidas**
- Issues #4 y #5 se apoyan en mensajes (`postMessage`) del iframe de YouTube que no se han podido probar en un navegador real durante esta sesión (sin Flutter/Chrome en el entorno de creación): antes de fusionar, probar a mano que al terminar un vídeo o lista se pasa solo a la siguiente fuente, y que un vídeo no disponible (o quitado) hace caer al siguiente proveedor. `flutter analyze` y `flutter test` tampoco se han podido ejecutar aquí: correrlos en local antes de abrir cada PR, como pide `CLAUDE.md`.
- El margen de 30 s para Spotify/Apple/Amazon es una suposición (vista previa sin sesión iniciada): con sesión iniciada en el navegador, podría cambiar de fuente antes de que termine la canción completa. Si molesta, desactivar "Continuar sola" en Ajustes.
- El código se escribió y desplegó vía CI (sin Flutter local en la sesión de creación): primera prueba manual completa pendiente.
- No hay `pubspec.lock` en el repo: generarlo con `flutter pub get` en local y commitearlo para fijar versiones.
- Los anuncios del reproductor dependen de YouTube (sin anuncios solo con YouTube Premium iniciado en el navegador).
- Spotify, Apple Music y Amazon Music: sin sesión iniciada en el navegador solo suenan avances de 30 s. La app no puede darles al play (solo YouTube tiene API de control usable); al parar se recargan, así que al reanudar empiezan desde el principio.
- Amazon Music no tiene ID público para insertar: hace falta el enlace de Compartir → Insertar. No hay fuentes de Amazon por defecto.
- Fuera de la web (Android/iOS/escritorio) los iframes muestran un aviso y el botón "Abrir en …" (`lib/widgets/embed/embed_frame_stub.dart`). Para la versión nativa: usar `webview_flutter` en ese stub.
- En web, si la pestaña está en segundo plano, el navegador puede retrasar unos segundos la alarma; el tiempo no se desfasa.
- Los navegadores bloquean audio sin interacción previa: la alarma funciona porque el usuario ya pulsó "Empezar".
- El filtro de "solo listas/mezclas largas" (issue #20) sigue siendo por tipo de enlace para Spotify y Apple Music (canción suelta → rechazada siempre, sin comprobar duración real), y también para una **lista** de YouTube que alguien pegue a mano en "Mis enlaces" (se acepta por ser lista, sin sumar la duración real de sus vídeos). Para un **vídeo suelto** de YouTube sí se comprueba la duración real (ver issue de duración real más abajo), pero **solo si está configurada la clave de API** (ver §5); sin ella, sigue rechazando cualquier vídeo suelto igual que antes.
- `flutter analyze` y `flutter test` no se han podido ejecutar en esta sesión (sin Flutter instalado en el entorno de trabajo): correrlos en local antes de fusionar el PR de duración real, como pide `CLAUDE.md`. Los tests nuevos (`test/music_long_tracks_only_test.dart`) usan `http.MockClient` de `package:http/testing.dart` para simular la API de YouTube, así que no hacen ninguna llamada real ni necesitan clave.

## 2. Siguientes pasos (backlog sugerido)
1. **Prueba manual** en Chrome, Safari y móvil: temporizador, alarma, pausa de música, listas de YouTube Music.
2. Commitear `pubspec.lock`.
3. Mejorar Spotify con su iFrame API (pausa sin recargar, guardando la posición).
4. Notificaciones del sistema al acabar una fase (web: Notification API; móvil: `flutter_local_notifications`).
5. Estadísticas: pomodoros por día/semana y por tema.
6. Elegir sonido de alarma y volumen; alarma en bucle hasta pulsar "Cerrar".
7. Atajos de teclado (espacio = empezar/pausar).
8. Multiplataforma (ver §3).
9. Editor del orden de proveedores de reserva (`fallbackOrder`) en Ajustes (issue #5; de momento solo tiene el orden por defecto).
10. Hoja nativa de compartir en móvil (Web Share API / `share_plus`) para el botón de compartir canción (issue #6), cuando haya build nativo.
11. Crear la clave de API de YouTube y el secreto `YOUTUBE_API_KEY` en GitHub (§5.1–5.2) para que el filtro de duración real entre en vigor; de momento sigue rechazando cualquier vídeo suelto de YouTube como antes.
12. Si hace falta más adelante, sumar la duración real de los vídeos de una lista (no solo de un vídeo suelto) con `playlistItems.list` + `videos.list`; de momento consume más cuota y queda fuera de este cambio.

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
| `lib/state/music_controller.dart` | Reproductor insertado por servicio (YouTube con `postMessage`), filtros, enlaces propios, `pause()` universal, `advanceToNext()`/`handlePlaybackFailure()` (issues #4 y #5) |
| `lib/data/music_sources.dart` | Fuentes por defecto (listas/podcasts) + `parseMusicLink()` para todos los servicios + `MusicSource.isTrack` (issue #20) |
| `lib/services/youtube_duration_service.dart` | Consulta la duración real de un vídeo de YouTube (API de datos v3) para aceptar vídeos sueltos de más de 25 min; necesita `YOUTUBE_API_KEY` (§5.1–5.2) |
| `lib/widgets/embed/` | `EmbedFrame`: iframe en web (`embed_frame_web.dart`) y aviso en nativo (`embed_frame_stub.dart`) |
| `lib/services/embed/embed_bridge_web.dart` | Manda mensajes a los iframes y escucha los suyos (`listenToEmbeds`): fin de vídeo/lista y error de YouTube |
| `lib/widgets/share_button.dart` | Botón + menú "Compartir" reutilizable (issue #6), usa `lib/services/share_links.dart` |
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

### 5.1 Crear la clave de la API de datos de YouTube (para el filtro de duración real)

Sin esto, la app sigue funcionando igual que antes (rechaza cualquier vídeo suelto de YouTube sin comprobar su duración). Pasos, desde cero, en la consola de Google Cloud:

1. Entra en https://console.cloud.google.com/ con tu cuenta de Google.
2. Arriba a la izquierda, junto al logo, pulsa el selector de proyecto y luego "Proyecto nuevo". Dale un nombre (p. ej. `lofi-modoro`) y pulsa "Crear". Espera a que el proyecto se cree y selecciónalo.
3. En el menú de la izquierda (☰), ve a "APIs y servicios" → "Biblioteca".
4. Busca "YouTube Data API v3" y ábrela. Pulsa "Habilitar".
5. Ve a "APIs y servicios" → "Credenciales".
6. Pulsa "+ Crear credenciales" → "Clave de API". Se genera la clave: cópiala (es una cadena como `AIzaSy...`).
7. Pulsa "Restringir clave" (recomendado): en "Restricciones de API", marca solo "YouTube Data API v3", y guarda. Así la clave no sirve para nada más si se filtra.
8. Google ofrece una cuota gratuita (10 000 unidades/día; cada consulta de duración cuesta 1 unidad), de sobra para este uso.

### 5.2 Añadir la clave como secreto del repositorio en GitHub

1. Entra en https://github.com/DARKATOV/lofi-modoro → pestaña "Settings" (del repo, no de tu cuenta).
2. En el menú de la izquierda, "Secrets and variables" → "Actions".
3. Pestaña "Secrets" (no "Variables") → "New repository secret".
4. Nombre: `YOUTUBE_API_KEY`. Valor: pega la clave del paso anterior. Guarda.
5. El workflow (`.github/workflows/deploy-pages.yml`) ya la pasa al build con `--dart-define=YOUTUBE_API_KEY=...`; no hace falta tocar nada más. El siguiente push a `main` (o "Run workflow" manual) ya compila con la clave activa.
6. Para probar en local: `flutter run -d chrome --dart-define=YOUTUBE_API_KEY=tu_clave`.
