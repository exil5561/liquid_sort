import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Loads the shader behind the 2.5D tubes.
abstract final class PremiumVisuals {
  static FragmentProgram? _program;
  static Future<FragmentProgram?>? _loading;

  /// Null until [load] succeeds; callers fall back to the classic tubes.
  static FragmentProgram? get program => _program;

  static Future<FragmentProgram?> load() => _loading ??= () async {
    try {
      return _program = await FragmentProgram.fromAsset(
        'shaders/liquid_tube.frag',
      );
    } catch (error) {
      debugPrint('2.5D tubes unavailable, using classic ones: $error');
      return null;
    }
  }();
}
