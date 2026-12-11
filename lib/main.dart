import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'todo_page.dart';

import 'app_style.dart';
import 'day_notes_storage.dart';
import 'fertility.dart';
import 'home_page.dart';
import 'period_storage.dart';
import 'profile_storage.dart';
import 'striped_background.dart';
import 'todo_paper.dart';
import 'welcome_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('cs_CZ');
  runApp(const CycleCalendarApp());
}

Color fertilityRingColor(FertilityLevel level) => switch (level) {
      FertilityLevel.peak => Colors.blue.shade700,
      FertilityLevel.fertile => Colors.lightBlue.shade300,
      FertilityLevel.none => Colors.transparent,
    };

Color phaseColor(CyclePhase phase) => switch (phase) {
      CyclePhase.menstrual => const Color(0xFFF6C1CF),
      CyclePhase.follicular => const Color(0xFFCDEFD8),
      CyclePhase.ovulatory => const Color(0xFFBDEBEA),
      CyclePhase.luteal => const Color(0xFFE3D7F5),
    };

class CycleCalendarApp extends StatelessWidget {
  const CycleCalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Feel & Flow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      home: const StartGate(),
    );
  }
}

class StartGate extends StatefulWidget {
  const StartGate({super.key});

  @override
  State<StartGate> createState() => _StartGateState();
}

