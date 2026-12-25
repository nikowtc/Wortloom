import 'package:flutter_test/flutter_test.dart';
import 'package:wortloom/models/entry_model.dart';

EntryModel _entry({
  String id = 'guest_1_1',
  String main = 'Haus',
  String sub = '',
  List<String> tags = const [],
}) {
  return EntryModel(
    id: id,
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
      expect(allowed.containsAll(_entry().toFirestore(isUpdate: true).keys), isTrue);
    });

    test('normal entries fit, oversized or empty ones do not', () {
      expect(_entry().fitsCloudLimits, isTrue);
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
    });

    test('guest ids are valid Firestore document ids', () {
      expect(EntryModel.isValidCloudDocId('guest_1735111111111111_3'), isTrue);
      expect(EntryModel.isValidCloudDocId(''), isFalse);
      expect(EntryModel.isValidCloudDocId('a/b'), isFalse);
      expect(EntryModel.isValidCloudDocId('..'), isFalse);
      expect(EntryModel.isValidCloudDocId('__x__'), isFalse);
    });
  });
}
