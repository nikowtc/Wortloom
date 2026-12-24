import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:wortloom/firebase_options.dart';
import 'package:wortloom/providers/app_provider.dart';
import 'package:wortloom/screens/email_verification_screen.dart';
import 'package:wortloom/screens/home_screen.dart';
import 'package:wortloom/screens/login_screen.dart';
import 'package:wortloom/services/firebase_service.dart' as wortloom_firebase;
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase initialization (desktop, android, ios).
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Date formatting symbols for both Turkish and English locales.
  await Future.wait([
    initializeDateFormatting('tr_TR', null),
    initializeDateFormatting('en_US', null),
  ]);

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(wortloom_firebase.FirebaseService.instance),
      child: const WortloomApp(),
    ),
  );
}

class WortloomApp extends StatelessWidget {
  const WortloomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<
        AppProvider,
        ({
          bool isLoading,
          bool hasSession,
          bool needsEmailVerification,
          ThemeData theme,
          Locale locale,
        })>(
      selector: (_, p) => (
        isLoading: p.isLoading,
        hasSession: p.hasSession,
        needsEmailVerification: p.needsEmailVerification,
        theme: p.theme,
        locale: p.materialLocale,
      ),
      builder: (context, state, _) {
        final Widget home;
        final String homeKey;
        if (state.isLoading) {
          home = const _StartupSplash();
          homeKey = 'splash';
        } else if (state.needsEmailVerification) {
          home = const EmailVerificationScreen();
          homeKey = 'verify_email';
        } else if (state.hasSession) {
          home = const HomeScreen();
          homeKey = 'home';
        } else {
          home = const LoginScreen();
          homeKey = 'login';
        }

        return MaterialApp(
          title: 'Wortloom',
          debugShowCheckedModeBanner: false,
          theme: state.theme,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('tr', 'TR'),
            Locale('en', 'US'),
          ],
          locale: state.locale,
          home: AnimatedSwitcher(
            duration: AppMotion.normal,
            switchInCurve: AppMotion.curve,
            switchOutCurve: AppMotion.exitCurve,
            child: KeyedSubtree(
              key: ValueKey<String>(homeKey),
              child: home,
            ),
          ),
        );
      },
    );
  }
}

/// Calm editorial splash shown briefly while session state resolves.
class _StartupSplash extends StatelessWidget {
  const _StartupSplash();

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    return Scaffold(
      backgroundColor: c.canvas,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  'Wortloom',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.8,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(width: 2),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: c.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: c.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
