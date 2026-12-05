// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task_item.dart';

/// Checklist + "tema de lo que se hará ahora". Todo se guarda en local
/// (localStorage en web) mediante shared_preferences.
class TasksController extends ChangeNotifier {
  TasksController(this._prefs) {
    _focusTopic = _prefs?.getString(_kTopic) ?? '';
    final raw = _prefs?.getString(_kTasks);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        _tasks.addAll(
          list.map((e) => TaskItem.fromJson(e as Map<String, dynamic>)),
        );
      } catch (_) {
        // Datos corruptos: se empieza limpio.
      }
    }
  }

  static const _kTasks = 'tasks.items';
  static const _kTopic = 'tasks.topic';

  final SharedPreferences? _prefs;
  final List<TaskItem> _tasks = [];
  String _focusTopic = '';

  List<TaskItem> get tasks => List.unmodifiable(_tasks);
  String get focusTopic => _focusTopic;
  int get doneCount => _tasks.where((t) => t.done).length;

  void setFocusTopic(String topic) {
    _focusTopic = topic.trim();
    _prefs?.setString(_kTopic, _focusTopic);
    notifyListeners();
  }

  void add(String title) {
    final t = title.trim();
    if (t.isEmpty) return;
    _tasks.add(
      TaskItem(id: DateTime.now().microsecondsSinceEpoch.toString(), title: t),
    );
    _save();
  }

  void toggle(String id) => _update(id, (t) => t.copyWith(done: !t.done));

  void rename(String id, String title) {
    final t = title.trim();
    if (t.isEmpty) return;
    _update(id, (task) => task.copyWith(title: t));
  }

  void remove(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _save();
  }

  void clearDone() {
    _tasks.removeWhere((t) => t.done);
    _save();
  }

  void reorder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex--;
    final item = _tasks.removeAt(oldIndex);
    _tasks.insert(newIndex, item);
    _save();
  }

  void _update(String id, TaskItem Function(TaskItem) f) {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i < 0) return;
    _tasks[i] = f(_tasks[i]);
    _save();
  }

  void _save() {
    _prefs?.setString(
      _kTasks,
      jsonEncode(_tasks.map((t) => t.toJson()).toList()),
    );
    notifyListeners();
  }
}
