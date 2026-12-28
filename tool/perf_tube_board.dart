// Frame-time comparison of the classic and 2.5D boards on a real device:
//
//   flutter build apk --profile -t tool/perf_tube_board.dart
//   adb logcat -s flutter | grep PERF
//
// Pours run back to back, which is heavier than real play.
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:liquid_sort/core/widgets/cosmic_backdrop.dart';
import 'package:liquid_sort/features/game/domain/game_state.dart';
import 'package:liquid_sort/features/game/domain/game_status.dart';
import 'package:liquid_sort/features/game/domain/liquid_color_id.dart';
import 'package:liquid_sort/features/game/domain/pour_result.dart';
import 'package:liquid_sort/features/game/domain/pour_rules.dart';
import 'package:liquid_sort/features/game/domain/tube_model.dart';
import 'package:liquid_sort/features/game/presentation/premium/premium_visuals.dart';
import 'package:liquid_sort/features/game/presentation/widgets/tube_board.dart';
import 'package:liquid_sort/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PremiumVisuals.load();
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const _Bench(),
    ),
  );
}

typedef _Case = ({String name, bool premium, int filled});

class _Bench extends StatefulWidget {
  const _Bench();
  @override
  State<_Bench> createState() => _BenchState();
}

class _BenchState extends State<_Bench> with TickerProviderStateMixin {
  static const _cases = <_Case>[
    (name: 'classic-14', premium: false, filled: 12),
    (name: 'premium-14', premium: true, filled: 12),
    (name: 'premium-6', premium: true, filled: 4),
    // Heater, portals, ice, lock, bomb and halos on one crowded board.
    (name: 'special-14', premium: true, filled: 12),
  ];
  static const _warmUp = Duration(seconds: 2);
  static const _measure = Duration(seconds: 9);

  late final _pour = AnimationController(vsync: this);
  late final _idle = AnimationController(vsync: this);
  late final _ambient = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat();
  final _timings = <FrameTiming>[];
  final _random = math.Random(5);
  var _recording = false;
  var _interrupted = false;
  late final AppLifecycleListener _lifecycle;
  _Case _case = _cases.first;
  late GameState _game = _board(_case.filled);
  PourResult? _pending;
  var _status = 'Olcum suruyor...';

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback((timings) {
      if (_recording) _timings.addAll(timings);
    });
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        if (state != AppLifecycleState.resumed) _interrupted = true;
      },
    );
    _run();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _pour.dispose();
    _idle.dispose();
    _ambient.dispose();
    super.dispose();
  }

  bool get _special => _case.name.startsWith('special');

  GameState _board(int filled) {
    final units = [
      for (var i = 0; i < filled; i++)
        ...List.filled(4, LiquidColorId.values[i % 10]),
    ]..shuffle(_random);
    return _state([
      for (var i = 0; i < filled; i++)
        TubeModel(id: 't$i', liquids: units.sublist(i * 4, i * 4 + 4)),
      TubeModel(id: 'e1', liquids: const []),
      TubeModel(id: 'e2', liquids: const []),
    ]);
  }

  GameState _state(List<TubeModel> tubes) => GameState(
    currentLevel: 1,
    tubes: tubes,
    moveCount: 0,
    parMoves: 9,
    history: const [],
    status: GameStatus.playing,
  );

  PourResult? _nextPour() {
    final options = <PourResult>[];
    for (final a in _game.tubes) {
      for (final b in _game.tubes) {
        final result = const PourRules().executePour(
          tubes: _game.tubes,
          sourceTubeId: a.id,
          destinationTubeId: b.id,
          currentMoveCount: 0,
        );
        if (result.isSuccess) options.add(result);
      }
    }
    return options.isEmpty ? null : options[_random.nextInt(options.length)];
  }

  Future<void> _run() async {
    final report = <String>[];
    for (final next in _cases) {
      setState(() {
        _case = next;
        _pending = null;
        _game = _board(next.filled);
      });
      final clock = Stopwatch()..start();
      while (clock.elapsed < _warmUp + _measure) {
        if (!_recording && clock.elapsed >= _warmUp) {
          _timings.clear();
          _recording = true;
        }
        final result = _nextPour();
        if (result == null) {
          setState(() => _game = _board(next.filled));
          continue;
        }
        _pour.duration = Duration(milliseconds: next.premium ? 1000 : 650);
        setState(() => _pending = result);
        await _pour.forward(from: 0);
        if (!mounted) return;
        setState(() {
          _pending = null;
          _game = _state(result.tubes);
        });
      }
      _recording = false;
      // Timings arrive in batches of up to a second.
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      report.add(_summary(next.name));
      // Another app in front starves this one, so its numbers mean nothing.
      final valid = !_interrupted;
      debugPrint('PERF ${valid ? '' : 'INVALID '}${report.last}');
    }
    debugPrint('PERF done');
    setState(() => _status = report.join('\n'));
  }

  String _summary(String name) {
    final budget = 1000 / View.of(context).display.refreshRate;
    String part(Duration Function(FrameTiming) of) {
      final ms = [for (final t in _timings) of(t).inMicroseconds / 1000]
        ..sort();
      String at(double q) =>
          ms[((ms.length - 1) * q).round()].toStringAsFixed(1);
      final late = ms.where((v) => v > budget).length * 100 / ms.length;
      return 'p50 ${at(.5)} p90 ${at(.9)} p99 ${at(.99)} '
          'over ${late.toStringAsFixed(1)}%';
    }

    final span =
        (_timings.last.timestampInMicroseconds(FramePhase.vsyncStart) -
            _timings.first.timestampInMicroseconds(FramePhase.vsyncStart)) /
        1e6;
    return '$name fps ${((_timings.length - 1) / span).toStringAsFixed(0)} '
        '(budget ${budget.toStringAsFixed(1)}ms) '
        '| ui ${part((t) => t.buildDuration)} '
        '| raster ${part((t) => t.rasterDuration)}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CosmicBackdrop(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text('${_case.name}\n$_status'),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: TubeBoard(
                gameState: _game,
                animation: _pour,
                shakeAnimation: _idle,
                celebrationAnimation: _idle,
                ambientAnimation: _ambient,
                celebratingTubeId: null,
                frozenTubeIds: _special ? const {'t0'} : const {},
                lockedTubeId: _special ? 't1' : null,
                hiddenTubeId: _special ? 't2' : null,
                portalTubeA: _special ? 't3' : null,
                portalTubeB: _special ? 't4' : null,
                bombTubeId: _special ? 't5' : null,
                bombRemaining: _special ? 3 : null,
                heatedTubeId: _special ? 'e1' : null,
                valveTubeId: _special ? 'e2' : null,
                pendingPour: _pending,
                premium: _case.premium,
                onTubeTap: (_) {},
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
