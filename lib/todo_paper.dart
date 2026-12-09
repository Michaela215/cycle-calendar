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
  static const rowHeight = 40.0;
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
    return PhysicalShape(
      clipper: _TornEdgeClipper(),
      color: Colors.white,
      elevation: 3,
      shadowColor: Colors.black38,
      child: CustomPaint(
        painter: _LinesPainter(firstLine: 64, spacing: rowHeight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 44,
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
    );
  }
}

/// Zoubkovaný horní okraj – papír vypadá jako utržený.
class _TornEdgeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const tooth = 8.0;
    const depth = 6.0;
    final path = Path()..moveTo(0, depth);
    var x = 0.0;
    var up = true;
    while (x < size.width) {
      x = min(x + tooth, size.width);
      path.lineTo(x, up ? 0 : depth);
      up = !up;
    }
    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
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
    for (var y = firstLine; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(covariant _LinesPainter oldDelegate) => false;
}