import 'package:canada_citizenship_test/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _ratio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final b in Brightness.values) {
    testWidgets('text and accent colours pass WCAG AA in $b', (t) async {
      late BuildContext ctx;
      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(b),
          home: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      );
      final s = Theme.of(ctx).colorScheme;
      final pairs = <String, (Color, Color)>{
        'body on surface': (s.onSurface, s.surface),
        'body on card': (s.onSurface, s.surfaceContainerHigh),
        'muted on card': (s.onSurfaceVariant, s.surfaceContainerHigh),
        'button text': (s.onPrimary, s.primary),
        'primary on surface': (s.primary, s.surface),
        'success on card': (AppColors.success(ctx), s.surfaceContainerHigh),
        'maple on card': (AppColors.maple_(ctx), s.surfaceContainerHigh),
        'gold on card': (AppColors.gold(ctx), s.surfaceContainerHigh),
        'primary on tint': (s.primary, AppColors.tint(ctx)),
      };
      pairs.forEach((name, p) {
        expect(
          _ratio(p.$1, p.$2),
          greaterThanOrEqualTo(4.5),
          reason: '$name in $b',
        );
      });
    });
  }
}
