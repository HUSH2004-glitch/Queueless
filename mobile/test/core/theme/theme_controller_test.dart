import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/theme/theme_controller.dart';
import 'package:mobile/core/theme/tokens.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('theme mode persists across simulated app restarts', () async {
    final container1 = ProviderContainer();
    addTearDown(container1.dispose);

    expect(
      await container1.read(themeControllerProvider.future),
      AppThemeMode.system,
    );

    await container1
        .read(themeControllerProvider.notifier)
        .setMode(AppThemeMode.dark);
    expect(
      container1.read(themeControllerProvider).asData?.value,
      AppThemeMode.dark,
    );
    container1.dispose();

    // Simulate a fresh app launch with a new ProviderContainer.
    final container2 = ProviderContainer();
    addTearDown(container2.dispose);
    expect(
      await container2.read(themeControllerProvider.future),
      AppThemeMode.dark,
    );

    await container2
        .read(themeControllerProvider.notifier)
        .setMode(AppThemeMode.minimal);
    container2.dispose();

    final container3 = ProviderContainer();
    addTearDown(container3.dispose);
    expect(
      await container3.read(themeControllerProvider.future),
      AppThemeMode.minimal,
    );
  });

  test('toggleLightDark flips light and dark and persists', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(themeControllerProvider.future);
    await container
        .read(themeControllerProvider.notifier)
        .toggleLightDark(Brightness.light);
    expect(
      container.read(themeControllerProvider).asData?.value,
      AppThemeMode.dark,
    );

    await container
        .read(themeControllerProvider.notifier)
        .toggleLightDark(Brightness.dark);
    expect(
      container.read(themeControllerProvider).asData?.value,
      AppThemeMode.light,
    );

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(themeModeStorageKey), 'light');
  });
}
