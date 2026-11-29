import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Policy guard: the app and its store text never promise ad removal.
/// "Ad privacy options" (the UMP consent settings label) stays allowed.
void main() {
  final patterns = <RegExp>[
    RegExp(r'remove\s+ads', caseSensitive: false),
    RegExp(r'ad[-\s]?free', caseSensitive: false),
    RegExp(r'without\s+ads', caseSensitive: false),
    RegExp(r'no\s+ads\b', caseSensitive: false),
    RegExp(r'hide\s+the\s+banner', caseSensitive: false),
    RegExp(r'ads\s+removed', caseSensitive: false),
    RegExp(r'reklamsız|reklamları kaldır|reklam yok', caseSensitive: false),
    RegExp(
      r'إزالة الإعلانات|أزل الإعلانات|بدون إعلانات|بدون اعلانات|لا إعلانات|إخفاء الإعلانات',
    ),
    RegExp(
      r'sin anuncios|eliminar anuncios|quitar anuncios|sin publicidad',
      caseSensitive: false,
    ),
    RegExp(
      r'sans publicité|sans pub\b|retirer les publicités|supprimer les publicités',
      caseSensitive: false,
    ),
    RegExp(r'去除广告|无广告|移除广告'),
    RegExp(r'ਵਿਗਿਆਪਨ ਹਟਾਓ|ਵਿਗਿਆਪਨ-ਰਹਿਤ'),
    RegExp(r'विज्ञापन हटाएँ|विज्ञापन-मुक्त|बिना विज्ञापन'),
    RegExp(r'اشتہارات ہٹائیں|بغیر اشتہارات'),
    RegExp(r'alisin ang ads|walang ads', caseSensitive: false),
  ];

  Iterable<File> textFiles(Directory d) => d
      .listSync(recursive: true)
      .whereType<File>()
      .where(
        (f) => RegExp(r'\.(dart|txt|md|json|yaml|xml|arb)$').hasMatch(f.path),
      );

  test('no ad-free claims anywhere', () {
    final files = <File>[
      ...textFiles(Directory('lib')),
      ...textFiles(Directory('tools/i18n')),
      ...textFiles(Directory('store')),
      if (Directory('fastlane').existsSync())
        ...textFiles(Directory('fastlane')),
      ...textFiles(Directory('assets/data')),
      File('README.md'),
    ];
    final hits = <String>[];
    for (final f in files) {
      if (!f.existsSync()) continue;
      final body = f.readAsStringSync();
      for (final p in patterns) {
        final m = p.firstMatch(body);
        if (m != null) hits.add('${f.path}: "${m.group(0)}"');
      }
    }
    expect(hits, isEmpty, reason: hits.join('\n'));
  });
}
