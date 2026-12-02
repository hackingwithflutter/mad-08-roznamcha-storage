import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'entry.dart';
import 'entry_repository.dart';
import 'name_repository.dart';

// Everything the app saves on the phone goes through this file. It is the
// only file in `lib/data` that knows the package `shared_preferences`. The
// package gives the app a key-value store: a small table in the phone's
// storage, in which each value is saved under a key, as in a Map. What is
// in it is still there after the app closes.

/// The key under which the app saves the user's name.
const nameKey = 'name';

/// The key under which the app saves all the entries, as one JSON text.
const entriesKey = 'entries';

/// Opens the phone's key-value store, and reads what this app saved in it.
///
/// Reading from the phone's storage takes time, so this function returns a
/// Future (week 6). `main` awaits it once, before the first screen. The
/// object it gives keeps a copy of every value in memory: after this one
/// wait, `getString` answers at once.
Future<SharedPreferencesWithCache> openPrefs() {
  return SharedPreferencesWithCache.create(
    // The allow list names the keys this app uses. A call with any other
    // key throws an error, so a typing mistake in a key can't hide.
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: {nameKey, entriesKey},
    ),
  );
}

/// A repository that saves the name on the phone.
class PrefsNameRepository implements NameRepository {
  PrefsNameRepository(this._prefs);

  // The key-value store. This class doesn't open it: it is given it through
  // its constructor (week 7: dependency injection). So `main` passes the
  // phone's store, and a test passes one that keeps its values in memory.
  final SharedPreferencesWithCache _prefs;

  @override
  String? load() {
    // A name is one String, and the store keeps Strings as they are.
    // `getString` gives the String under the key, or null when nothing was
    // ever saved under it. That is what `load` promises too.
    return _prefs.getString(nameKey);
  }

  @override
  void save(String name) {
    // TODO 1: Save the name. Write it under the same key that `load` reads:
    // call `_prefs.setString(nameKey, name)`. `setString` returns a Future,
    // because the write to the phone's storage ends a moment later. Don't
    // wait for it: the store's copy in memory has the new value at once, and
    // that is the copy `getString` reads.
  }
}

/// A repository that saves the entries on the phone, as one JSON text under
/// one key.
///
/// The store can't keep an `Entry`, or a list of them: it keeps Strings and
/// a few other simple types. So `save` turns the whole list into one text
/// first, and `load` turns that text back into a list. The two functions
/// under this class do that work.
class PrefsEntryRepository implements EntryRepository {
  PrefsEntryRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  @override
  List<Entry> load() {
    // The text under the key, or null when nothing was ever saved there.
    final text = _prefs.getString(entriesKey);
    return decodeEntries(text);
  }

  @override
  void save(List<Entry> entries) {
    // One `setString` for the whole list. The new text takes the place of
    // the old one, so the store always has the newest list, and only that.
    _prefs.setString(entriesKey, encodeEntries(entries));
  }
}

/// Turns the saved text back into the entries: the "load" half.
///
/// [text] is what the store has under `entriesKey`: a JSON list with one
/// map for each entry, or null when nothing was ever saved.
List<Entry> decodeEntries(String? text) {
  // TODO 4: Make the list of entries from the text.
  //   1. When `text` is null, nothing was ever saved: return an empty list.
  //   2. Turn the text into a list with `jsonDecode(text)`, and tell Dart
  //      what it is with `as List<dynamic>`.
  //   3. Make an empty `<Entry>[]`. For each item of the decoded list, add
  //      `Entry.fromJson(item as Map<String, dynamic>)` to it.
  //   4. One item may be broken: a field is missing, or has the wrong type.
  //      Then `fromJson` throws. Put the line that adds in `try` and
  //      `catch`, so a broken item is skipped and the others are kept.
  //   5. Return your list. Replace the `return` line below.
  return [];
}

/// Turns the entries into one JSON text: the "save" half.
String encodeEntries(List<Entry> entries) {
  // TODO 5: Make one text from all the entries.
  //   1. Make a list with `entry.toJson()` for each entry of `entries`: a
  //      list of maps.
  //   2. Turn that list into text with `jsonEncode`, and return the text.
  // Replace the `return` line below: it always gives the text of an empty
  // list, `[]`.
  return jsonEncode([]);
}
