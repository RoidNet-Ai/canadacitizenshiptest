import 'dart:convert';
import 'dart:math';

import '../i18n/tr.dart';

/// A practice question written for this app from facts in the public guide.
class Question {
  const Question({
    required this.id,
    required this.chapter,
    required this.level,
    required this.text,
    required this.correct,
    required this.distractors,
    required this.explanation,
    required this.volatile,
    required this.isTrueFalse,
  });

  factory Question.fromJson(Map<String, dynamic> j) {
    final tf = j['t'] == 'tf';
    return Question(
      id: j['id'] as String,
      chapter: j['c'] as String,
      level: j['l'] as int,
      text: j['q'] as String,
      correct: tf ? ((j['a'] as bool) ? 'True' : 'False') : j['a'] as String,
      distractors: tf
          ? [((j['a'] as bool) ? 'False' : 'True')]
          : List<String>.from(j['d'] as List),
      explanation: j['e'] as String,
      volatile: j['v'] as bool,
      isTrueFalse: tf,
    );
  }

  final String id;
  final String chapter;
  final int level;
  final String text;
  final String correct;
  final List<String> distractors;
  final String explanation;

  /// The fact may change over time, so the UI shows an "as of the guide" note.
  final bool volatile;
  final bool isTrueFalse;
}

/// A question with its options in display order.
class Presented {
  const Presented(this.question, this.options, this.correctIndex);

  final Question question;
  final List<String> options;
  final int correctIndex;

  /// True/false keeps a fixed order; multiple choice is shuffled.
  factory Presented.of(Question q, Random rnd) {
    if (q.isTrueFalse) {
      return Presented(q, const ['True', 'False'], q.correct == 'True' ? 0 : 1);
    }
    final options = [q.correct, ...q.distractors]..shuffle(rnd);
    return Presented(q, options, options.indexOf(q.correct));
  }
}

class Fact {
  const Fact(this.chapter, this.title, this.body);

  final String chapter;
  final String title;
  final String body;
}

class TimelineEvent {
  const TimelineEvent(this.year, this.title, this.detail, this.chapter);

  final int year;
  final String title;
  final String detail;
  final String chapter;
}

class Province {
  const Province({
    required this.name,
    required this.capital,
    required this.region,
    required this.year,
    required this.col,
    required this.row,
    required this.code,
  });

  final String name;
  final String capital;
  final String region;
  final int year;
  final int col;
  final int row;
  final String code;

  bool get isTerritory => region == 'north';
}

class Content {
  const Content({
    required this.questions,
    required this.facts,
    required this.timeline,
    required this.provinces,
  });

  /// Parses the four bundled JSON documents.
  factory Content.parse({
    required String questions,
    required String facts,
    required String timeline,
    required String provinces,
  }) {
    List<Map<String, dynamic>> rows(String s) =>
        (jsonDecode(s) as List).cast<Map<String, dynamic>>();
    return Content(
      questions: rows(questions).map(Question.fromJson).toList(),
      facts: rows(facts)
          .map(
            (j) => Fact(
              j['c'] as String,
              j['title'] as String,
              j['body'] as String,
            ),
          )
          .toList(),
      timeline: rows(timeline)
          .map(
            (j) => TimelineEvent(
              j['year'] as int,
              j['title'] as String,
              j['detail'] as String,
              j['c'] as String,
            ),
          )
          .toList(),
      provinces: rows(provinces)
          .map(
            (j) => Province(
              name: j['name'] as String,
              capital: j['capital'] as String,
              region: j['region'] as String,
              year: j['year'] as int,
              col: j['col'] as int,
              row: j['row'] as int,
              code: j['code'] as String,
            ),
          )
          .toList(),
    );
  }

  final List<Question> questions;
  final List<Fact> facts;
  final List<TimelineEvent> timeline;
  final List<Province> provinces;

  Question question(String id) => questions.firstWhere((q) => q.id == id);

  List<Question> inChapter(String chapter) =>
      questions.where((q) => q.chapter == chapter).toList();

  List<Fact> factsIn(String chapter) =>
      facts.where((f) => f.chapter == chapter).toList();
}

/// Display names in the active language. The English name stays the id.
const _frProvinces = {
  'Yukon': 'Yukon',
  'Northwest Territories': 'Territoires du Nord-Ouest',
  'Nunavut': 'Nunavut',
  'British Columbia': 'Colombie-Britannique',
  'Alberta': 'Alberta',
  'Saskatchewan': 'Saskatchewan',
  'Manitoba': 'Manitoba',
  'Ontario': 'Ontario',
  'Quebec': 'Québec',
  'Newfoundland and Labrador': 'Terre-Neuve-et-Labrador',
  'New Brunswick': 'Nouveau-Brunswick',
  'Prince Edward Island': 'Île-du-Prince-Édouard',
  'Nova Scotia': 'Nouvelle-Écosse',
};

String provinceName(Province p) =>
    Lang.isFr ? (_frProvinces[p.name] ?? p.name) : p.name;

String capitalName(Province p) =>
    Lang.isFr && p.capital == 'Québec City' ? 'Québec' : p.capital;
