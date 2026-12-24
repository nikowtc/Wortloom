import 'package:flutter_test/flutter_test.dart';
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
  });
}
