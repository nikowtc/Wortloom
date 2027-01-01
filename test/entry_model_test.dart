import 'package:flutter_test/flutter_test.dart';
import 'package:wortloom/models/entry_model.dart';
import 'package:wortloom/models/language_model.dart';

EntryModel _entry({
  String id = 'guest_1_1',
  String language = 'de',
  String main = 'Haus',
  String sub = '',
  List<String> tags = const [],
}) {
  return EntryModel(
    id: id,
    language: language,
    type: 'word',
    mainText: main,
    subText: sub,
    searchKey: EntryModel.buildSearchKey(main, sub),
    tags: tags,
    createdAt: DateTime(2026, 1, 1),
  );
}

void main() {
  group('EntryModel cloud limits', () {
    test('toFirestore only writes fields allowed by firestore.rules', () {
      const allowed = {
        'language',
        'type',
        'mainText',
        'subText',
        'searchKey',
        'tags',
        'createdAt',
      };
      expect(allowed.containsAll(_entry().toFirestore().keys), isTrue);
      expect(allowed.containsAll(_entry(language: 'ru').toFirestore(isUpdate: true).keys), isTrue);
    });

    test('normal entries fit, oversized or empty ones do not', () {
      expect(_entry().fitsCloudLimits, isTrue);
      expect(_entry(language: 'ru').fitsCloudLimits, isTrue);
      expect(_entry(language: 'custom_jp').fitsCloudLimits, isTrue);
      expect(_entry(language: 'BAD CODE!').fitsCloudLimits, isFalse);
      expect(_entry(main: '').fitsCloudLimits, isFalse);
      expect(
        _entry(main: 'a' * (EntryModel.maxMainTextLength + 1)).fitsCloudLimits,
        isFalse,
      );
      expect(
        _entry(sub: 'a' * (EntryModel.maxSubTextLength + 1)).fitsCloudLimits,
        isFalse,
      );
      expect(
        _entry(tags: List.generate(EntryModel.maxTags + 1, (i) => 't$i'))
            .fitsCloudLimits,
        isFalse,
      );
      expect(
        _entry(tags: ['a' * (EntryModel.maxTagLength + 1)]).fitsCloudLimits,
        isFalse,
      );
      expect(
        _entry(tags: ['bad\ntag']).fitsCloudLimits,
        isFalse,
      );
      expect(
        _entry(tags: ['əlifba', 'кириллица', '日本語', '中文', 'pīnyīn'])
            .fitsCloudLimits,
        isTrue,
      );
    });

    test('sanitizeTag strips control chars, trims, and enforces maxTagLength', () {
      expect(EntryModel.sanitizeTag('  #B1\n\tVerb  '), equals('B1 Verb'));
      expect(
        EntryModel.sanitizeTag('a' * (EntryModel.maxTagLength + 25)).length,
        equals(EntryModel.maxTagLength),
      );
      expect(EntryModel.sanitizeTag('azərbaycanca_ə'), equals('azərbaycanca_ə'));
    });

    test('normalizedTags caches diacritic-stripped tags for search', () {
      final entry = _entry(tags: const ['Önemli', 'Ёжик', 'Azərbaycan']);
      expect(entry.normalizedTags, equals(['onemli', 'ежик', 'azerbaycan']));
      expect(identical(entry.normalizedTags, entry.normalizedTags), isTrue);
    });

    test('guest ids are valid Firestore document ids', () {
      expect(EntryModel.isValidCloudDocId('guest_1735111111111111_3'), isTrue);
      expect(EntryModel.isValidCloudDocId(''), isFalse);
      expect(EntryModel.isValidCloudDocId('a/b'), isFalse);
      expect(EntryModel.isValidCloudDocId('..'), isFalse);
      expect(EntryModel.isValidCloudDocId('__x__'), isFalse);
    });
  });

  group('StudyLanguage model and presets', () {
    test('toFirestore only writes fields allowed by firestore.rules', () {
      const allowed = {'code', 'name', 'shortCode', 'specialChars', 'sortOrder'};
      final ru = LanguagePresets.findByCode('ru')!.toStudyLanguage(isTr: true);
      expect(allowed.containsAll(ru.toFirestore().keys), isTrue);
      expect(ru.fitsCloudLimits, isTrue);
      expect(ru.specialChars.length, equals(33));
    });

    test('parses separated and continuous special character strings', () {
      expect(
        StudyLanguage.parseSpecialCharsInput('ä ö ü ß ä'),
        equals(['ä', 'ö', 'ü', 'ß']),
      );
      expect(
        StudyLanguage.parseSpecialCharsInput('абвгё'),
        equals(['а', 'б', 'в', 'г', 'ё']),
      );
      expect(StudyLanguage.uppercaseChar('ß'), equals('ẞ'));
      expect(StudyLanguage.uppercaseChar('ё'), equals('Ё'));
    });

    test('slugifies arbitrary names to valid Firestore document ids', () {
      expect(StudyLanguage.slugify('Rusça'), equals('rusca'));
      expect(StudyLanguage.isValidCode(StudyLanguage.slugify('Rusça')), isTrue);
      expect(StudyLanguage.isValidCode(StudyLanguage.slugify('日本語')), isTrue);
    });

    test('disambiguateCode keeps 24-char slugs valid and unique', () {
      const maxSlug = 'abcdefghijklmnopqrstuvwx'; // 24 chars
      expect(maxSlug.length, equals(StudyLanguage.maxCodeLength));
      final existing = {maxSlug};
      final second = StudyLanguage.disambiguateCode(maxSlug, existing);
      expect(second, isNot(equals(maxSlug)));
      expect(StudyLanguage.isValidCode(second), isTrue);
      expect(second.length, lessThanOrEqualTo(StudyLanguage.maxCodeLength));

      existing.add(second);
      final third = StudyLanguage.disambiguateCode(maxSlug, existing);
      expect(existing.contains(third), isFalse);
      expect(StudyLanguage.isValidCode(third), isTrue);
    });

    test('rejects invalid sortOrder and control chars in specialChars', () {
      const badOrder = StudyLanguage(
        code: 'de',
        name: 'German',
        shortCode: 'DE',
        sortOrder: -1,
      );
      expect(badOrder.fitsCloudLimits, isFalse);

      const badChar = StudyLanguage(
        code: 'de',
        name: 'German',
        shortCode: 'DE',
        specialChars: ['a\nb'],
      );
      expect(badChar.fitsCloudLimits, isFalse);

      expect(
        StudyLanguage.parseSpecialCharsInput('ä\n\rö\tü'),
        equals(['ä', 'ö', 'ü']),
      );
    });

    test('includes Chinese (Pinyin), Japanese, and Azerbaijani presets', () {
      final zh = LanguagePresets.findByCode('zh')!.toStudyLanguage();
      final ja = LanguagePresets.findByCode('ja')!.toStudyLanguage();
      final az = LanguagePresets.findByCode('az')!.toStudyLanguage();

      expect(zh.specialChars.length, equals(24));
      expect(zh.specialChars, containsAll(['ā', 'á', 'ǎ', 'à', 'ǖ', 'ǜ']));
      expect(zh.fitsCloudLimits, isTrue);

      expect(ja.specialChars, isEmpty);
      expect(ja.fitsCloudLimits, isTrue);

      expect(az.specialChars, equals(['ç', 'ə', 'ğ', 'ı', 'ö', 'ş', 'ü']));
      expect(StudyLanguage.uppercaseChar('ə'), equals('Ə'));
      expect(az.fitsCloudLimits, isTrue);
    });
  });
}
