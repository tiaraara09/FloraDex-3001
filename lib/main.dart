import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';

import 'package:floradex_3001/providers/auth_provider.dart';
import 'package:floradex_3001/providers/theme_provider.dart';
import 'package:floradex_3001/providers/profile_provider.dart';
import 'package:floradex_3001/providers/favorite_provider.dart';

import 'package:floradex_3001/pages/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Inisialisasi SharedPreferences.

  // Inisialisasi Firebase.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Membaca tema yang pernah disimpan.
  final prefs = SharedPreferencesAsync();

  final initialDark =
      await prefs.getBool('theme_dark') ?? false;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(
            prefs,
            initialIsDark: initialDark,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileProvider(prefs),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoriteProvider(prefs),
        ),
      ],
      child: const FloraDexApp(),
    ),
  );
}

class FloraDexApp extends StatelessWidget {
  const FloraDexApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FloraDex',

      themeMode: theme.themeMode,
      theme: theme.lightTheme,
      darkTheme: theme.darkTheme,

      home: const AuthGate(),
    );
  }
}