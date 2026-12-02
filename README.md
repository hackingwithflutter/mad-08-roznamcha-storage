# Roznamcha: week 8 starter (step 6)

This is Roznamcha, the course app of Mobile Application Development. You build it one step a week from week 3 to week 15, in this repo. This week is step 6: the app saves your name and your entries on the phone, so they are still there after the app closes. On its second start the app skips the welcome screen.

This project needs Flutter 3.50.0 or newer.

## Get this week's files

Choose one of the two paths. The handout explains both, step by step.

**Continue.** You already have a `roznamcha` repo, and its week 7 tests pass. Commit your work first. Then open a terminal in your repo's folder and run these commands, one at a time:

```bash
git remote add week8 https://github.com/hackingwithflutter/mad-08-roznamcha-storage.git
git fetch week8
git checkout week8/main -- .
```

No file moved this week, so there are three commands again, as in weeks 4 to 6. Files that only you have stay: `screenshot.png`, your `AI_LOG.md`, and your own test from week 6, `test/my_weather_test.dart`.

**Restart.** You have no working `roznamcha` repo. Make a new `roznamcha` repo from this template, as the handout says.

## How to run

1. Connect your Android phone to your laptop with a USB cable. USB debugging must be on.
2. Open a terminal in this folder and run these two commands:

   ```bash
   flutter pub get
   flutter run
   ```

There is one new package this week, `shared_preferences`. It is already in `pubspec.yaml`, and `flutter pub get` downloads it. The package has a part that is written for Android, so the first `flutter run` of this week takes longer than usual.

The untouched starter goes from the welcome screen to the name form to the home screen. The home screen shows an empty diary: `No entries yet. Tap + to write one.` You can write entries, and the list shows them. But stop the app and start it again: it has forgotten your name and your entries. The TODOs fix that.

## Where the code is

```text
lib/
  main.dart     opens the phone's store, makes the objects the whole app shares, and starts the app
  data/         what an entry is, and where the name, the entries and the weather are kept
  logic/        the notifier that holds the entries; searching and sorting
  ui/           the screens and the widgets
```

Two files in `lib/data` are new this week: `name_repository.dart` and `prefs.dart`. Everything the app saves on the phone goes through `prefs.dart`. The rule of the layers is week 7's: a file in `ui` may import from `logic` and `data`, a file in `logic` may import from `data`, and a file in `data` imports from neither. `test/layers_test.dart` checks this.

## Your tasks

Read these files first, in this order; the comments explain the given code: `lib/main.dart`, `lib/ui/app_flow.dart`, `lib/data/name_repository.dart`, `lib/data/prefs.dart` and `lib/data/entry.dart`. Then read `test/fake_prefs.dart` and `test/my_storage_test.dart`. Then do TODO 1 in `prefs.dart`, TODO 2 and TODO 3 in `entry.dart`, TODO 4 and TODO 5 in `prefs.dart`, and TODO 6 in `test/my_storage_test.dart`. The handout explains each.

## Tests

Run the tests with this command:

```bash
flutter test
```

There are 139 tests in nineteen files. On the untouched starter, 120 pass and 19 fail. The 120 that pass check given code, the screens of weeks 3 to 7 among it. The failing tests are expected. No test uses the internet, and no test saves anything on a phone or a laptop: the tests get a store that keeps its values in memory. GitHub Actions runs the same tests on every push, so it shows a red cross until you finish. When TODO 1 to TODO 5 are done, the last line says `+139: All tests passed!`. TODO 6 adds two tests of your own, so your last line then says `+141`. If you kept your own test file from week 6, your numbers are higher by the number of tests in it.

## Start again with nothing saved

From this week the app remembers, also from one `flutter run` to the next. To see a first start again, delete what the app saved. On your phone, press and hold the Roznamcha icon, then tap **App info**, **Storage**, **Clear storage**. The words differ a little from phone to phone.

## My screenshot

![The home screen with my name and entries I wrote, after I closed the app and opened it again](screenshot.png)

Replace this picture with your own. Write two entries of your own on your phone, close the app, open it again, take a screenshot of the home screen, name it `screenshot.png`, and put it in the top folder of this repository, next to this README.

## AI log

You keep a log of how you used AI in the file `AI_LOG.md`, next to this README (AI Level 2). This template has no `AI_LOG.md`, so that it can't replace yours. On the continue path, your log stays. The handout gives the heading to add for week 8, and the text of the whole file if you start a new one.

## Thanks

The weather comes from Open-Meteo (https://open-meteo.com/), which is free for apps like this one and needs no key. The app names it next to the temperature, as its licence asks.

## Next weeks

Keep this repo. Each handout tells you how to add that week's starter files to it.
