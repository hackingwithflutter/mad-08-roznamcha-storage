import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/name_repository.dart';
import 'data/prefs.dart';
import 'data/weather.dart';
import 'data/weather_api.dart';
import 'logic/entries_notifier.dart';
import 'ui/app_flow.dart';

// `main` is `async` from step 6: it must wait for the phone's key-value
// store before the first screen can be built.
Future<void> main() async {
  // A plugin is a package with a part written for Android. Flutter talks to
  // that part through its binding. `runApp` sets the binding up, but this
  // `main` needs a plugin before `runApp`, so it asks for the binding first.
  WidgetsFlutterBinding.ensureInitialized();
  // Open the store, and wait until everything this app saved has been read
  // into memory. The app waits here once, for a moment, at every start.
  final prefs = await openPrefs();
  // One Dio for the whole app. It knows the weather service's address and
  // how long to wait for a response.
  final dio = createWeatherDio();
  runApp(
    makeApp(
      prefs: prefs,
      // The app gets a function that loads the weather. This one asks the
      // internet; the tests pass one that doesn't.
      loadWeather: () => fetchCurrentWeather(dio),
    ),
  );
}

/// Makes the objects the whole app shares, and the app that uses them.
///
/// This is the one place that makes them. Each is made once, here, and
/// handed down through the constructors. No screen makes its own. It is a
/// function of its own, apart from `main`, so that a test can call it twice
/// with the same store: that is a restart of the app, in a test.
RoznamchaApp makeApp({
  required SharedPreferencesWithCache prefs,
  required WeatherLoader loadWeather,
}) {
  // Two repositories: the places where the name and the entries are kept.
  // In step 5 the second line said `InMemoryEntryRepository()`. To keep the
  // entries somewhere else, these are the only lines that change.
  final nameRepository = PrefsNameRepository(prefs);
  final repository = PrefsEntryRepository(prefs);
  // One notifier: every screen gets this same object, so every screen sees
  // the same entries. It lives as long as the app, so nobody disposes it.
  final notifier = EntriesNotifier(repository);
  return RoznamchaApp(
    nameRepository: nameRepository,
    notifier: notifier,
    loadWeather: loadWeather,
  );
}

/// The root widget. `MaterialApp` gives every screen below it the theme.
class RoznamchaApp extends StatelessWidget {
  const RoznamchaApp({
    super.key,
    required this.nameRepository,
    required this.notifier,
    required this.loadWeather,
  });

  /// The place where the user's name is kept. It goes down to `AppFlow`,
  /// which asks it for the name when the app starts.
  final NameRepository nameRepository;

  /// The object that holds the entries. It goes down to the screens through
  /// the constructors, as the weather loader does.
  final EntriesNotifier notifier;

  /// The function that loads the weather. It goes down to the home screen
  /// through the constructors: data down, as in week 4.
  final WeatherLoader loadWeather;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Roznamcha',
      // The design's seed colour. Every colour in the app is made from it.
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
      ),
      // AppFlow shows the welcome screen until it knows the user's name, then
      // the home screen.
      home: AppFlow(
        nameRepository: nameRepository,
        notifier: notifier,
        loadWeather: loadWeather,
      ),
    );
  }
}
