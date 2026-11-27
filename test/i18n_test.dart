import 'package:flutter_test/flutter_test.dart';
import 'package:canada_citizenship_test/core/i18n/tr.dart';
import 'package:canada_citizenship_test/core/i18n/strings_all.dart';

void main() {
  test('resolve maps device languages', () {
    expect(Lang.resolve('system', 'ar'), 'ar');
    expect(Lang.resolve('system', 'fil'), 'tl');
    expect(Lang.resolve('system', 'de'), 'en');
    expect(Lang.resolve('hi', 'en'), 'hi');
  });
  test('every wave-two language translates the core strings', () {
    for (final c in ['zh', 'pa', 'hi', 'ar', 'ur', 'tl']) {
      Lang.code = c;
      expect(tr('Settings'), isNot('Settings'), reason: c);
      expect(tr('{n} questions', {'n': 5}), contains('5'), reason: c);
      expect(otherStrings[c]!.length, greaterThan(180), reason: c);
    }
    Lang.code = 'ar';
    expect(Lang.isRtl, isTrue);
    Lang.code = 'en';
  });
}
