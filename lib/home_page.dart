import 'package:flutter/material.dart';

import 'app_style.dart';
import 'striped_background.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.userName,
    required this.onOpenCalendar,
    required this.onOpenTodo,
    this.onEditName,
  });

  final String userName;
  final VoidCallback onOpenCalendar;
  final VoidCallback onOpenTodo;
  final VoidCallback? onEditName;

  @override
  Widget build(BuildContext context) {
    return StripedBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          actions: [
            IconButton(
              icon: const Icon(Icons.person_outline),
              tooltip: 'Změnit oslovení',
              onPressed: onEditName,
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const Text(
                  'Feel & Flow 🌸',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  userName.isEmpty ? 'Vítej' : 'Vítej, $userName',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, color: textColor),
                ),
                const SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _HomeAction(
                      icon: Icons.calendar_month,
                      label: 'Kalendář',
                      tooltip: 'Otevřít kalendář',
                      onTap: onOpenCalendar,
                    ),
                    const SizedBox(width: 32),
                    _HomeAction(
                      icon: Icons.check_box_outlined,
                      label: 'To-do list',
                      tooltip: 'Otevřít dnešní to-do list',
                      onTap: onOpenTodo,
                    ),
                  ],
                ),
                const Spacer(),
                const Text(
                  'Feel & Flow není zdravotnický prostředek ani antikoncepce. '
                  'Odhady jsou pouze orientační.',
                  textAlign: TextAlign.center,
                  style: infoStyle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeAction extends StatelessWidget {
  const _HomeAction({
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 56,
                color: Colors.pink.shade700,
                semanticLabel: tooltip,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(fontSize: 18, color: textColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}