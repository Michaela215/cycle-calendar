import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const moods = ['😣', '🙁', '😐', '🙂', '😄'];

const symptomOptions = [
  'Bolest břicha',
  'Bolest hlavy',
  'Únava',
  'Nadýmání',
  'Akné',
  'Citlivá prsa',
];

const maxTodoLength = 100;
const maxTodosPerDay = 20;

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

class TodoItem {
  final String text;
  final bool done;

  const TodoItem({required this.text, this.done = false});

  TodoItem toggled() => TodoItem(text: text, done: !done);

  Map<String, dynamic> toJson() => {'text': text, 'done': done};

  /// Vrátí null, pokud data nedávají smysl (allowlist / validace).
  static TodoItem? fromJson(Object? json) {
    if (json is! Map) return null;
    final text = json['text'];
    if (text is! String) return null;
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    return TodoItem(
      text: trimmed.length > maxTodoLength
          ? trimmed.substring(0, maxTodoLength)
          : trimmed,
      done: json['done'] == true,
    );
  }
}

class DayEntry {
  final int? mood;
  final Set<String> symptoms;
  final List<TodoItem> todos;

  const DayEntry({
    this.mood,
    this.symptoms = const {},
    this.todos = const [],
  });

  bool get isEmpty => mood == null && symptoms.isEmpty && todos.isEmpty;

  DayEntry withMood(int? newMood) =>
      DayEntry(mood: newMood, symptoms: symptoms, todos: todos);

  DayEntry withSymptoms(Set<String> newSymptoms) =>
      DayEntry(mood: mood, symptoms: newSymptoms, todos: todos);

  DayEntry withTodos(List<TodoItem> newTodos) =>
      DayEntry(mood: mood, symptoms: symptoms, todos: newTodos);

  Map<String, dynamic> toJson() => {
        'mood': mood,
        'symptoms': symptoms.toList(),
        'todos': todos.map((t) => t.toJson()).toList(),
      };

  factory DayEntry.fromJson(Map<String, dynamic> json) {
    final m = json['mood'];
    final rawSymptoms = json['symptoms'] is List ? json['symptoms'] as List : [];
    final rawTodos = json['todos'] is List ? json['todos'] as List : [];

    final todos = <TodoItem>[];
    for (final raw in rawTodos) {
      final item = TodoItem.fromJson(raw);
      if (item != null && todos.length < maxTodosPerDay) todos.add(item);
    }

    return DayEntry(
      mood: (m is int && m >= 0 && m < moods.length) ? m : null,
      symptoms: {
        for (final s in rawSymptoms)
          if (s is String && symptomOptions.contains(s)) s,
      },
      todos: todos,
    );
  }
}

class DayNotesStorage {
  static const _storage = FlutterSecureStorage();
  static const _key = 'day_notes';

  Future<Map<String, DayEntry>> load() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((key, value) =>
          MapEntry(key, DayEntry.fromJson(value as Map<String, dynamic>)));
    } catch (_) {
      return {};
    }
  }

  Future<void> save(Map<String, DayEntry> notes) async {
    final data = notes.map((key, value) => MapEntry(key, value.toJson()));
    await _storage.write(key: _key, value: jsonEncode(data));
  }
}