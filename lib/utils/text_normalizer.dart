/// Normalizes multilingual text for accent/umlaut/diacritic-insensitive search
/// and tag matching while preserving non-Latin scripts (Cyrillic, Greek, etc.).
///
/// German: ä->a, ö->o, ü->u, ß->ss
/// Spanish / French / Italian / Portuguese / Polish / Nordic: common diacritics stripped
/// Turkish: ç->c, ğ->g, ı->i, İ->i, ö->o, ş->s, ü->u
/// Russian Cyrillic: ё->е (so searching with е also matches ё)
class TextNormalizer {
  TextNormalizer._();

  static const Map<int, String> _replacements = {
    // German
    0x00E4: 'a', // ä
    0x00F6: 'o', // ö
    0x00FC: 'u', // ü
    0x00DF: 'ss', // ß
    0x00C4: 'a', // Ä
    0x00D6: 'o', // Ö
    0x00DC: 'u', // Ü
    0x1E9E: 'ss', // ẞ
    // Spanish / Portuguese / French / Italian Latin accents
    0x00E0: 'a', // à
    0x00C0: 'a', // À
    0x00E1: 'a', // á
    0x00C1: 'a', // Á
    0x00E2: 'a', // â
    0x00C2: 'a', // Â
    0x00E3: 'a', // ã
    0x00C3: 'a', // Ã
    0x00E5: 'a', // å
    0x00C5: 'a', // Å
    0x00E6: 'ae', // æ
    0x00C6: 'ae', // Æ
    0x00E8: 'e', // è
    0x00C8: 'e', // È
    0x00E9: 'e', // é
    0x00C9: 'e', // É
    0x00EA: 'e', // ê
    0x00CA: 'e', // Ê
    0x00EB: 'e', // ë
    0x00CB: 'e', // Ë
    0x00EC: 'i', // ì
    0x00CC: 'i', // Ì
    0x00ED: 'i', // í
    0x00CD: 'i', // Í
    0x00EE: 'i', // î
    0x00CE: 'i', // Î
    0x00EF: 'i', // ï
    0x00CF: 'i', // Ï
    0x00F1: 'n', // ñ
    0x00D1: 'n', // Ñ
    0x00F2: 'o', // ò
    0x00D2: 'o', // Ò
    0x00F3: 'o', // ó
    0x00D3: 'o', // Ó
    0x00F4: 'o', // ô
    0x00D4: 'o', // Ô
    0x00F5: 'o', // õ
    0x00D5: 'o', // Õ
    0x00F8: 'o', // ø
    0x00D8: 'o', // Ø
    0x0153: 'oe', // œ
    0x0152: 'oe', // Œ
    0x00F9: 'u', // ù
    0x00D9: 'u', // Ù
    0x00FA: 'u', // ú
    0x00DA: 'u', // Ú
    0x00FB: 'u', // û
    0x00DB: 'u', // Û
    0x00FF: 'y', // ÿ
    0x0178: 'y', // Ÿ
    0x00BF: '', // ¿
    0x00A1: '', // ¡
    // Turkish
    0x00E7: 'c', // ç
    0x011F: 'g', // ğ
    0x0131: 'i', // ı
    0x0130: 'i', // İ (handled before toLowerCase so no stray combining dot)
    0x015F: 's', // ş
    0x00C7: 'c', // Ç
    0x011E: 'g', // Ğ
    0x015E: 's', // Ş
    // Polish
    0x0105: 'a', // ą
    0x0104: 'a', // Ą
    0x0107: 'c', // ć
    0x0106: 'c', // Ć
    0x0119: 'e', // ę
    0x0118: 'e', // Ę
    0x0142: 'l', // ł
    0x0141: 'l', // Ł
    0x0144: 'n', // ń
    0x0143: 'n', // Ń
    0x015B: 's', // ś
    0x015A: 's', // Ś
    0x017A: 'z', // ź
    0x0179: 'z', // Ź
    0x017C: 'z', // ż
    0x017B: 'z', // Ż
    // Azerbaijani
    0x0259: 'e', // ə
    0x018F: 'e', // Ə
    // Chinese Pinyin toned vowels
    0x0101: 'a', // ā
    0x0100: 'a', // Ā
    0x01CE: 'a', // ǎ
    0x01CD: 'a', // Ǎ
    0x0113: 'e', // ē
    0x0112: 'e', // Ē
    0x011B: 'e', // ě
    0x011A: 'e', // Ě
    0x012B: 'i', // ī
    0x012A: 'i', // Ī
    0x01D0: 'i', // ǐ
    0x01CF: 'i', // Ǐ
    0x014D: 'o', // ō
    0x014C: 'o', // Ō
    0x01D2: 'o', // ǒ
    0x01D1: 'o', // Ǒ
    0x016B: 'u', // ū
    0x016A: 'u', // Ū
    0x01D4: 'u', // ǔ
    0x01D3: 'u', // Ǔ
    0x01D6: 'u', // ǖ
    0x01D5: 'u', // Ǖ
    0x01D8: 'u', // ǘ
    0x01D7: 'u', // Ǘ
    0x01DA: 'u', // ǚ
    0x01D9: 'u', // Ǚ
    0x01DC: 'u', // ǜ
    0x01DB: 'u', // Ǜ
    // Russian Cyrillic ё -> е
    0x0451: 'е', // ё
    0x0401: 'е', // Ё
  };

  /// Returns true for invisible zero-width or Unicode Bidi override/isolate
  /// control characters that can break search matching or spoof display order.
  static bool _isInvisibleOrBidiControl(int rune) {
    return (rune >= 0x200B && rune <= 0x200F) || // ZWSP, ZWNJ, ZWJ, LRM, RLM
        (rune >= 0x202A && rune <= 0x202E) || // LRE, RLE, PDF, LRO, RLO
        (rune >= 0x2066 && rune <= 0x2069) || // LRI, RLI, FSI, PDI
        rune == 0xFEFF; // BOM / ZWNBSP
  }

  /// Normalize [input] to lowercase without diacritics, umlauts,
  /// Spanish inverted punctuation, combining marks, or invisible Bidi controls.
  static String normalize(String input) {
    if (input.isEmpty) return '';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      // Fast-path printable ASCII to avoid per-character String allocations.
      if (rune < 0x80) {
        if (rune >= 0x41 && rune <= 0x5A) {
          buffer.writeCharCode(rune + 32);
        } else {
          buffer.writeCharCode(rune);
        }
        continue;
      }
      // Skip Unicode combining diacritical marks (e.g. U+0307) and Bidi controls.
      if ((rune >= 0x0300 && rune <= 0x036F) || _isInvisibleOrBidiControl(rune)) {
        continue;
      }
      final mapped = _replacements[rune];
      if (mapped != null) {
        buffer.write(mapped);
      } else {
        buffer.write(String.fromCharCode(rune).toLowerCase());
      }
    }
    return buffer.toString();
  }
}
