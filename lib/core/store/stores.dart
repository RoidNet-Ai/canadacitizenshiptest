import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../i18n/tr.dart';

import '../engine/leitner.dart';

final prefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override prefsProvider in main()'),
);

/// Injectable clock so date logic is testable.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

// ---------------------------------------------------------------- settings

class Settings {
  const Settings({
    this.onboarded = false,
    this.themeCode = 'system',
    this.textScale = 1.0,
    this.testDate,
    this.dailyGoal = 20,
    this.language = 'system',
    this.reminderOn = false,
    this.reminderMinutes = 1200,
  });

  final bool onboarded;
  final String themeCode;
  final double textScale;
  final DateTime? testDate;
  final int dailyGoal;

  /// 'system', 'en' or 'fr'.
  final String language;

  /// Opt-in daily reminder, minutes after midnight (default 20:00).
  final bool reminderOn;
  final int reminderMinutes;

  Settings copyWith({
    bool? onboarded,
    String? themeCode,
    double? textScale,
    DateTime? testDate,
    bool clearTestDate = false,
    int? dailyGoal,
    String? language,
    bool? reminderOn,
    int? reminderMinutes,
  }) => Settings(
    onboarded: onboarded ?? this.onboarded,
    themeCode: themeCode ?? this.themeCode,
    textScale: textScale ?? this.textScale,
    testDate: clearTestDate ? null : (testDate ?? this.testDate),
    dailyGoal: dailyGoal ?? this.dailyGoal,
    language: language ?? this.language,
    reminderOn: reminderOn ?? this.reminderOn,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
  );
}

class SettingsNotifier extends Notifier<Settings> {
  static const _kOnboarded = 'onboarded';
  static const _kTheme = 'theme';
  static const _kScale = 'text_scale';
  static const _kTestDate = 'test_date';
  static const _kGoal = 'daily_goal';
  static const _kRemOn = 'reminder_on';
  static const _kRemMin = 'reminder_minutes';
  static const _kLang = 'language';

  SharedPreferences get _prefs => ref.read(prefsProvider);

  @override
  Settings build() {
    final p = ref.read(prefsProvider);
    final date = p.getString(_kTestDate);
    return Settings(
      onboarded: p.getBool(_kOnboarded) ?? false,
      themeCode: p.getString(_kTheme) ?? 'system',
      textScale: p.getDouble(_kScale) ?? 1.0,
      testDate: date == null ? null : DateTime.tryParse(date),
      dailyGoal: p.getInt(_kGoal) ?? 20,
      language: p.getString(_kLang) ?? 'system',
      reminderOn: p.getBool(_kRemOn) ?? false,
      reminderMinutes: p.getInt(_kRemMin) ?? 1200,
    );
  }

  void completeOnboarding() {
    _prefs.setBool(_kOnboarded, true);
    state = state.copyWith(onboarded: true);
  }

  void setTheme(String code) {
    _prefs.setString(_kTheme, code);
    state = state.copyWith(themeCode: code);
  }

  void setTextScale(double scale) {
    _prefs.setDouble(_kScale, scale);
    state = state.copyWith(textScale: scale);
  }

  void setTestDate(DateTime? date) {
    if (date == null) {
      _prefs.remove(_kTestDate);
      state = state.copyWith(clearTestDate: true);
    } else {
      _prefs.setString(_kTestDate, date.toIso8601String());
      state = state.copyWith(testDate: date);
    }
  }

  void setLanguage(String code) {
    _prefs.setString(_kLang, code);
    state = state.copyWith(language: code);
  }

  void setReminder({required bool on, int? minutes}) {
    _prefs.setBool(_kRemOn, on);
    if (minutes != null) _prefs.setInt(_kRemMin, minutes);
    state = state.copyWith(reminderOn: on, reminderMinutes: minutes);
  }

