import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:roznamcha/data/entry.dart';
import 'package:roznamcha/data/prefs.dart';
import 'package:roznamcha/logic/entries_notifier.dart';
import 'package:roznamcha/main.dart';
import 'package:roznamcha/ui/screens/home_screen.dart';
import 'package:roznamcha/ui/screens/welcome_screen.dart';
import 'package:roznamcha/ui/widgets/entry_card.dart';

import 'fake_prefs.dart';
import 'fake_weather.dart';
import 'phone.dart';

// A restart, in a test: everything the app holds in memory is made again
// (the store object, the repositories, the notifier, the screens), and only
// what was saved in the store is the same.

/// The titles of [entries], in order.
List<String> titles(List<Entry> entries) {
  return [for (final entry in entries) entry.title];
}

void main() {
  // This test passes before and after the TODOs: on the first start nothing
  // is saved, and the starter loads nothing.
  testWidgets('On the first start the app shows the welcome screen', (
    tester,
  ) async {
    final prefs = await fakePrefs();
    await pumpOnPhone(tester, makeApp(prefs: prefs, loadWeather: fakeWeather));
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  // TODO 1
  testWidgets('After a restart the app skips the welcome screen', (
    tester,
  ) async {
    // The first run: the user types a name.
    await pumpOnPhone(
      tester,
      makeApp(prefs: await fakePrefs(), loadWeather: fakeWeather),
    );
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Ali');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Hi, Ali'), findsOneWidget);
    // The app closes: nothing of it stays on the screen.
    await tester.pumpWidget(const SizedBox());
    // The second run.
    await pumpOnPhone(
      tester,
      makeApp(prefs: await restartPrefs(), loadWeather: fakeWeather),
    );
    await tester.pump();
    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.text('Hi, Ali'), findsOneWidget);
  });

  // TODO 4 and TODO 5 (they also need TODO 2 and TODO 3)
  test('Added, changed and deleted entries are as you left them', () async {
    // The first run: three entries, then one changed and one deleted.
    final first = EntriesNotifier(PrefsEntryRepository(await fakePrefs()));
    first.add(title: 'Chai with Zain', body: 'Two cups.', mood: Mood.happy);
    first.add(title: 'Quiz went badly', body: '', mood: Mood.sad);
    first.add(title: 'Rain in Lahore', body: '', mood: Mood.okay);
    final rain = first.entryById(3)!;
    first.update(
      Entry(
        id: rain.id,
        title: 'Rain at last',
        body: 'It rained all evening.',
        date: rain.date,
        mood: Mood.happy,
      ),
    );
    first.delete(2);
    // The second run: a new store object, repository and notifier.
    final second = EntriesNotifier(PrefsEntryRepository(await restartPrefs()));
    expect(titles(second.entries), ['Chai with Zain', 'Rain at last']);
    final kept = second.entryById(3)!;
    expect(kept.body, 'It rained all evening.');
    expect(kept.mood, Mood.happy);
    expect(kept.date, rain.date);
  });

  test('After a restart a new entry gets an id that no entry has', () async {
    final first = EntriesNotifier(PrefsEntryRepository(await fakePrefs()));
    first.add(title: 'Chai with Zain', body: '', mood: Mood.happy);
    first.add(title: 'Quiz went badly', body: '', mood: Mood.sad);
    final second = EntriesNotifier(PrefsEntryRepository(await restartPrefs()));
    second.add(title: 'Rain in Lahore', body: '', mood: Mood.okay);
    expect([for (final entry in second.entries) entry.id], [1, 2, 3]);
  });

  test(
    'A diary that was emptied is empty after a restart, and works',
    () async {
      final first = EntriesNotifier(PrefsEntryRepository(await fakePrefs()));
      first.add(title: 'Chai with Zain', body: '', mood: Mood.happy);
      first.delete(1);
      final second = EntriesNotifier(
        PrefsEntryRepository(await restartPrefs()),
      );
      expect(second.entries, isEmpty);
      second.add(title: 'A new start', body: '', mood: Mood.okay);
      expect(second.entries.single.id, 1);
    },
  );

  // TODO 1, TODO 4 and TODO 5 (it also needs TODO 2 and TODO 3)
  testWidgets(
    'An entry written before a restart is on the home screen after it',
    (tester) async {
      // The first run: a name, and then one entry through the form screen.
      await pumpOnPhone(
        tester,
        makeApp(prefs: await fakePrefs(), loadWeather: fakeWeather),
      );
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Ali');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('No entries yet. Tap + to write one.'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Eid shopping');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Eid shopping'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      // The second run.
      await pumpOnPhone(
        tester,
        makeApp(prefs: await restartPrefs(), loadWeather: fakeWeather),
      );
      await tester.pump();
      expect(find.text('Hi, Ali'), findsOneWidget);
      expect(find.text('Eid shopping'), findsOneWidget);
      expect(find.byType(EntryCard), findsOneWidget);
    },
  );
}
