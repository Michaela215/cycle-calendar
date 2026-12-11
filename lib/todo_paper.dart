import 'dart:math';

import 'package:flutter/material.dart';

import 'app_style.dart';
import 'day_notes_storage.dart';

class TodoPaper extends StatefulWidget {
  const TodoPaper({
    super.key,
    required this.items,
    required this.onAdd,
    required this.onToggle,
    required this.onRemove,
  });

  final List<TodoItem> items;
  final ValueChanged<String> onAdd;
  final ValueChanged<int> onToggle;
  final ValueChanged<int> onRemove;

  @override
  State<TodoPaper> createState() => _TodoPaperState();
}

class _TodoPaperState extends State<TodoPaper> {
  static const maxPaperWidth = 380.0;
  static const rowHeight = 40.0;
  static const topPadding = 30.0;
  static const headerHeight = 44.0;
  static const edge = _TornEdgeClipper.maxDepth;

  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onAdd(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
        return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxPaperWidth),
        child: PhysicalShape(
          clipper: _TornEdgeClipper(),
          color: Colors.white,
          elevation: 8,
          shadowColor: Colors.black54,
          child: CustomPaint(
            painter: _LinesPainter(
              firstLine: topPadding + headerHeight,
              spacing: rowHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                edge + 10,
                topPadding,
                edge + 4,
                28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: headerHeight,
                    child: Text('To-do list', style: scriptStyle(28)),
                  ),
                  for (var i = 0; i < widget.items.length; i++)
                    SizedBox(
                      height: rowHeight,
                      child: Row(
                        children: [
                          Checkbox(
                            value: widget.items[i].done,
                            onChanged: (_) => widget.onToggle(i),
                            visualDensity: VisualDensity.compact,
                          ),
                          Expanded(
                            child: Text(
                              widget.items[i].text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                color: widget.items[i].done
                                    ? Colors.black38
                                    : textColor,
                                decoration: widget.items[i].done
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            tooltip: 'Smazat úkol',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => widget.onRemove(i),
                          ),
                        ],
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          maxLength: maxTodoLength,
                          decoration: const InputDecoration(
                            hintText: 'Nový úkol…',
                            border: InputBorder.none,
                            counterText: '',
                          ),
                          onSubmitted: (_) => _submit(),
                        ),
                      ),
                      TextButton(
                        onPressed: _submit,
                        child: const Text('Přidat'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Okousaný okraj ze všech čtyř stran – jako ustřižený kousek papíru.
class _TornEdgeClipper extends CustomClipper<Path> {
  static const maxDepth = 12.0;

  @override
  Path getClip(Size size) {
    // Pevné „semínko“ = zoubky vypadají pokaždé stejně, neposkakují.
    final random = Random(7);
    double jag() => random.nextDouble() * maxDepth;
    double step() => 5 + random.nextDouble() * 12;

    final w = size.width;
    final h = size.height;
    final path = Path()..moveTo(jag(), jag());

    // Horní okraj: zleva doprava
    for (var x = 0.0; x < w;) {
      x = min(x + step(), w);
      path.lineTo(x, jag());
    }
    // Pravý okraj: shora dolů
    for (var y = 0.0; y < h;) {
      y = min(y + step(), h);
      path.lineTo(w - jag(), y);
    }
    // Dolní okraj: zprava doleva
    for (var x = w; x > 0;) {
      x = max(x - step(), 0);
      path.lineTo(x, h - jag());
    }
    // Levý okraj: zdola nahoru
    for (var y = h; y > 0;) {
      y = max(y - step(), 0);
      path.lineTo(jag(), y);
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _LinesPainter extends CustomPainter {
  _LinesPainter({required this.firstLine, required this.spacing});

  final double firstLine;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0xFFB3D4F5)
      ..strokeWidth = 1;
    for (var y = firstLine; y < size.height - 20; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(covariant _LinesPainter oldDelegate) => false;
}
