import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:roznamcha/data/entry.dart';

/// One entry as JSON text: the test data for `fromJson`.
const _rainText = '''
{
  "id": 3,
  "title": "Rain in Lahore",
  "body": "It rained all evening.",
  "date": "2026-11-20T00:00:00.000",
  "mood": "happy"
}
''';

/// The same entry without its mood: test data with a missing field.
const _noMoodText = '''
{
  "id": 3,
  "title": "Rain in Lahore",
  "body": "It rained all evening.",
  "date": "2026-11-20T00:00:00.000"
}
''';

final _quiz = Entry(
  id: 7,
  title: 'Quiz went badly',
  body: 'I mixed up Row and Column again.',
  date: DateTime(2026, 11, 18, 21, 30),
  mood: Mood.sad,
);

/// From JSON text to a map, as `PrefsEntryRepository.load` does for each
/// item of the list.
Map<String, dynamic> decode(String text) {
  return jsonDecode(text) as Map<String, dynamic>;
}

void main() {
  // TODO 2
  test('fromJson reads the id, the title and the body', () {
    final entry = Entry.fromJson(decode(_rainText));
    expect(entry.id, 3);
    expect(entry.title, 'Rain in Lahore');
    expect(entry.body, 'It rained all evening.');
  });

  test('fromJson makes a DateTime from the date and a Mood from the mood', () {
    final entry = Entry.fromJson(decode(_rainText));
    expect(entry.date, DateTime(2026, 11, 20));
    expect(entry.mood, Mood.happy);
  });

  test('fromJson throws when a field is missing', () {
    expect(() => Entry.fromJson(decode(_noMoodText)), throwsA(anything));
  });

  // TODO 3
  test('toJson gives a map with five keys', () {
    final json = _quiz.toJson();
    expect(json.keys.toSet(), {'id', 'title', 'body', 'date', 'mood'});
    expect(json['id'], 7);
    expect(json['title'], 'Quiz went badly');
    expect(json['body'], 'I mixed up Row and Column again.');
  });

  test('toJson writes the date as a text and the mood as its name', () {
    final json = _quiz.toJson();
    expect(json['date'], '2026-11-18T21:30:00.000');
    expect(json['mood'], 'sad');
  });

  // TODO 2 and TODO 3
  test('An entry that goes to JSON text and comes back is the same entry', () {
    // Test data that is hard on purpose: quote marks, a new line and Urdu.
    final written = Entry(
      id: 12,
      title: 'Ammi said: "Come home early"',
      body: 'First line.\nSecond line.\nروزنامچہ',
      date: DateTime(2026, 12, 1, 23, 59, 58),
      mood: Mood.okay,
    );
    // Object -> map -> text, and then text -> map -> object.
    final text = jsonEncode(written.toJson());
    final read = Entry.fromJson(decode(text));
    expect(read.id, written.id);
    expect(read.title, written.title);
    expect(read.body, written.body);
    expect(read.date, written.date);
    expect(read.mood, written.mood);
  });
}
