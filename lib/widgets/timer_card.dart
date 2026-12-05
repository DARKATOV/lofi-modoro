// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/pomodoro_controller.dart';

class TimerCard extends StatelessWidget {
  const TimerCard({super.key, required this.onToggle});

  /// Lo gestiona la pantalla para poder arrancar la música a la vez.
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final pomo = context.watch<PomodoroController>();
    final scheme = Theme.of(context).colorScheme;
    final color = pomo.phase == PomodoroPhase.focus
        ? scheme.primary
        : const Color(0xFF6FC3A1);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            SegmentedButton<PomodoroPhase>(
              showSelectedIcon: false,
              segments: [
                for (final p in PomodoroPhase.values)
                  ButtonSegment(value: p, label: Text(p.label)),
              ],
              selected: {pomo.phase},
              onSelectionChanged: (s) => pomo.selectPhase(s.first),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 240,
              height: 240,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: pomo.progress,
                    strokeWidth: 10,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.15),
                    strokeCap: StrokeCap.round,
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatDuration(pomo.remaining),
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                        Text(
                          pomo.phase.label,
                          style: TextStyle(color: color, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Reiniciar',
                  onPressed: pomo.reset,
                  icon: const Icon(Icons.replay),
                ),
                const SizedBox(width: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: color,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 36,
                      vertical: 18,
                    ),
                  ),
                  onPressed: onToggle,
                  icon: Icon(pomo.isRunning ? Icons.pause : Icons.play_arrow),
                  label: Text(pomo.isRunning ? 'Pausar' : 'Empezar'),
                ),
                const SizedBox(width: 16),
                IconButton(
                  tooltip: 'Saltar fase',
                  onPressed: pomo.skip,
                  icon: const Icon(Icons.skip_next),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Pomodoros completados: ${pomo.completedFocusSessions}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
