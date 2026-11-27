import 'package:material_ui/material_ui.dart';

import '../i18n/tr.dart';

/// One chapter of the official study guide, in guide order.
class Chapter {
  const Chapter(this.id, this._title, this._blurb, this.icon, this.examWeight);

  final String id;
  final String _title;
  final String _blurb;

  String get title => tr(_title);
  String get blurb => tr(_blurb);
  final IconData icon;

  /// Relative share of questions drawn for a simulated test.
  final int examWeight;
}

const chapters = <Chapter>[
  Chapter(
    'apply',
    'Test and Oath',
    'Format, passing score, ceremony.',
    Icons.how_to_reg_rounded,
    1,
  ),
  Chapter(
    'rights',
    'Rights and Responsibilities',
    'Charter, freedoms, duties.',
    Icons.balance_rounded,
    2,
  ),
  Chapter(
    'who',
    'Who We Are',
    'Peoples, languages, diversity.',
    Icons.groups_rounded,
    2,
  ),
  Chapter(
    'history',
    'Canada\'s History',
    'From the Vikings to the world wars.',
    Icons.history_edu_rounded,
    4,
  ),
  Chapter(
    'modern',
    'Modern Canada',
    'Postwar change, culture, innovators.',
    Icons.science_rounded,
    2,
  ),
  Chapter(
    'gov',
    'How Canadians Govern Themselves',
    'Crown, Parliament, three levels.',
    Icons.account_balance_rounded,
    3,
  ),
  Chapter(
    'elect',
    'Federal Elections',
    'Who votes and how.',
    Icons.how_to_vote_rounded,
    2,
  ),
  Chapter(
    'justice',
    'The Justice System',
    'Courts, police, due process.',
    Icons.gavel_rounded,
    1,
  ),
  Chapter(
    'symbols',
    'Canadian Symbols',
    'Flag, anthem, honours, holidays.',
    Icons.flag_rounded,
    2,
  ),
  Chapter(
    'economy',
    'Canada\'s Economy',
    'Trade and industries.',
    Icons.trending_up_rounded,
    1,
  ),
  Chapter(
    'regions',
    'Canada\'s Regions',
    'Provinces, territories, capitals.',
    Icons.map_rounded,
    3,
  ),
];

Chapter chapterById(String id) => chapters.firstWhere((c) => c.id == id);
