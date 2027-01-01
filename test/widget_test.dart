import 'package:flutter_test/flutter_test.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/utils/date_locale_loader.dart';
import 'package:wortloom/utils/text_normalizer.dart';

void main() {
  group('TextNormalizer', () {
    test('removes Spanish accents', () {
      expect(TextNormalizer.normalize('qué'), equals('que'));
      expect(TextNormalizer.normalize('español'), equals('espanol'));
      expect(TextNormalizer.normalize('Alemania'), equals('alemania'));
      expect(TextNormalizer.normalize('¿Cómo estás?'), equals('como estas?'));
    });

    test('removes Turkish diacritics', () {
      expect(TextNormalizer.normalize('Çanakkale'), equals('canakkale'));
      expect(TextNormalizer.normalize('İstanbul'), equals('istanbul'));
      expect(TextNormalizer.normalize('şişe'), equals('sise'));
    });

    test('lowercases and strips inverted punctuation', () {
      expect(TextNormalizer.normalize('¡Hola!'), equals('hola!'));
      expect(TextNormalizer.normalize('¿qué?'), equals('que?'));
    });

    test('normalizes Cyrillic ё, Azerbaijani ə, Pinyin, and European diacritics', () {
      expect(TextNormalizer.normalize('Ёжик'), equals('ежик'));
      expect(TextNormalizer.normalize('Cœur'), equals('coeur'));
      expect(TextNormalizer.normalize('Łódź'), equals('lodz'));
      expect(TextNormalizer.normalize('Azərbaycan'), equals('azerbaycan'));
      expect(TextNormalizer.normalize('nǐ hǎo lǚxíng'), equals('ni hao luxing'));
    });

    test('strips invisible zero-width and Unicode Bidi control characters', () {
      expect(
        TextNormalizer.normalize('\uFEFF\u202EHallo\u200B Welt\u2066'),
        equals('hallo welt'),
      );
      final huge = 'Ä' * 10000;
      expect(TextNormalizer.normalize(huge).length, equals(10000));
    });
  });

  group('DateLocaleLoader lazy caching', () {
    test('loads only requested locale and skips native-formatted locales', () async {
      expect(DateLocaleLoader.isReady(AppLocale.az), isTrue);
      expect(DateLocaleLoader.isReady(AppLocale.zh), isTrue);
      expect(DateLocaleLoader.isReady(AppLocale.ja), isTrue);

      await DateLocaleLoader.ensureLoaded(AppLocale.tr);
      expect(DateLocaleLoader.isReady(AppLocale.tr), isTrue);

      final tr = const AppStrings(AppLocale.tr);
      expect(tr.formatShortDate(DateTime(2026, 5, 10)).isNotEmpty, isTrue);
    });
  });

  group('AppStrings 10 locales', () {
    test('supports all 10 requested UI languages', () {
      expect(
        AppLocale.values.map((l) => l.code).toList(),
        equals(['az', 'tr', 'en', 'de', 'ru', 'es', 'fr', 'it', 'zh', 'ja']),
      );
      for (final loc in AppLocale.values) {
        final s = AppStrings(loc);
        expect(s.signIn.isNotEmpty, isTrue);
        expect(s.allDays.isNotEmpty, isTrue);
        expect(s.categoryPlural('word').isNotEmpty, isTrue);
      }
    });

    test('formats Azerbaijani and CJK dates naturally', () {
      final date = DateTime(2026, 12, 21);
      final az = const AppStrings(AppLocale.az);
      expect(az.formatShortDate(date), equals('21 Dek'));
      expect(az.formatFullDate(date), equals('21 Dek 2026'));

      final zh = const AppStrings(AppLocale.zh);
      expect(zh.formatShortDate(date), equals('12月21日'));
      expect(zh.formatFullDate(date), equals('2026年12月21日'));

      final ja = const AppStrings(AppLocale.ja);
      expect(ja.formatShortDate(date), equals('12月21日'));
    });
  });
}
