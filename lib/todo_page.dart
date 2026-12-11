import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_style.dart';
import 'day_notes_storage.dart';
import 'striped_background.dart';
import 'todo_paper.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final _storage = DayNotesStorage();
  final _today = DateTime.now();
  Map<String, DayEntry> _notes = {};
  bool _loading = true;

  String get _key => dayKey(_today);
  DayEntry get _entry => _notes[_key] ?? const DayEntry();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final notes = await _storage.load();
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _loading = false;
    });
  }

  void _update(DayEntry entry) {
    setState(() {
      if (entry.isEmpty) {
        _notes.remove(_key);
      } else {
        _notes[_key] = entry;
      }
    });
    _storage.save(_notes);
  }

  void _add(String text) {
    if (_entry.todos.length >= maxTodosPerDay) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Na jeden den můžeš mít nejvýš $maxTodosPerDay úkolů.'),
        ),
      );
      return;
    }
    _update(_entry.withTodos([..._entry.todos, TodoItem(text: text)]));
  }

  void _toggle(int index) {
    final todos = [..._entry.todos];
    todos[index] = todos[index].toggled();
    _update(_entry.withTodos(todos));
  }

  void _remove(int index) {
    final todos = [..._entry.todos]..removeAt(index);
    _update(_entry.withTodos(todos));
  }

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('d. M.', 'cs_CZ').format(_today);

    return StripedBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('To-do list')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dnes $date', style: scriptStyle(26)),
              const SizedBox(height: 12),
              if (!_loading)
                TodoPaper(
                  items: _entry.todos,
                  onAdd: _add,
                  onToggle: _toggle,
                  onRemove: _remove,
                ),
              const SizedBox(height: 8),
              const Text(
                'Úkoly zůstanou jen v tomto zařízení, šifrovaně.',
                style: infoStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}