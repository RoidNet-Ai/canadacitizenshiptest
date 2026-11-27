import 'fr.dart';
import 'strings_all.dart';

/// Minimal runtime translation. Source strings are the English text.
/// `{name}` placeholders are filled from [args]. Unknown keys fall back to
/// English, so a missing string never breaks the screen.
class Lang {
  static String code = 'en';

  static bool get isFr => code == 'fr';

  /// Right-to-left interface languages.
  static bool get isRtl => code == 'ar' || code == 'ur';

  /// Interface languages, in menu order: code and native name.
  static const ui = <(String, String)>[
    ('en', 'English'),
    ('fr', 'Français'),
    ('zh', '简体中文'),
    ('pa', 'ਪੰਜਾਬੀ'),
    ('hi', 'हिन्दी'),
    ('ar', 'العربية'),
    ('ur', 'اردو'),
    ('tl', 'Tagalog'),
  ];

  /// Question and fact content exists in English and French only.
  static String contentFor(String code) => code == 'fr' ? 'fr' : 'en';

  /// Resolves the saved choice ('system' or a code) to a language code.
  static String resolve(String saved, String deviceLanguage) {
    final codes = ui.map((e) => e.$1);
    if (codes.contains(saved)) return saved;
    if (deviceLanguage == 'fil') return 'tl';
    return codes.contains(deviceLanguage) ? deviceLanguage : 'en';
  }
}

String tr(String en, [Map<String, Object> args = const {}]) {
  final map = Lang.isFr ? frStrings : otherStrings[Lang.code];
  var s = map?[en] ?? en;
  args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
  return s;
}
