/// Normalizes German and Turkish text to plain ASCII lowercase
/// for umlaut/accent-insensitive search and tag matching.
///
/// German: ä->a, ö->o, ü->u, ß->ss
/// Turkish: ç->c, ğ->g, ı->i, İ->i, ö->o, ş->s, ü->u
class TextNormalizer {
  static const Map<String, String> _replacements = {
    // German
    'ä': 'a',
    'ö': 'o',
    'ü': 'u',
    'ß': 'ss',
    'Ä': 'a',
    'Ö': 'o',
    'Ü': 'u',
    'ẞ': 'ss',
    // Turkish (ö, ü already covered by German; included here for completeness)
    'ç': 'c',
    'ğ': 'g',
    'ı': 'i',
    'İ': 'i',
    'ş': 's',
    'Ç': 'c',
    'Ğ': 'g',
    'Ş': 's',
  };

  /// Normalize [input] to lowercase ASCII without diacritics or umlauts.
  static String normalize(String input) {
    final buffer = StringBuffer();
    for (final ch in input.toLowerCase().codeUnits) {
      final c = String.fromCharCode(ch);
      buffer.write(_replacements[c] ?? c);
    }
    return buffer.toString();
  }
}
