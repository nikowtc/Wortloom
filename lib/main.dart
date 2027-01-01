import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wortloom/firebase_options.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/providers/app_provider.dart';
import 'package:wortloom/screens/email_verification_screen.dart';
import 'package:wortloom/screens/home_screen.dart';
import 'package:wortloom/screens/login_screen.dart';
import 'package:wortloom/services/firebase_service.dart' as wortloom_firebase;
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';
import 'package:wortloom/utils/date_locale_loader.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SharedPreferences? prefs;

  // Run independent startup tasks (Firebase + SharedPreferences) in parallel.
  await Future.wait([
    Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ),
    SharedPreferences.getInstance().then<void>((instance) {
      prefs = instance;
    }).catchError((Object e) {
      if (kDebugMode) {
        debugPrint('Wortloom: SharedPreferences unavailable at startup: $e');
      }
    }),
  ]);

  // Initialize date formatting symbols ONLY for the active UI locale;
  // other locales load lazily on demand in AppProvider.setUiLocale().
  final savedUiLocale = prefs?.getString('ui_locale');
  final initialLocale = AppLocale.isSupported(savedUiLocale)
      ? AppLocale.fromCode(savedUiLocale)
      : AppLocale.tr;
  await DateLocaleLoader.ensureLoaded(initialLocale);

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(
        wortloom_firebase.FirebaseService.instance,
        initialPrefs: prefs,
      ),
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
          supportedLocales: [
            for (final loc in AppLocale.values) loc.materialLocale,
          ],
          locale: state.locale,
          home: Builder(
            builder: (appContext) {
              final reduced = AppMotion.reduceMotion(appContext);
              return AnimatedSwitcher(
                duration: AppMotion.pageOf(appContext),
                reverseDuration: AppMotion.microOf(appContext),
                switchInCurve: AppMotion.curve,
                switchOutCurve: AppMotion.exitCurve,
                transitionBuilder: (child, animation) {
                  if (reduced) return child;
                  final slide = Tween<Offset>(
                    begin: AppMotion.subtleSlideOffset,
                    end: Offset.zero,
                  ).animate(animation);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: slide,
                      child: child,
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey<String>(homeKey),
                  child: home,
                ),
              );
            },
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
