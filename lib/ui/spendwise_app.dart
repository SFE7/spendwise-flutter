import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/spendwise_provider.dart';
import 'app_shell.dart';

class SpendWiseApp extends StatelessWidget {
  const SpendWiseApp({super.key});

  static const background = Color(0xFF101416);
  static const surface = Color(0xFF1A2224);
  static const mint = Color(0xFF68D9B3);
  static const muted = Color(0xFF9BA9A6);

  @override
  Widget build(BuildContext context) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: mint,
          brightness: Brightness.dark,
          surface: surface,
        ).copyWith(
          primary: mint,
          secondary: const Color(0xFFFFB46A),
          surface: surface,
          error: const Color(0xFFFF879A),
        );

    return MaterialApp(
      title: 'SpendWise',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: scheme,
        scaffoldBackgroundColor: background,
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: const CardThemeData(
          color: surface,
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF303A3A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        textTheme: ThemeData.dark().textTheme.apply(
          bodyColor: const Color(0xFFF2F5F4),
          displayColor: const Color(0xFFF2F5F4),
        ),
      ),
      home: Consumer<SpendWiseProvider>(
        builder: (context, store, _) {
          if (store.isLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (store.loadError case final error?) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off_rounded, size: 44),
                      const SizedBox(height: 16),
                      Text(error, textAlign: TextAlign.center),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: store.load,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          return const AppShell();
        },
      ),
    );
  }
}
