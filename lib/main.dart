import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/router.dart';
import 'app/theme.dart';

// Entry point dell'app
// Qui inizializziamo tutto e avviamo l'app
void main() {
  runApp(
    // Riverpod wrapper per gestire lo state management
    const ProviderScope(
      child: NeoOtakuApp(),
    ),
  );
}

// Widget principale dell'app
// Configura il tema e il routing
class NeoOtakuApp extends ConsumerWidget {
  const NeoOtakuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ottieni il router configurato
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'NeoOtaku Chill',
      // Tema dark di default (stile neo)
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      // Usa GoRouter per la navigazione
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

