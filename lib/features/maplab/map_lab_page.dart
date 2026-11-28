import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/content_repository.dart';
import '../../core/data/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/i18n/tr.dart';
import '../../widgets/common.dart';

/// A tile map of Canada. Find the named province or territory; each round
/// then asks for its capital.
class MapLabPage extends ConsumerStatefulWidget {
  const MapLabPage({super.key});

  @override
  ConsumerState<MapLabPage> createState() => _MapLabPageState();
}

class _MapLabPageState extends ConsumerState<MapLabPage> {
  final _rnd = Random();
  late Province _target;
  bool _ready = false;
  Province? _wrongTap;
  bool _found = false;
  int _score = 0;
  int _rounds = 0;
  List<String> _capitalOptions = [];
  String? _capitalPick;

  void _next(List<Province> all) {
    _target = all[_rnd.nextInt(all.length)];
    _found = false;
    _wrongTap = null;
    _capitalPick = null;
    final others = all.where((p) => p != _target).map(capitalName).toList()
      ..shuffle(_rnd);
    _capitalOptions = [capitalName(_target), ...others.take(3)]..shuffle(_rnd);
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Province lab')),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Center(
              child: Text(tr('Score {a} / {b}', {'a': _score, 'b': _rounds})),
            ),
          ),
        ],
      ),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => StateView(
          icon: Icons.cloud_off_rounded,
          title: tr('Could not load content.'),
          actionLabel: tr('Try again'),
          onAction: () => ref.invalidate(contentProvider),
        ),
        data: (c) {
          if (!_ready) {
            _next(c.provinces);
            _ready = true;
          }
          final cols = c.provinces.map((p) => p.col).reduce(max) + 1;
          final rows = c.provinces.map((p) => p.row).reduce(max) + 1;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                _found
                    ? tr('What is the capital of {name}?', {
                        'name': provinceName(_target),
                      })
                    : tr('Tap {name}', {'name': provinceName(_target)}),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              AspectRatio(
                aspectRatio: cols / (rows * 1.3),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final w = box.maxWidth / cols;
                    final h = box.maxHeight / rows;
                    return Stack(
                      children: [
                        for (final p in c.provinces)
                          Positioned(
                            left: p.col * w,
                            top: p.row * h,
                            width: w,
                            height: h,
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: Semantics(
                                button: true,
                                label: p.name,
                                child: Material(
                                  color: _found && p == _target
                                      ? AppColors.success(context)
                                      : p == _wrongTap
                                      ? AppColors.maple_(context)
                                      : p.isTerritory
                                      ? AppColors.tint(context)
                                      : scheme.primary,
                                  borderRadius: BorderRadius.circular(8),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: _found
                                        ? null
                                        : () => setState(() {
                                            _rounds++;
                                            if (p == _target) {
                                              _found = true;
                                            } else {
                                              _wrongTap = p;
                                              _next(c.provinces);
                                            }
                                          }),
                                    child: Center(
                                      child: Text(
                                        p.code,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color:
                                              (_found && p == _target) ||
                                                  p == _wrongTap
                                              ? Colors.black
                                              : p.isTerritory
                                              ? scheme.onSurface
                                              : scheme.onPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              if (_found)
                for (final o in _capitalOptions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: OutlinedButton(
                      onPressed: _capitalPick != null
                          ? null
                          : () {
                              setState(() => _capitalPick = o);
                              final ok = o == capitalName(_target);
                              if (ok) _score++;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ok
                                        ? tr('Correct. Joined in {y}.', {
                                            'y': _target.year,
                                          })
                                        : tr('It is {c}.', {
                                            'c': capitalName(_target),
                                          }),
                                  ),
                                ),
                              );
                              Future.delayed(
                                const Duration(milliseconds: 900),
                                () {
                                  if (mounted) {
                                    setState(() => _next(c.provinces));
                                  }
                                },
                              );
                            },
                      child: Text(o),
                    ),
                  ),
              if (_wrongTap != null && !_found)
                Text(
                  tr('That was {name}. New target above.', {
                    'name': provinceName(_wrongTap!),
                  }),
                  style: TextStyle(color: AppColors.maple_(context)),
                ),
            ],
          );
        },
      ),
    );
  }
}
