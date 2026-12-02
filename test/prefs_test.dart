import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:roznamcha/data/entry.dart';
import 'package:roznamcha/data/prefs.dart';

import 'fake_prefs.dart';

final _chai = Entry(
  id: 1,
  title: 'Chai with Zain',
  body: 'Two cups each.',
  date: DateTime(2026, 11, 5),
  mood: Mood.happy,
);

final _quiz = Entry(
  id: 2,
  title: 'Quiz went badly',
  body: 'I mixed up Row and Column again.',
  date: DateTime(2026, 11, 18),
  mood: Mood.sad,
);

/// Test data: a saved list of two entries, as JSON text.
const _twoEntriesText = '''
[
  {
    "id": 1,
    "title": "Chai with Zain",
    "body": "Two cups each.",
    "date": "2026-11-05T00:00:00.000",
    "mood": "happy"
  },
  {
    "id": 2,
    "title": "Quiz went badly",
    "body": "I mixed up Row and Column again.",
    "date": "2026-11-18T00:00:00.000",
    "mood": "sad"
  }
]
''';

/// Test data: three entries, and the second one has no date.
const _oneBrokenText = '''
[
  {
    "id": 1,
    "title": "Chai with Zain",
    "body": "Two cups each.",
    "date": "2026-11-05T00:00:00.000",
    "mood": "happy"
  },
  {
    "id": 2,
    "title": "Quiz went badly",
    "body": "I mixed up Row and Column again.",
    "mood": "sad"
  },
  {
    "id": 3,
    "title": "Rain in Lahore",
    "body": "It rained all evening.",
    "date": "2026-11-20T00:00:00.000",
    "mood": "happy"
  }
]
''';

/// The titles of [entries], in order.
List<String> titles(List<Entry> entries) {
  return [for (final entry in entries) entry.title];
}

void main() {
  // These three tests pass before and after the TODOs: `openPrefs` and the
  // name repository's `load` are given code.
  test('The store refuses a key that is not on its allow list', () async {
    final prefs = await fakePrefs();
    expect(() => prefs.getString('nmae'), throwsArgumentError);
    expect(prefs.getString(nameKey), isNull);
  });

  test('The name repository has no name when none was saved', () async {
    final repository = PrefsNameRepository(await fakePrefs());
    expect(repository.load(), isNull);
  });

  test('The name repository loads the name that is in the store', () async {
    final repository = PrefsNameRepository(await fakePrefs({nameKey: 'Ali'}));
    expect(repository.load(), 'Ali');
  });

  // TODO 1
  test('The name repository saves the name under the key name', () async {
    final prefs = await fakePrefs();
    PrefsNameRepository(prefs).save('Fatima');
    expect(prefs.getString('name'), 'Fatima');
  });

  test('A saved name is still there after a restart', () async {
    PrefsNameRepository(await fakePrefs()).save('Fatima');
    // A restart: the store is opened again, and a new repository is made.
    final afterRestart = PrefsNameRepository(await restartPrefs());
    expect(afterRestart.load(), 'Fatima');
  });

  // TODO 4. The first two pass on the starter too, because its
  // `decodeEntries` gives an empty list for everything. A wrong TODO 4 can
  // break them.
  test('decodeEntries gives an empty list when nothing was saved', () {
    expect(decodeEntries(null), isEmpty);
  });

  test('decodeEntries gives an empty list for a saved empty list', () {
    expect(decodeEntries('[]'), isEmpty);
  });

  // TODO 4 (they also need TODO 2)
  test('decodeEntries reads the entries of the text, in their order', () {
    final entries = decodeEntries(_twoEntriesText);
    expect(titles(entries), ['Chai with Zain', 'Quiz went badly']);
    expect(entries.first.id, 1);
    expect(entries.last.date, DateTime(2026, 11, 18));
    expect(entries.last.mood, Mood.sad);
  });

  test(
    'decodeEntries skips an entry with a missing field, keeps the others',
    () {
      final entries = decodeEntries(_oneBrokenText);
      expect(titles(entries), ['Chai with Zain', 'Rain in Lahore']);
    },
  );

  // TODO 5. The first one passes on the starter too, because its
  // `encodeEntries` gives the text of an empty list for everything.
  test('encodeEntries gives the text of an empty list for no entries', () {
    expect(encodeEntries([]), '[]');
  });

  // TODO 5 (it also needs TODO 3)
  test('encodeEntries gives a JSON list with one map for each entry', () {
    final list = jsonDecode(encodeEntries([_chai, _quiz])) as List<dynamic>;
    expect(list.length, 2);
    final first = list.first as Map<String, dynamic>;
    expect(first['id'], 1);
    expect(first['title'], 'Chai with Zain');
    expect(first['date'], '2026-11-05T00:00:00.000');
    expect(first['mood'], 'happy');
  });

  // TODO 4 and TODO 5 (they also need TODO 2 and TODO 3). These three go
  // through the repository, so they also check the given `load` and `save`.
  test(
    'The repository saves all the entries as one text, under one key',
    () async {
      final prefs = await fakePrefs();
      PrefsEntryRepository(prefs).save([_chai, _quiz]);
      expect(prefs.keys, {'entries'});
      expect(titles(decodeEntries(prefs.getString('entries'))), [
        'Chai with Zain',
        'Quiz went badly',
      ]);
    },
  );

  test('A second save puts the new list in the place of the old one', () async {
    final prefs = await fakePrefs();
    final repository = PrefsEntryRepository(prefs);
    repository.save([_chai, _quiz]);
    repository.save([_quiz]);
    expect(prefs.keys, {'entries'});
    expect(titles(repository.load()), ['Quiz went badly']);
  });

  test('What one repository saved, a new one loads after a restart', () async {
    PrefsEntryRepository(await fakePrefs()).save([_chai, _quiz]);
    final afterRestart = PrefsEntryRepository(await restartPrefs());
    final entries = afterRestart.load();
    expect(titles(entries), ['Chai with Zain', 'Quiz went badly']);
    expect(entries.first.id, 1);
    expect(entries.first.body, 'Two cups each.');
    expect(entries.first.date, DateTime(2026, 11, 5));
    expect(entries.first.mood, Mood.happy);
  });
}
