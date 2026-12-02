import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:roznamcha/data/name_repository.dart';
import 'package:roznamcha/main.dart';
import 'package:roznamcha/ui/screens/home_screen.dart';
import 'package:roznamcha/ui/screens/name_form_screen.dart';
import 'package:roznamcha/ui/screens/welcome_screen.dart';

import 'fake_repository.dart';
import 'fake_weather.dart';
import 'phone.dart';

void main() {
  // Week 4's three tests, and one from week 5. The name form is a route on
  // the Navigator, so each test waits for the screen's animation to finish
  // with pumpAndSettle. The app gets `fakeWeather`, so no test asks the
  // internet, and a repository that has no name yet, so each test starts on
  // the welcome screen.
  testWidgets('Tapping Get started opens the name form', (tester) async {
    await pumpOnPhone(
      tester,
      RoznamchaApp(
        nameRepository: InMemoryNameRepository(),
        notifier: fakeNotifier(),
        loadWeather: fakeWeather,
      ),
    );
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.byType(NameFormScreen), findsOneWidget);
    expect(find.byType(WelcomeScreen), findsNothing);
  });

  testWidgets(
    'Submitting an empty name shows the error and stays on the form',
    (tester) async {
      await pumpOnPhone(
        tester,
        RoznamchaApp(
          nameRepository: InMemoryNameRepository(),
          notifier: fakeNotifier(),
          loadWeather: fakeWeather,
        ),
      );
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your name.'), findsOneWidget);
      expect(find.byType(NameFormScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    },
  );

  testWidgets('Submitting a name opens the home screen with the greeting', (
    tester,
  ) async {
    await pumpOnPhone(
      tester,
      RoznamchaApp(
        nameRepository: InMemoryNameRepository(),
        notifier: fakeNotifier(),
        loadWeather: fakeWeather,
      ),
    );
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Ali');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Hi, Ali'), findsOneWidget);
    expect(find.byType(NameFormScreen), findsNothing);
  });

  // Week 5: the form is on the Navigator's stack, so back closes it.
  testWidgets(
    'The back button on the name form returns to the welcome screen',
    (tester) async {
      await pumpOnPhone(
        tester,
        RoznamchaApp(
          nameRepository: InMemoryNameRepository(),
          notifier: fakeNotifier(),
          loadWeather: fakeWeather,
        ),
      );
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      // The same as the phone's back button or back gesture.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(NameFormScreen), findsNothing);
    },
  );

  // New in week 8. These three pass before and after the TODOs: the flow is
  // given code, and these tests give it a repository that keeps the name in
  // memory.
  testWidgets('With a saved name the app opens on the home screen', (
    tester,
  ) async {
    await pumpOnPhone(
      tester,
      RoznamchaApp(
        nameRepository: InMemoryNameRepository('Fatima'),
        notifier: fakeNotifier(),
        loadWeather: fakeWeather,
      ),
    );
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Hi, Fatima'), findsOneWidget);
    expect(find.byType(WelcomeScreen), findsNothing);
  });

  testWidgets('The name the user types is given to the repository', (
    tester,
  ) async {
    final nameRepository = InMemoryNameRepository();
    await pumpOnPhone(
      tester,
      RoznamchaApp(
        nameRepository: nameRepository,
        notifier: fakeNotifier(),
        loadWeather: fakeWeather,
      ),
    );
    expect(nameRepository.load(), isNull);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Ali');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(nameRepository.load(), 'Ali');
  });

  test('The in-memory name repository keeps the last name it was given', () {
    final nameRepository = InMemoryNameRepository();
    expect(nameRepository, isA<NameRepository>());
    nameRepository.save('Ali');
    nameRepository.save('Fatima');
    expect(nameRepository.load(), 'Fatima');
  });
}
