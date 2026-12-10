import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// French typography guard.
///
/// French requires a space before ? and ! (we use a no-break space so the
/// mark never starts a line). A tight "?" is the clearest sign that a string
/// was written by someone who does not typeset French, so this test keeps it
/// from creeping back into the question bank or the UI strings.
void main() {
  final tight = RegExp(r'\S[?!]');

  test('French questions use a space before ? and !', () {
    final raw = File('assets/data/fr/questions.json').readAsStringSync();
    final items = jsonDecode(raw) as List<dynamic>;
    final offenders = <String>[];
    for (final item in items) {
      final q = item as Map<String, dynamic>;
      final fields = <String>[
        q['q'] as String,
        if (q['a'] is String) q['a'] as String,
        ...((q['d'] as List<dynamic>? ?? const []).cast<String>()),
        q['e'] as String,
      ];
      for (final text in fields) {
        if (tight.hasMatch(text)) offenders.add('${q['id']}: $text');
      }
    }
    expect(offenders, isEmpty, reason: offenders.take(5).join(' | '));
  });

  test('French UI strings use a space before ? and !', () {
    final source = File('lib/core/i18n/fr.dart').readAsStringSync();
    final values = RegExp(r'^\s*"[^"]*":\s*(".*")\s*,?\s*$', multiLine: true)
        .allMatches(source)
        .map((m) => m.group(1)!);
    final offenders = values.where(tight.hasMatch).toList();
    expect(offenders, isEmpty, reason: offenders.take(5).join(' | '));
  });
}
