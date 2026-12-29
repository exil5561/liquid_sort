import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/progress/data/progress_repository.dart';

import '../../app/theme/app_colors.dart';

class PremiumBottomItem {
  const PremiumBottomItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class PremiumBottomBar extends ConsumerWidget {
  const PremiumBottomBar({
    super.key,
    required this.items,
    required this.activeIndex,
  });

  final List<PremiumBottomItem> items;
  final int activeIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Container(
    height: 70,
    margin: const EdgeInsets.fromLTRB(14, 6, 14, 12),
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xF02C3269), Color(0xF0151941)],
      ),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0x776F86CF)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x80000612),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Row(
      children: List.generate(items.length, (index) {
        final item = items[index];
        final active = index == activeIndex;
        final color = active ? AppColors.cyan : const Color(0xFFCFD0EB);
        return Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: () {
              if (!active &&
                  ref.read(progressRepositoryProvider).hapticsEnabled) {
                HapticFeedback.selectionClick();
              }
              item.onTap();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                gradient: active
                    ? const LinearGradient(
                        colors: [Color(0x4421C9E2), Color(0x221177C2)],
                      )
                    : null,
                borderRadius: BorderRadius.circular(14),
                border: active
                    ? Border.all(color: const Color(0x6619C9E3))
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item.icon, color: color, size: 25),
                  const SizedBox(height: 3),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: active
                              ? FontWeight.w900
                              : FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    ),
  );
}

class PremiumCircleButton extends ConsumerWidget {
  const PremiumCircleButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Tooltip(
    message: tooltip ?? '',
    child: InkResponse(
      onTap: () {
        if (ref.read(progressRepositoryProvider).hapticsEnabled) {
          HapticFeedback.selectionClick();
        }
        onPressed();
      },
      radius: 24,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF444C91), Color(0xFF1E2251)],
          ),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0x998A9AE9)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x6600020B),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, size: 23, color: const Color(0xFFD7DFEA)),
      ),
    ),
  );
}
