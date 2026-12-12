import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:palabra/firebase_options.dart';
import 'package:palabra/providers/app_provider.dart';
import 'package:palabra/services/firebase_service.dart' as palabra_firebase;
import 'package:palabra/screens/home_screen.dart';
import 'package:palabra/screens/login_screen.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase initialization (desktop, android, ios).
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Configure Firestore persistent cache so Windows and Android both store
  // unlimited offline data. Reads render from cache immediately (airplane mode),
  // and writes queue locally without blocking the UI.
  try {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  } catch (_) {
    // Platforms that reject persistence settings fail safely.
  }

  // Turkish date formatting for showDatePicker / date badges.
  await initializeDateFormatting('tr_TR', null);

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(palabra_firebase.FirebaseService.instance),
      child: const PalabraApp(),
    ),
  );
}

class PalabraApp extends StatelessWidget {
  const PalabraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        return MaterialApp(
          title: 'Palabra',
          debugShowCheckedModeBanner: false,
          theme: provider.theme,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('tr', 'TR')],
          locale: const Locale('tr', 'TR'),
          home: provider.isAuthenticated ? const HomeScreen() : const LoginScreen(),
        );
      },
    );
  }
}
