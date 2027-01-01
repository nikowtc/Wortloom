import 'package:intl/date_symbol_data_local.dart';
import 'package:wortloom/l10n/app_strings.dart';

/// Lazily initializes `intl` date formatting symbols one locale at a time and
/// caches loaded locales in memory so startup never blocks on all 10 languages.
class DateLocaleLoader {
  DateLocaleLoader._();

  static final Set<String> _loadedLocales = <String>{};

  /// Locales that format dates natively in [AppStrings] without `DateFormat`.
  static bool _needsIntlDateSymbols(AppLocale locale) {
    return locale != AppLocale.az &&
        locale != AppLocale.zh &&
        locale != AppLocale.ja;
  }

  /// Ensures `intl` date symbols are loaded for [locale] (no-op if cached or
  /// formatted natively).
  static Future<void> ensureLoaded(AppLocale locale) async {
    if (!_needsIntlDateSymbols(locale)) return;
    final key = locale.intlLocale;
    if (_loadedLocales.contains(key)) return;
    await initializeDateFormatting(key, null);
    _loadedLocales.add(key);
  }

  /// Whether [locale] has already been loaded or requires no `intl` symbols.
  static bool isReady(AppLocale locale) {
    return !_needsIntlDateSymbols(locale) ||
        _loadedLocales.contains(locale.intlLocale);
  }
}
