import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),

      body: SwitchListTile(
        title: const Text('Mode Gelap'),
        subtitle: Text(
          theme.isDark
              ? 'Tema gelap aktif'
              : 'Tema terang aktif',
        ),
        secondary: Icon(
          theme.isDark
              ? Icons.dark_mode
              : Icons.light_mode,
        ),
        value: theme.isDark,

        onChanged: (_) {
          context.read<ThemeProvider>().toggleTheme();
        },
      ),
    );
  }
}