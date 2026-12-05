// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/tasks_controller.dart';

/// "¿En qué estás ahora?": el tema de la sesión actual.
class FocusTopicCard extends StatefulWidget {
  const FocusTopicCard({super.key});

  @override
  State<FocusTopicCard> createState() => _FocusTopicCardState();
}

class _FocusTopicCardState extends State<FocusTopicCard> {
  late final TextEditingController _text;
  late final TasksController _tasks;
  final _node = FocusNode();

  @override
  void initState() {
    super.initState();
    _tasks = context.read<TasksController>();
    _text = TextEditingController(text: _tasks.focusTopic);
    _tasks.addListener(_sync);
  }

  /// Si el tema cambia desde fuera (p. ej. desde la checklist), se refleja aquí.
  void _sync() {
    if (!_node.hasFocus && _text.text != _tasks.focusTopic) {
      _text.text = _tasks.focusTopic;
    }
  }

  @override
  void dispose() {
    _tasks.removeListener(_sync);
    _text.dispose();
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ahora mismo', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            TextField(
              controller: _text,
              focusNode: _node,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                hintText: '¿En qué te vas a centrar? Ej.: Diseñar pantalla de login',
                prefixIcon: Icon(Icons.center_focus_strong),
                border: OutlineInputBorder(),
              ),
              onChanged: _tasks.setFocusTopic,
            ),
          ],
        ),
      ),
    );
  }
}
