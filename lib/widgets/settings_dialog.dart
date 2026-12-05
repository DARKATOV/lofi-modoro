// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/pomodoro_controller.dart';

Future<void> showSettingsDialog(BuildContext context) {
  final pomo = context.read<PomodoroController>();
  var focus = pomo.focusMinutes;
  var shortB = pomo.shortBreakMinutes;
  var longB = pomo.longBreakMinutes;
  var every = pomo.sessionsBeforeLongBreak;
  var autoMusic = pomo.autoPlayMusic;

  Widget slider(String label, int value, int min, int max, ValueChanged<int> on) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: $value'),
          Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            label: '$value',
            onChanged: (v) => on(v.round()),
          ),
        ],
      );

  return showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: const Text('Ajustes'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              slider('Foco (min)', focus, 1, 90, (v) => setState(() => focus = v)),
              slider('Descanso corto (min)', shortB, 1, 30,
                  (v) => setState(() => shortB = v)),
              slider('Descanso largo (min)', longB, 1, 60,
                  (v) => setState(() => longB = v)),
              slider('Pomodoros hasta descanso largo', every, 2, 8,
                  (v) => setState(() => every = v)),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Poner música al empezar un bloque de foco'),
                value: autoMusic,
                onChanged: (v) => setState(() => autoMusic = v),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              pomo.updateSettings(
                focus: focus,
                shortBreak: shortB,
                longBreak: longB,
                every: every,
                autoMusic: autoMusic,
              );
              Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    ),
  );
}
