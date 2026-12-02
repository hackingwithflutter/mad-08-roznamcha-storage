import 'package:material_ui/material_ui.dart';

import '../data/name_repository.dart';
import '../data/weather.dart';
import '../logic/entries_notifier.dart';
import 'screens/home_screen.dart';
import 'screens/name_form_screen.dart';
import 'screens/welcome_screen.dart';

/// The flow from the welcome screen to the home screen.
///
/// In step 2 this widget remembered two things: whether the user tapped
/// "Get started", and their name. Step 3 handed the first one to the
/// Navigator: the name form is a screen pushed on top of the welcome screen,
/// so the phone's back button closes it. This widget still remembers the
/// name, and its `build` still returns the screen that fits it.
///
/// Step 6 changes where the name comes from. This widget is given a
/// repository for the name. It asks the repository once, when it starts: if
/// a name was saved on an earlier run, the welcome screen is skipped. And it
/// gives the repository every name the user types.
///
/// The function that loads the weather and the notifier that holds the
/// entries still pass through here, on their way to the home screen. This
/// widget uses neither. It only hands them on.
class AppFlow extends StatefulWidget {
  const AppFlow({
    super.key,
    required this.nameRepository,
    required this.notifier,
    required this.loadWeather,
  });

  /// The place where the user's name is kept.
  final NameRepository nameRepository;

  /// The object that holds the entries, for the home screen.
  final EntriesNotifier notifier;

  /// The function that loads the weather, for the home screen.
  final WeatherLoader loadWeather;

  @override
  State<AppFlow> createState() => _AppFlowState();
}

class _AppFlowState extends State<AppFlow> {
  // The state: the user's name, or null while the app doesn't know it.
  String? _name;

  @override
  void initState() {
    super.initState();
    // `initState` runs once, when this State is made (week 4). Ask the
    // repository for the name here. When it has one, `_name` is not null,
    // and the first `build` already returns the home screen.
    _name = widget.nameRepository.load();
  }

  /// Opens the name form on top of the welcome screen.
  void _openNameForm() {
    // Navigator.push puts a new route (a screen) on top of the stack.
    // MaterialPageRoute builds the screen and slides it in. `<void>` says
    // the screen gives nothing back when it closes.
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => NameFormScreen(onSubmit: _saveName),
      ),
    );
  }

  /// Runs when the name form reports a valid name.
  void _saveName(String value) {
    // Navigator.pop takes the top route, the name form, off the stack.
    Navigator.pop(context);
    // Give the repository the name to keep, so the next start finds it.
    widget.nameRepository.save(value);
    // setState makes build run again, so the screen under the form is now
    // the home screen.
    setState(() {
      _name = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Copy the field into a local variable, so Dart can promote it from
    // `String?` to `String` inside the `if` (week 2: promotion works for
    // local variables, not for fields).
    final name = _name;
    if (name != null) {
      return HomeScreen(
        name: name,
        notifier: widget.notifier,
        loadWeather: widget.loadWeather,
      );
    }
    return WelcomeScreen(onGetStarted: _openNameForm);
  }
}