  void setDailyGoal(int goal) {
    _prefs.setInt(_kGoal, goal);
    state = state.copyWith(dailyGoal: goal);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, Settings>(
  SettingsNotifier.new,
);

/// The language actually in use: the saved choice, or the device language.
final languageProvider = Provider<String>((ref) {
  final saved = ref.watch(settingsProvider.select((s) => s.language));
  final device = PlatformDispatcher.instance.locale.languageCode;
  return Lang.resolve(saved, device);
});

// ---------------------------------------------------------------- progress

/// One finished simulated test.
class ExamResult {
  const ExamResult({
    required this.at,
    required this.score,
    required this.total,
    required this.seconds,
    required this.wrongIds,
  });

  factory ExamResult.fromJson(Map<String, dynamic> j) => ExamResult(
    at: DateTime.parse(j['at'] as String),
    score: j['score'] as int,
    total: j['total'] as int,
    seconds: j['sec'] as int,
    wrongIds: List<String>.from(j['wrong'] as List),
  );

  final DateTime at;
  final int score;
  final int total;
  final int seconds;
  final List<String> wrongIds;

  bool get passed => score >= 15;

  Map<String, dynamic> toJson() => {
    'at': at.toIso8601String(),
    'score': score,
    'total': total,
    'sec': seconds,
    'wrong': wrongIds,
  };
}

class Progress {
  const Progress({
    this.stats = const {},
    this.exams = const [],
    this.answersByDay = const {},
  });

  final Map<String, QStat> stats;
  final List<ExamResult> exams;

  /// Answers given per day number, used for the daily goal and the streak.
  final Map<int, int> answersByDay;

  int get totalAnswered => stats.values.fold(0, (a, s) => a + s.seen);

  int answeredOn(int day) => answersByDay[day] ?? 0;

  /// Consecutive days with at least one answer, counting back from today
  /// (or from yesterday if today has none yet).
  int streak(int today) {
    var day = answeredOn(today) > 0 ? today : today - 1;
    var n = 0;
    while (answeredOn(day) > 0) {
      n++;
      day--;
    }
    return n;
  }
}

class ProgressNotifier extends Notifier<Progress> {
  static const _kStats = 'stats';
  static const _kExams = 'exams';
  static const _kDays = 'answers_by_day';

  SharedPreferences get _prefs => ref.read(prefsProvider);

  @override
  Progress build() {
    final p = ref.read(prefsProvider);
    try {
      final stats = (jsonDecode(p.getString(_kStats) ?? '{}') as Map).map(
        (k, v) => MapEntry(k as String, QStat.fromList(v as List)),
      );
      final exams = (p.getStringList(_kExams) ?? [])
          .map(
            (s) => ExamResult.fromJson(jsonDecode(s) as Map<String, dynamic>),
          )
          .toList();
      final days = (jsonDecode(p.getString(_kDays) ?? '{}') as Map).map(
        (k, v) => MapEntry(int.parse(k as String), v as int),
      );
      return Progress(stats: stats, exams: exams, answersByDay: days);
    } on Object {
      // Corrupt saved data should never block the app from starting.
      return const Progress();
    }
  }

  int get _today => dayNumber(ref.read(clockProvider)());

  /// Records one answer and updates its spaced-repetition box.
  void record(String id, {required bool correct}) {
    final stats = {...state.stats};
    stats[id] = (stats[id] ?? const QStat()).answered(
      correct: correct,
      today: _today,
    );
    final days = {...state.answersByDay};
    days[_today] = (days[_today] ?? 0) + 1;
    state = Progress(stats: stats, exams: state.exams, answersByDay: days);
    _save();
  }

  void addExam(ExamResult result) {
    state = Progress(
      stats: state.stats,
      exams: [...state.exams, result],
      answersByDay: state.answersByDay,
    );
    _save();
  }

  void reset() {
    state = const Progress();
    _prefs
      ..remove(_kStats)
      ..remove(_kExams)
      ..remove(_kDays);
  }

  void _save() {
    _prefs.setString(
      _kStats,
      jsonEncode(state.stats.map((k, v) => MapEntry(k, v.toList()))),
    );
    _prefs.setStringList(
      _kExams,
      state.exams.map((e) => jsonEncode(e.toJson())).toList(),
    );
    _prefs.setString(
      _kDays,
      jsonEncode(state.answersByDay.map((k, v) => MapEntry('$k', v))),
    );
  }
}

final progressProvider = NotifierProvider<ProgressNotifier, Progress>(
  ProgressNotifier.new,
);
