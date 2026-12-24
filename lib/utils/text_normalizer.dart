/// Normalizes German, Spanish, and Turkish text to plain ASCII lowercase
/// for umlaut/accent-insensitive search and tag matching.
///
/// German: ä->a, ö->o, ü->u, ß->ss
/// Spanish: á->a, é->e, í->i, ó->o, ú->u, ñ->n, ü->u, ¿/¡ stripped
/// Turkish: ç->c, ğ->g, ı->i, İ->i, ö->o, ş->s, ü->u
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
    // Spanish
    0x00E1: 'a', // á
    0x00C1: 'a', // Á
    0x00E9: 'e', // é
    0x00C9: 'e', // É
    0x00ED: 'i', // í
    0x00CD: 'i', // Í
    0x00F3: 'o', // ó
    0x00D3: 'o', // Ó
    0x00FA: 'u', // ú
    0x00DA: 'u', // Ú
    0x00F1: 'n', // ñ
    0x00D1: 'n', // Ñ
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
    // Common Latin accents
    0x00E2: 'a', // â
    0x00C2: 'a', // Â
    0x00EE: 'i', // î
    0x00CE: 'i', // Î
    0x00FB: 'u', // û
    0x00DB: 'u', // Û
  };

  /// Normalize [input] to lowercase ASCII without diacritics, umlauts,
  /// Spanish inverted punctuation, or stray combining marks.
  static String normalize(String input) {
    if (input.isEmpty) return '';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      // Skip Unicode combining diacritical marks (e.g. U+0307).
      if (rune >= 0x0300 && rune <= 0x036F) continue;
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
