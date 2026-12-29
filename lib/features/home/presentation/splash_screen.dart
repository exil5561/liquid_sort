import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../../l10n/l10n_extensions.dart';
import '../../progress/data/progress_repository.dart';
import 'home_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  VideoPlayerController? _player;
  Timer? _timeout;
  bool _started = false;
  bool _staticLogo = false;
  bool _showVideo = false;
  bool _leaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final preferences = ref.read(progressRepositoryProvider);
    if (preferences.reducedAnimations ||
        MediaQuery.disableAnimationsOf(context)) {
      _staticLogo = true;
      _timeout = Timer(const Duration(milliseconds: 650), _openHome);
      return;
    }
    // Never block startup if native decoding stalls.
    _timeout = Timer(const Duration(seconds: 5), _openHome);
    unawaited(_playIntro(sound: preferences.soundEnabled && !kIsWeb));
  }

  Future<void> _playIntro({required bool sound}) async {
    try {
      final player = VideoPlayerController.asset(
        'assets/video/intro.mp4',
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      _player = player;
      await player.initialize();
      if (!mounted || _leaving) return;
      await player.setVolume(sound ? 1 : 0);
      if (!mounted || _leaving) return;
      player.addListener(_onPlayback);
      await player.play();
    } catch (error) {
      debugPrint('Intro unavailable: $error');
      _fallback();
    }
  }

  void _onPlayback() {
    if (!mounted || _leaving || _staticLogo) return;
    final value = _player!.value;
    if (value.hasError) {
      _fallback();
    } else if (value.isCompleted) {
      _openHome();
    } else if (!_showVideo && value.position > Duration.zero) {
      // Keep the matching poster up until the decoder has produced a frame.
      setState(() => _showVideo = true);
    }
  }

  void _fallback() {
    if (!mounted || _leaving || _staticLogo) return;
    setState(() => _staticLogo = true);
    _timeout?.cancel();
    _timeout = Timer(const Duration(milliseconds: 650), _openHome);
  }

  void _openHome() {
    if (!mounted || _leaving) return;
    _leaving = true;
    _timeout?.cancel();
    final player = _player;
    if (player != null && player.value.isPlaying) {
      unawaited(player.pause());
    }
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: _staticLogo
            ? Duration.zero
            : const Duration(milliseconds: 240),
      ),
    );
  }

  @override
  void dispose() {
    _timeout?.cancel();
    _player?.removeListener(_onPlayback);
    unawaited(_player?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const sky = Color(0xFF020431);
    return Scaffold(
      backgroundColor: sky,
      body: Semantics(
        label: context.l10n.brandName,
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _openHome,
          child: Center(
            // Keep both outer glass rims visible on tall screens.
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (!_staticLogo && _showVideo)
                    VideoPlayer(_player!)
                  else
                    Image.asset(
                      _staticLogo
                          ? 'assets/video/intro-end.webp'
                          : 'assets/video/intro.webp',
                      fit: BoxFit.fill,
                      excludeFromSemantics: true,
                      gaplessPlayback: true,
                    ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          sky,
                          Color(0x00020431),
                          Color(0x00020431),
                          sky,
                        ],
                        stops: [0, .055, .945, 1],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
