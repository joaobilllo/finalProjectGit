import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/search_history_provider.dart';

/// Settings screen
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return ListView(
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Aparência',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.brightness_6),
                title: const Text('Tema'),
                subtitle: Text(_getThemeModeText(settingsProvider.themeMode)),
                onTap: () => _showThemeDialog(context, settingsProvider),
              ),
              const Divider(),
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Grade de GIFs',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.grid_view),
                title: const Text('Colunas na grade'),
                subtitle: Text('${settingsProvider.gridColumns} colunas'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Slider(
                  value: settingsProvider.gridColumns.toDouble(),
                  min: 2,
                  max: 4,
                  divisions: 2,
                  label: '${settingsProvider.gridColumns}',
                  onChanged: (value) {
                    settingsProvider.setGridColumns(value.toInt());
                  },
                ),
              ),
              const Divider(),
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Dados',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Consumer<SearchHistoryProvider>(
                builder: (context, historyProvider, child) {
                  return ListTile(
                    leading: const Icon(Icons.delete_outline),
                    title: const Text('Limpar histórico de busca'),
                    subtitle: Text(
                      '${historyProvider.history.length} itens',
                    ),
                    onTap: () {
                      _showClearHistoryDialog(context, historyProvider);
                    },
                  );
                },
              ),
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Sobre',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Versão'),
                subtitle: Text('1.0.0'),
              ),
              const ListTile(
                leading: Icon(Icons.code),
                title: Text('GIF Search App'),
                subtitle: Text('Desenvolvido com Flutter'),
              ),
            ],
          );
        },
      ),
    );
  }

  String _getThemeModeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Claro';
      case ThemeMode.dark:
        return 'Escuro';
      case ThemeMode.system:
        return 'Sistema';
    }
  }

  void _showThemeDialog(BuildContext context, SettingsProvider provider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Escolher tema'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<ThemeMode>(
                title: const Text('Sistema'),
                value: ThemeMode.system,
                groupValue: provider.themeMode,
                onChanged: (value) {
                  if (value != null) {
                    provider.setThemeMode(value);
                    Navigator.pop(context);
                  }
                },
              ),
              RadioListTile<ThemeMode>(
                title: const Text('Claro'),
                value: ThemeMode.light,
                groupValue: provider.themeMode,
                onChanged: (value) {
                  if (value != null) {
                    provider.setThemeMode(value);
                    Navigator.pop(context);
                  }
                },
              ),
              RadioListTile<ThemeMode>(
                title: const Text('Escuro'),
                value: ThemeMode.dark,
                groupValue: provider.themeMode,
                onChanged: (value) {
                  if (value != null) {
                    provider.setThemeMode(value);
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showClearHistoryDialog(
    BuildContext context,
    SearchHistoryProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Limpar histórico'),
          content: const Text(
            'Tem certeza que deseja limpar todo o histórico de busca?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                provider.clearHistory();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Histórico limpo'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              child: const Text('Limpar'),
            ),
          ],
        );
      },
    );
  }
}
