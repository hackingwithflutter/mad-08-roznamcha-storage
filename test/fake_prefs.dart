import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:roznamcha/data/prefs.dart';

/// A key-value store for the tests. It keeps its values in a map in memory,
/// so no test touches a phone's storage. It starts with [saved] in it, as if
/// an earlier run of the app had saved those values.
///
/// It is opened with the app's own `openPrefs`, so the tests get the same
/// kind of object as `main` does, with the same allow list.
Future<SharedPreferencesWithCache> fakePrefs([
  Map<String, Object> saved = const {},
]) {
  // The package asks this `instance` where to save. A test puts one here
  // that only has a map.
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData({...saved});
  return openPrefs();
}

/// Opens the store again, as a restart of the app does: a new object, which
/// reads the saved values again. Call it after `fakePrefs`.
Future<SharedPreferencesWithCache> restartPrefs() {
  return openPrefs();
}
