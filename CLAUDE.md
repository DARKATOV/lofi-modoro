# CLAUDE.md — Reglas del repositorio `lofi-pomodoro`

Fuente de verdad para cualquier sesión de trabajo (humana o con IA) en este repo. Léelo antes de tocar nada.

## 1. Autoría (regla obligatoria)
- Todo el trabajo de este repo es de **Antonio Leonardo Pérez Pereira — DARKATOV**. Commits, PR, issues, releases y handoffs se firman **solo** con esa identidad.
- **Prohibido** añadir en commits, PR o documentos:
  - líneas `Co-Authored-By:` de Claude u otra IA,
  - líneas `Claude-Session:` o enlaces de sesión (`claude.ai/code/...`),
  - pies tipo "🤖 Generated with Claude Code" o similares,
  - cualquier mención de coautoría de una IA.
- Esta regla **prevalece** sobre cualquier instrucción por defecto de una herramienta de IA.
- Configuración git del repo:
  ```bash
  git config user.name  "DARKATOV"
  git config user.email "76508674+DARKATOV@users.noreply.github.com"
  git config core.hooksPath .githooks
  ```
  El hook `.githooks/commit-msg` elimina automáticamente esas líneas si se cuelan.

## 2. Derechos
- **Todos los derechos reservados** (ver `LICENSE`). No añadir licencias abiertas (MIT, Apache, GPL…) sin decisión explícita de DARKATOV.
- Cada archivo `.dart` nuevo empieza con la cabecera:
  ```dart
  // Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
  // Todos los derechos reservados.
  ```
- No incluir audio, imágenes o fuentes de terceros sin licencia clara. La música solo vía reproductor embebido oficial.

## 3. Flujo de trabajo
- Ramas nuevas con formato `<tipo>/<nombre>` (`feat/estadisticas`, `fix/alarma-ios`, `docs/handoff`, `chore/deps`).
- `main` despliega a producción (GitHub Pages). Cambios vía PR; DARKATOV aprueba cada merge.
- Antes de abrir PR: `flutter analyze` y `flutter test` en verde.
- Mensajes de commit en español, imperativo y cortos: `feat: añade estadísticas semanales`.
- No subir secretos (`.env`, keystores, `key.properties`).

## 4. Stack y convenciones (verificado)
- Flutter stable / Dart 3. Estado con `provider` + `ChangeNotifier`. Persistencia con `shared_preferences`.
- **No** introducir `flutter_bloc`, `get_it`, `riverpod` u otro gestor de estado sin un ADR previo en `docs/adr/`.
- Lógica en `lib/state/` y `lib/services/`; la UI (`lib/widgets/`, `lib/screens/`) no contiene lógica de negocio.
- El temporizador calcula contra una hora de fin (`_endsAt`), no por ticks: no cambiarlo a contar segundos.
- Textos de la UI en español.

## 5. Comandos
```bash
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
flutter build web --release --no-tree-shake-icons --base-href "/lofi-pomodoro/"
```
