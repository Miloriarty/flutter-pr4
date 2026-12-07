import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/di.dart';
import '../core/password_strength.dart';
import '../data/history_storage.dart';
import '../data/password_repository.dart';

class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({super.key});

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  final _repository = getIt<PasswordRepository>();
  final _history = getIt<HistoryStorage>();

  double _length = 16;
  bool _excludeNumbers = false;
  bool _excludeSpecial = false;
  String _password = '';
  bool _loading = false;
  String? _error;

  Future<void> _generate() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final password = await _repository.generatePassword(
        length: _length.round(),
        excludeNumbers: _excludeNumbers,
        excludeSpecialChars: _excludeSpecial,
      );
      _history.add(password);
      setState(() => _password = password);
    } catch (e) {
      setState(() => _error = 'Не удалось получить пароль. Проверьте интернет и API-ключ.');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: _password));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Пароль скопирован')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strength = _password.isEmpty ? null : PasswordStrength.of(_password);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(
                  height: 60,
                  child: Center(
                    child: _loading
                        ? const CircularProgressIndicator()
                        : SelectableText(
                            _error ?? (_password.isEmpty ? 'Пароль появится здесь' : _password),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              fontFamily: 'monospace',
                              color: _error != null ? Colors.red : null,
                            ),
                          ),
                  ),
                ),
                if (strength != null && !_loading) ...[
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: strength.value,
                    color: strength.color,
                    minHeight: 6,
                  ),
                  const SizedBox(height: 4),
                  Text(strength.label, style: TextStyle(color: strength.color)),
                  TextButton.icon(
                    onPressed: _copy,
                    icon: const Icon(Icons.copy),
                    label: const Text('Копировать'),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Длина: ${_length.round()}', style: Theme.of(context).textTheme.titleMedium),
        Slider(
          value: _length,
          min: 8,
          max: 64,
          divisions: 56,
          label: '${_length.round()}',
          onChanged: (v) => setState(() => _length = v),
        ),
        SwitchListTile(
          title: const Text('Без цифр'),
          value: _excludeNumbers,
          onChanged: (v) => setState(() => _excludeNumbers = v),
        ),
        SwitchListTile(
          title: const Text('Без спецсимволов'),
          value: _excludeSpecial,
          onChanged: (v) => setState(() => _excludeSpecial = v),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _loading ? null : _generate,
          icon: const Icon(Icons.refresh),
          label: const Text('Сгенерировать'),
        ),
      ],
    );
  }
}
