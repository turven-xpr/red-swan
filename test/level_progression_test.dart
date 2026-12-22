// Verifies level-progression behaviour: studying vs passed level,
// monotonic gate advancement, and SharedPreferences persistence.

import 'package:flutter_test/flutter_test.dart';
import 'package:deutschy/src/core/config/onboarding_pref.dart';
import 'package:deutschy/src/features/study/data/level_progression.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('default state has no studying or passed level', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    final state = container.read(levelProgressionProvider);
    expect(state.studyingLevel, isNull);
    expect(state.passedLevel, isNull);
    container.dispose();
  });

  test('effectiveStudyingLevel falls back to onboarding start level', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    await container
        .read(onboardingPrefsProvider.notifier)
        .setShown(StartLevel.b1);
    // Give the async prefs load a tick to settle.
    await Future<void>.delayed(Duration.zero);
    expect(container.read(effectiveStudyingLevelProvider), 'B1');
    container.dispose();
  });

  test('recordGatePass sets passedLevel and advances studying level', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    await container
        .read(onboardingPrefsProvider.notifier)
        .setShown(StartLevel.a0);
    await Future<void>.delayed(Duration.zero);

    final result = container
        .read(levelProgressionProvider.notifier)
        .recordGatePass('Intro');

    expect(result.passedLevel, 'Intro');
    expect(result.studyingLevel, 'A1');
    expect(container.read(levelProgressionProvider).passedLevel, 'Intro');
    container.dispose();
  });

  test('passedLevel is monotonic — earlier gates never downgrade it', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    final notifier = container.read(levelProgressionProvider.notifier);

    notifier.recordGatePass('A2');
    final after = notifier.recordGatePass('A1');

    expect(after.passedLevel, 'A2');
    container.dispose();
  });

  test('studying level does not downgrade when passing a lower review gate', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    await container
        .read(onboardingPrefsProvider.notifier)
        .setShown(StartLevel.b1);
    await Future<void>.delayed(Duration.zero);

    final result = container
        .read(levelProgressionProvider.notifier)
        .recordGatePass('A2');

    expect(result.passedLevel, 'A2');
    expect(result.studyingLevel, 'B1');
    container.dispose();
  });

  test('progress persists across provider rebuilds', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    container
        .read(levelProgressionProvider.notifier)
        .recordGatePass('A1');

    // _persist is fire-and-forget — wait until the write lands before
    // simulating the restart.
    SharedPreferences? prefs;
    for (var i = 0; i < 100; i++) {
      prefs = await SharedPreferences.getInstance();
      if (prefs.getString('deutschy_passed_level_v1') == 'A1') break;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(prefs?.getString('deutschy_passed_level_v1'), 'A1');

    // Simulate an app restart: a fresh container reads the same prefs.
    // The notifier loads asynchronously, so poll until it settles.
    final container2 = ProviderContainer();
    LevelProgression restored = container2.read(levelProgressionProvider);
    for (var i = 0; i < 100 && restored.passedLevel == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      restored = container2.read(levelProgressionProvider);
    }
    expect(restored.passedLevel, 'A1');
    container.dispose();
    container2.dispose();
  });

  test('isPassed covers the passed level and all lower levels', () {
    const prog = LevelProgression(passedLevel: 'A2');
    expect(prog.isPassed('Intro'), isTrue);
    expect(prog.isPassed('A1'), isTrue);
    expect(prog.isPassed('A2'), isTrue);
    expect(prog.isPassed('B1'), isFalse);
  });

  test('cefrCodeForLevel maps Intro to A0', () {
    expect(cefrCodeForLevel('Intro'), 'A0');
    expect(cefrCodeForLevel('A2'), 'A2');
    expect(cefrCodeForLevel('b1'), 'B1');
  });
}
