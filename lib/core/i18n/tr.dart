import 'fr.dart';

/// Minimal runtime translation. Source strings are the English text.
/// `{name}` placeholders are filled from [args]. Unknown keys fall back to
/// English, so a missing French string never breaks the screen.
class Lang {
  static String code = 'en';

  static bool get isFr => code == 'fr';

  /// Resolves the saved choice ('system', 'en', 'fr') to a language code.
  static String resolve(String saved, String deviceLanguage) {
    if (saved == 'en' || saved == 'fr') return saved;
    return deviceLanguage == 'fr' ? 'fr' : 'en';
  }
}

String tr(String en, [Map<String, Object> args = const {}]) {
  var s = Lang.isFr ? (frStrings[en] ?? en) : en;
  args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
  return s;
}
