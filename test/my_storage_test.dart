import 'package:flutter_test/flutter_test.dart';

import 'package:roznamcha/data/entry.dart';
import 'package:roznamcha/data/prefs.dart';

// This test file is yours: TODO 6 asks you to add two tests to it. The first
// test is an example of the shape. It passes when TODO 2 to TODO 5 are done.

void main() {
  test('Example: one entry goes to text and comes back', () {
    // 1. The test data: what the code is given.
    final entries = [
      Entry(
        id: 1,
        title: 'Chai with Zain',
        body: 'Two cups each.',
        date: DateTime(2026, 11, 5),
        mood: Mood.happy,
      ),
    ];
    // 2. Run the code: the save half, and then the load half.
    final text = encodeEntries(entries);
    final loaded = decodeEntries(text);
    // 3. Check: expect(what you got, what you should get).
    expect(loaded.length, 1);
    expect(loaded.single.title, 'Chai with Zain');
  });

  // TODO 6: Add two tests of your own under this comment, with the same
  // three parts. Each one starts from test data that you choose because it
  // might break the code: a kind of data the example above doesn't have.
  // The handout lists kinds to choose from. For a test of `decodeEntries`
  // alone, the test data is a JSON text that you write yourself, between
  // three quote marks, as the texts at the top of prefs_test.dart are. Say
  // in each test's name what its test data is.
}
