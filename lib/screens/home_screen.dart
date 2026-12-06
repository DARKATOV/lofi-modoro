// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../services/alarm_service.dart';
import '../state/appearance_controller.dart';
import '../state/music_controller.dart';
import '../state/pomodoro_controller.dart';
import '../state/tasks_controller.dart';
import '../widgets/app_title.dart';
import '../widgets/background_sheet.dart';
import '../widgets/checklist_card.dart';
import '../widgets/daily_thought_card.dart';
import '../widgets/focus_topic_card.dart';
import '../widgets/lofi_player_card.dart';
import '../widgets/settings_dialog.dart';
import '../widgets/support_card.dart';
import '../widgets/timer_card.dart';
import '../widgets/weather_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final PomodoroController _pomo;
  String _lastTitle = '';

  /// Alto medido de la columna izquierda (termina en la tarjeta de Clima),
  /// para que la tarjeta de música de la derecha quede al ras.
  final _leftColumnKey = GlobalKey();
  double? _leftColumnHeight;

  void _measureLeftColumn() {
    final box = _leftColumnKey.currentContext?.findRenderObject() as RenderBox?;
    final height = box?.size.height;
    if (height == null || !mounted) return;
    if (_leftColumnHeight != null && (_leftColumnHeight! - height).abs() < 1) {
      return;
    }
    setState(() => _leftColumnHeight = height);
  }

  @override
  void initState() {
    super.initState();
    _pomo = context.read<PomodoroController>();
    _pomo.onPhaseFinished = _onPhaseFinished;
    _pomo.addListener(_updateTabTitle);
  }

  @override
  void dispose() {
    _pomo.removeListener(_updateTabTitle);
    _pomo.onPhaseFinished = null;
    super.dispose();
  }

  /// Muestra la cuenta atrás en el título de la pestaña del navegador.
  void _updateTabTitle() {
    final title = _pomo.isRunning
        ? '${formatDuration(_pomo.remaining)} · ${_pomo.phase.label}'
        : 'Lofi Pomodoro';
    if (title == _lastTitle) return;
    _lastTitle = title;
    SystemChrome.setApplicationSwitcherDescription(
      ApplicationSwitcherDescription(label: title, primaryColor: 0xFFE85448),
    );
  }

  /// Empezar/pausar desde el botón principal. Al empezar un bloque de foco,
  /// arranca la música si está activada la opción.
  void _toggleTimer() {
    final music = context.read<MusicController>();
    context.read<AlarmService>().stop();
    final willStart = !_pomo.isRunning;
    _pomo.toggle();
    if (willStart &&
        _pomo.autoPlayMusic &&
        _pomo.phase == PomodoroPhase.focus &&
        !music.isPlaying) {
      music.play();
    }
  }

  /// Fin de fase: se para la música y suena la alarma.
  Future<void> _onPhaseFinished(PomodoroPhase finished) async {
    final music = context.read<MusicController>();
    final alarm = context.read<AlarmService>();
    await music.pause();
    await alarm.ring();
    if (!mounted) return;

    final next = _pomo.phase;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.alarm, size: 40),
        title: Text('¡Fin de ${finished.label.toLowerCase()}!'),
        content: Text(
          finished == PomodoroPhase.focus
              ? 'Buen trabajo. Toca descansar: ${next.label.toLowerCase()}.'
              : 'Descanso terminado. ¿Otro bloque de foco?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              alarm.stop();
              Navigator.pop(ctx);
            },
            child: const Text('Cerrar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              _toggleTimer();
            },
            child: Text('Empezar ${next.label.toLowerCase()}'),
          ),
        ],
      ),
    );
    alarm.stop();
  }

  @override
  Widget build(BuildContext context) {
    final topic = context.select<TasksController, String>((c) => c.focusTopic);
    final look = context.watch<AppearanceController>();

    return Scaffold(
      backgroundColor: look.color,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        titleSpacing: 16,
        title: const AppTitle(),
        actions: [
          IconButton(
            tooltip: 'Fondo',
            icon: const Icon(Icons.wallpaper),
            onPressed: () => showBackgroundSheet(context),
          ),
          IconButton(
            tooltip: 'Ajustes',
            icon: const Icon(Icons.tune),
            onPressed: () => showSettingsDialog(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      extendBodyBehindAppBar: look.hasImage,
      body: Stack(
        children: [
          if (look.hasImage) ...[
            Positioned.fill(
              child: Image.network(
                look.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
            Positioned.fill(
              child: ColoredBox(color: Colors.black.withValues(alpha: look.dim)),
            ),
          ],
          SafeArea(
            child: _withCardLook(context, look, _buildContent(context, topic)),
          ),
        ],
      ),
    );
  }

  /// Con un color elegido, las tarjetas se ven algo transparentes.
  Widget _withCardLook(
      BuildContext context, AppearanceController look, Widget child) {
    if (!look.colorChosen) return child;
    final theme = Theme.of(context);
    final base = theme.cardTheme.color ?? theme.colorScheme.surface;
    return Theme(
      data: theme.copyWith(
        cardTheme: theme.cardTheme.copyWith(
          color: base.withValues(alpha: AppearanceController.translucentCardAlpha),
        ),
      ),
      child: child,
    );
  }

  Widget _buildContent(BuildContext context, String topic) {
    return LayoutBuilder(
        builder: (context, c) {
          final wide = c.maxWidth >= 920;
          final left = [
            if (topic.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  topic,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            TimerCard(onToggle: _toggleTimer),
            const SizedBox(height: 16),
            const FocusTopicCard(),
            const SizedBox(height: 16),
            const ChecklistCard(),
            const SizedBox(height: 16),
            const WeatherCard(),
          ];
          final right =
              LofiPlayerCard(targetHeight: wide ? _leftColumnHeight : null);

          WidgetsBinding.instance.addPostFrameCallback((_) => _measureLeftColumn());

          final content = wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Column(key: _leftColumnKey, children: left),
                    ),
                    const SizedBox(width: 20),
                    Expanded(flex: 4, child: right),
                  ],
                )
              : Column(children: [...left, const SizedBox(height: 16), right]);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  children: [
                    content,
                    const SizedBox(height: 24),
                    const DailyThoughtCard(),
                    const SizedBox(height: 16),
                    const SupportCard(),
                    const SizedBox(height: 16),
                    Text(
                      '© 2026 ATO LABS · DARKATOV. Todos los derechos reservados.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
    );
  }
}
