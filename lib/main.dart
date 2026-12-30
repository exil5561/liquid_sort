import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/l10n/locale_controller.dart';
import 'features/progress/data/progress_repository.dart';

Future<SharedPreferences?> loadPreferences({
  Future<SharedPreferences> Function() open = SharedPreferences.getInstance,
}) async {
  try {
    return await open().timeout(const Duration(seconds: 3));
  } catch (error) {
    debugPrint('Temporary session: ${error.runtimeType}');
    return null;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await loadPreferences();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Nunito',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        progressRepositoryProvider.overrideWithValue(
          SharedPreferencesProgressRepository(preferences),
        ),
      ],
      child: const LiquidSortApp(),
    ),
  );
}
