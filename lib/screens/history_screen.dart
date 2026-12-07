import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/di.dart';
import '../core/password_strength.dart';
import '../data/history_storage.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _history = getIt<HistoryStorage>();

  void _copy(String password) {
    Clipboard.setData(ClipboardData(text: password));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Пароль скопирован')),
    );
  }

  Future<void> _clear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Очистить историю?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Очистить')),
        ],
      ),
    );
    if (ok == true) setState(_history.clear);
  }

  @override
  Widget build(BuildContext context) {
    final items = _history.items;

    if (items.isEmpty) {
      return const Center(child: Text('История пуста'));
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final password = items[index];
              final strength = PasswordStrength.of(password);
              return Dismissible(
                key: ValueKey('$password$index'),
                background: Container(color: Colors.red),
                onDismissed: (_) => setState(() => _history.remove(password)),
                child: ListTile(
                  leading: Icon(Icons.lock, color: strength.color),
                  title: Text(password, style: const TextStyle(fontFamily: 'monospace')),
                  subtitle: Text('${password.length} символов · ${strength.label}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () => _copy(password),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton.icon(
            onPressed: _clear,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Очистить историю'),
          ),
        ),
      ],
    );
  }
}
