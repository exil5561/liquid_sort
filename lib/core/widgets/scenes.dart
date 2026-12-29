import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n_extensions.dart';
import '../audio/audio_service.dart';
import '../l10n/locale_controller.dart';
import 'glass_panel.dart';

enum Sky {
  galaxy(
    Icons.auto_awesome_rounded,
    Color(0xFF5030A9),
    Color(0xFF114FB3),
    Color(0xFF100D34),
  ),
  ocean(
    Icons.waves_rounded,
    Color(0xFF007885),
    Color(0xFF04BAC0),
    Color(0xFF031F3B),
  ),
  sunset(
    Icons.wb_twilight_rounded,
    Color(0xFFCC457B),
    Color(0xFFF49152),
    Color(0xFF2F123F),
  );

  const Sky(this.icon, this.top, this.glow, this.base);
  final IconData icon;
  final Color top, glow, base;

  String label(AppLocalizations l) => switch (this) {
    galaxy => l.galaxy,
    ocean => l.ocean,
    sunset => l.sunset,
  };
}

final skyProvider = NotifierProvider<SkyController, Sky>(SkyController.new);

class SkyController extends Notifier<Sky> {
  @override
  Sky build() {
    final saved = ref.watch(sharedPreferencesProvider).getString('sky');
    return Sky.values.where((s) => s.name == saved).firstOrNull ?? Sky.galaxy;
  }

  Future<void> choose(Sky sky) async {
    state = sky;
    await ref.read(sharedPreferencesProvider).setString('sky', sky.name);
  }
}

Future<void> showScenes(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: Colors.transparent,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: GlassPanel(
        child: Consumer(
          builder: (context, ref, _) {
            final l = context.l10n;
            final selected = ref.watch(skyProvider);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.collection,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    const CloseButton(),
                  ],
                ),
                for (final sky in Sky.values)
                  Semantics(
                    selected: sky == selected,
                    button: true,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Material(
                        borderRadius: BorderRadius.circular(20),
                        clipBehavior: Clip.antiAlias,
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [sky.top, sky.base, sky.glow],
                            ),
                            border: Border.all(
                              color: sky == selected
                                  ? Colors.white
                                  : Colors.white24,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: InkWell(
                            key: ValueKey('sky-${sky.name}'),
                            onTap: () {
                              ref
                                  .read(audioServiceProvider)
                                  .play(GameSound.select);
                              ref.read(skyProvider.notifier).choose(sky);
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Row(
                                children: [
                                  Icon(sky.icon, size: 34, color: Colors.white),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      sky.label(l),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 19,
                                      ),
                                    ),
                                  ),
                                  if (sky == selected)
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: Colors.white,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    ),
  ),
);