class _StartGateState extends State<StartGate> {
  final _profile = ProfileStorage();
  bool _loading = true;
  bool _editing = false;
  String? _name;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final name = await _profile.loadName();
    if (!mounted) return;
    setState(() {
      _name = name;
      _loading = false;
    });
  }

  Future<void> _finish(String name) async {
    await _profile.saveName(name);
    if (!mounted) return;
    setState(() {
      _name = name;
      _editing = false;
    });
  }

  void _openCalendar() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CalendarPage()),
    );
  }
  void _openTodo() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CalendarPage()),
    );
  }
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const StripedBackground(
        child: Scaffold(backgroundColor: Colors.transparent),
      );
    }

    final name = _name;
    if (name == null || _editing) {
      return WelcomePage(initialName: name ?? '', onDone: _finish);
    }
    return HomePage(
      userName: name,
      onOpenCalendar: _openCalendar,
            onOpenTodo: _openTodo,
      onEditName: () => setState(() => _editing = true),
    );
  }
}

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final _storage = PeriodStorage();
  final _notesStorage = DayNotesStorage();
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  DateTime? _periodStart;
  DateTime? _periodEnd;
  Map<String, DayEntry> _notes = {};

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final start = await _storage.loadStart();
    final end = await _storage.loadEnd();
    final notes = await _notesStorage.load();
    if (!mounted) return;
    setState(() {
      _periodStart = start;
      _periodEnd = end;
      _notes = notes;
    });
  }

  void _setStart() {
    setState(() {
      _periodStart = _selectedDay;
      _periodEnd = null;
    });
    _storage.save(_periodStart, _periodEnd);
  }

  void _setEnd() {
    final day = _selectedDay!;
    final start = _periodStart;
    if (start == null) {
      _showMessage('Nejdřív označ začátek menstruace.');
      return;
    }
    if (day.isBefore(start)) {
      _showMessage('Konec nemůže být dřív než začátek.');
      return;
    }
    setState(() {
      _periodEnd = day;
    });
    _storage.save(_periodStart, _periodEnd);
  }

  DayEntry _currentEntry() =>
      _notes[dayKey(_selectedDay!)] ?? const DayEntry();

  void _updateEntry(DayEntry entry) {
    final key = dayKey(_selectedDay!);
    setState(() {
      if (entry.isEmpty) {
        _notes.remove(key);
      } else {
        _notes[key] = entry;
      }
    });
    _notesStorage.save(_notes);
  }

  void _addTodo(String text) {
    final entry = _currentEntry();
    if (entry.todos.length >= maxTodosPerDay) {
      _showMessage('Na jeden den můžeš mít nejvýš $maxTodosPerDay úkolů.');
      return;
    }
    _updateEntry(entry.withTodos([...entry.todos, TodoItem(text: text)]));
  }

  void _toggleTodo(int index) {
    final entry = _currentEntry();
    final todos = [...entry.todos];
    todos[index] = todos[index].toggled();
    _updateEntry(entry.withTodos(todos));
  }

  void _removeTodo(int index) {
    final entry = _currentEntry();
    final todos = [...entry.todos]..removeAt(index);
    _updateEntry(entry.withTodos(todos));
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  CyclePhase? _phaseOf(DateTime day) {
    final start = _periodStart;
    if (start == null) return null;
    return cyclePhase(day, start, _periodEnd);
  }

  FertilityLevel _levelOf(DateTime day) {
    final start = _periodStart;
    if (start == null) return FertilityLevel.none;
    return fertilityLevel(day, start);
  }

  Widget _phaseBand(DateTime day, Widget child) {
    final phase = _phaseOf(day);
    if (phase == null) return Center(child: child);

    final roundLeft = _phaseOf(addDays(day, -1)) != phase ||
        day.weekday == DateTime.monday;
    final roundRight = _phaseOf(addDays(day, 1)) != phase ||
        day.weekday == DateTime.sunday;
    const radius = Radius.circular(20);

    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            margin: EdgeInsets.only(
              top: 6,
              bottom: 6,
              left: roundLeft ? 2 : 0,
              right: roundRight ? 2 : 0,
            ),
            decoration: BoxDecoration(
              color: phaseColor(phase),
              borderRadius: BorderRadius.horizontal(
                left: roundLeft ? radius : Radius.zero,
                right: roundRight ? radius : Radius.zero,
              ),
            ),
          ),
        ),
        Center(child: child),
      ],
    );
  }

  Widget _dayCircle(
    DateTime day, {
    Color? fill,
    Color? border,
    double borderWidth = 2,
    Color textColor = Colors.black87,
    List<BoxShadow>? shadow,
  }) {
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: border == null
            ? null
            : Border.all(color: border, width: borderWidth),
        boxShadow: shadow,
      ),
      child: Text('${day.day}', style: TextStyle(color: textColor)),
    );
  }

  Widget _square(Color color) => Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
      );

  Widget _circle(Color color) => Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );

  Widget _ring(Color color, double width) => Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color, width: width),
        ),
      );

  Widget _legendItem(Widget swatch, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          swatch,
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _legend() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _legendItem(_circle(Colors.pink), 'Zadaná menstruace'),
          for (final phase in CyclePhase.values)
            _legendItem(_square(phaseColor(phase)), phaseLabel(phase)),
          _legendItem(
            _ring(fertilityRingColor(FertilityLevel.fertile), 2),
            fertilityLabel(FertilityLevel.fertile),
          ),
          _legendItem(
            _ring(fertilityRingColor(FertilityLevel.peak), 3),
            fertilityLabel(FertilityLevel.peak),
          ),
          const SizedBox(height: 4),
          const Text(
            'Pouze orientační, není antikoncepce. '
            'Fáze jsou odhad – u nepravidelného cyklu nemusí sedět.',
            style: infoStyle,
          ),
        ],
      ),
    );
  }

  Widget _fertilityInfo() {
    final start = _periodStart;
    if (start == null) return const SizedBox.shrink();

    final ovulation = ovulationDay(start);
    final format = DateFormat('d. M.', 'cs_CZ');
    final from = format.format(addDays(ovulation, -5));
    final to = format.format(addDays(ovulation, 1));
    final next = format.format(nextPeriodStart(start));

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Odhad plodných dnů: $from – $to'),
          Text('Odhad další menstruace: $next'),
        ],
      ),
    );
  }

  Widget _dayDetail() {
    final day = _selectedDay;
    if (day == null) return const SizedBox.shrink();

    final entry = _currentEntry();
    final title = DateFormat('d. M.', 'cs_CZ').format(day);
    final heading = Theme.of(context).textTheme.titleMedium;
    final phase = _phaseOf(day);
    final level = _levelOf(day);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          if (phase != null)
            _legendItem(_square(phaseColor(phase)), phaseLabel(phase)),
          if (level != FertilityLevel.none)
            _legendItem(
              _ring(
                fertilityRingColor(level),
                level == FertilityLevel.peak ? 3 : 2,
              ),
              fertilityLabel(level),
            ),
          if (phase != null || level != FertilityLevel.none)
            const SizedBox(height: 12),
          Text('Jak se cítíš $title?', style: heading),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < moods.length; i++)
                ChoiceChip(
                  label: Text(moods[i], style: const TextStyle(fontSize: 22)),
                  selected: entry.mood == i,
                  onSelected: (selected) =>
                      _updateEntry(entry.withMood(selected ? i : null)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Příznaky', style: heading),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final symptom in symptomOptions)
                FilterChip(
                  label: Text(symptom),
                  selected: entry.symptoms.contains(symptom),
                  onSelected: (selected) {
                    final updated = {...entry.symptoms};
                    if (selected) {
                      updated.add(symptom);
                    } else {
                      updated.remove(symptom);
                    }
                    _updateEntry(entry.withSymptoms(updated));
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          TodoPaper(
            key: ValueKey(dayKey(day)),
            items: entry.todos,
            onAdd: _addTodo,
            onToggle: _toggleTodo,
            onRemove: _removeTodo,
          ),
          const SizedBox(height: 8),
          const Text(
            'Úkoly zůstanou jen v tomto zařízení, šifrovaně.',
            style: infoStyle,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daySelected = _selectedDay != null;

    return StripedBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'Feel & Flow 🌸',
            style: scriptStyle(30, color: Colors.black, weight: FontWeight.bold),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TableCalendar(
                locale: 'cs_CZ',
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2035, 12, 31),
                focusedDay: _focusedDay,
                startingDayOfWeek: StartingDayOfWeek.monday,
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                ),
                rangeStartDay: _periodStart,
                rangeEndDay: _periodEnd,
                calendarStyle: CalendarStyle(
                  rangeHighlightColor: phaseColor(CyclePhase.menstrual),
                  rangeStartDecoration: const BoxDecoration(
                    color: Colors.pink,
                    shape: BoxShape.circle,
                  ),
                  rangeEndDecoration: const BoxDecoration(
                    color: Colors.pink,
                    shape: BoxShape.circle,
                  ),
                ),
                calendarBuilders: CalendarBuilders(
                  headerTitleBuilder: (context, day) {
                    final month = DateFormat.yMMMM('cs_CZ').format(day);
                    return Center(
                      child: Text(
                        '$month ${monthEmojis[day.month - 1]}',
                        style: const TextStyle(fontSize: 17),
                      ),
                    );
                  },
                  todayBuilder: (context, day, focusedDay) {
                    final level = _levelOf(day);
                    return _phaseBand(
                      day,
                      _dayCircle(
                        day,
                        fill: const Color(0xFFFFD54F),
                        border: level == FertilityLevel.none
                            ? Colors.white
                            : fertilityRingColor(level),
                        borderWidth: level == FertilityLevel.peak ? 3 : 2,
                        shadow: const [
                          BoxShadow(
                            color: Color(0x99FFC107),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    );
                  },
                  selectedBuilder: (context, day, focusedDay) {
                    final isPeriodEdge = isSameDay(day, _periodStart) ||
                        isSameDay(day, _periodEnd);
                    return _phaseBand(
                      day,
                      _dayCircle(
                        day,
                        fill: isPeriodEdge ? Colors.pink : null,
                        border: Colors.pink.shade700,
                        textColor:
                            isPeriodEdge ? Colors.white : Colors.black87,
                      ),
                    );
                  },
                  defaultBuilder: (context, day, focusedDay) {
                    final phase = _phaseOf(day);
                    if (phase == null) return null;
                    final level = _levelOf(day);
                    final info = [
                      phaseLabel(phase),
                      if (level != FertilityLevel.none) fertilityLabel(level),
                    ].join('\n');

                    return Tooltip(
                      message: info,
                      child: _phaseBand(
                        day,
                        _dayCircle(
                          day,
                          border: level == FertilityLevel.none
                              ? null
                              : fertilityRingColor(level),
                          borderWidth: level == FertilityLevel.peak ? 3 : 2,
                        ),
                      ),
                    );
                  },
                  markerBuilder: (context, day, events) {
                    final mood = _notes[dayKey(day)]?.mood;
                    if (mood == null) return null;
                    return Positioned(
                      bottom: 1,
                      child: Text(
                        moods[mood],
                        style: const TextStyle(fontSize: 10),
                      ),
                    );
                  },
                ),
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  FilledButton(
                    onPressed: daySelected ? _setStart : null,
                    child: const Text('Začátek'),
                  ),
                  OutlinedButton(
                    onPressed: daySelected ? _setEnd : null,
                    child: const Text('Konec'),
                  ),
                ],
              ),
              _legend(),
              _fertilityInfo(),
              _dayDetail(),
            ],
          ),
        ),
      ),
    );
  }
}
