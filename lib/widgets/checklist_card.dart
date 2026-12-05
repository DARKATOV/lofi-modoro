// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/tasks_controller.dart';

class ChecklistCard extends StatefulWidget {
  const ChecklistCard({super.key});

  @override
  State<ChecklistCard> createState() => _ChecklistCardState();
}

class _ChecklistCardState extends State<ChecklistCard> {
  final _input = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add() {
    context.read<TasksController>().add(_input.text);
    _input.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksController>();
    final items = tasks.tasks;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Checklist', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(width: 8),
                if (items.isNotEmpty)
                  Text('${tasks.doneCount}/${items.length}',
                      style: Theme.of(context).textTheme.bodySmall),
                const Spacer(),
                if (tasks.doneCount > 0)
                  TextButton(
                    onPressed: tasks.clearDone,
                    child: const Text('Borrar hechas'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _input,
              focusNode: _focus,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: 'Añadir tarea…',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Añadir',
                  icon: const Icon(Icons.add),
                  onPressed: _add,
                ),
              ),
              onSubmitted: (_) => _add(),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Sin tareas todavía. Apunta lo que vas a hacer en este bloque.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                itemCount: items.length,
                onReorder: tasks.reorder,
                itemBuilder: (context, i) {
                  final t = items[i];
                  return ListTile(
                    key: ValueKey(t.id),
                    contentPadding: EdgeInsets.zero,
                    leading: Checkbox(
                      value: t.done,
                      onChanged: (_) => tasks.toggle(t.id),
                    ),
                    title: Text(
                      t.title,
                      style: t.done
                          ? const TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: Colors.white54,
                            )
                          : null,
                    ),
                    onTap: () => tasks.toggle(t.id),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Usar como tema actual',
                          icon: const Icon(Icons.center_focus_strong, size: 20),
                          onPressed: () => tasks.setFocusTopic(t.title),
                        ),
                        IconButton(
                          tooltip: 'Eliminar',
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () => tasks.remove(t.id),
                        ),
                        ReorderableDragStartListener(
                          index: i,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            child: Icon(Icons.drag_indicator, size: 20),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
