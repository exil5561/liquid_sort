import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/ads/ad_ids.dart';
import '../../../core/widgets/glass_panel.dart';
import '../../../l10n/l10n_extensions.dart';

Future<void> showStudio(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  builder: (_) => const AboutSheet(),
);

const _privacyUrl = 'https://taslaktech.com/liquid_sort_puzzle/privacy/';
const _supportEmail = 'support@taslaktech.com';

Future<void> _openExternal(
  BuildContext context,
  Uri uri,
  String fallback,
) async {
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } catch (_) {
    // A mail account or URL handler may not be available on this device.
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      content: SelectableText(fallback),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.close),
        ),
      ],
    ),
  );
}

Future<void> reportAd(BuildContext context, String? reference) {
  final subject = Uri.encodeComponent(
    'Liquid Sort Puzzle - ${context.l10n.reportAd}',
  );
  final details = reference == null ? '' : '\n\n$reference';
  final mail = Uri(
    scheme: 'mailto',
    path: _supportEmail,
    query: 'subject=$subject&body=${Uri.encodeComponent(details)}',
  );
  return _openExternal(context, mail, '$_supportEmail$details');
}

void showPrivacy(BuildContext context) {
  final l = context.l10n;
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: Text(l.privacyPolicy),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AdIds.enabled ? l.adPrivacyBody : l.privacyBody),
          const SizedBox(height: 12),
          const SelectableText('TaslakTech\n$_supportEmail'),
          TextButton.icon(
            onPressed: () =>
                _openExternal(context, Uri.parse(_privacyUrl), _privacyUrl),
            icon: const Icon(Icons.open_in_new),
            label: Text(l.privacyPolicy),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.close),
        ),
      ],
    ),
  );
}

class AboutSheet extends StatelessWidget {
  const AboutSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context).textTheme;
    final products = [
      ('hexa-bloom', 'Hexa Bloom', l10n.hexaDescription),
      ('esimstep', 'eSIMstep', l10n.esimstepDescription),
      ('vonuq', 'Vonuq', l10n.vonuqDescription),
      ('icbc', 'ICBC Practice Test', l10n.icbcDescription),
      ('sendfastmail', 'SendFastMail', l10n.sendFastMailDescription),
    ];
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: GlassPanel(
          padding: EdgeInsets.zero,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(17, 18, 17, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const _Logo('liquid-sort-puzzle', size: 56),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.aboutUs,
                              style: theme.headlineMedium?.copyWith(
                                fontSize: 24,
                              ),
                            ),
                          ),
                          Text(
                            'TaslakTech',
                            style: theme.bodyLarge?.copyWith(
                              color: const Color(0xFF73F6FF),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Text(
                  l10n.aboutStudio,
                  style: theme.bodyMedium?.copyWith(
                    color: Colors.white,
                    height: 1.45,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.otherProducts,
                    style: theme.titleLarge?.copyWith(fontSize: 18),
                  ),
                ),
                for (final (id, name, description) in products)
                  MergeSemantics(
                    child: Container(
                      margin: const EdgeInsets.only(top: 9),
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .09),
                        borderRadius: BorderRadius.circular(19),
                      ),
                      child: Row(
                        children: [
                          _Logo(id, size: 46),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: theme.titleLarge?.copyWith(
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  description,
                                  style: theme.bodySmall?.copyWith(
                                    color: const Color(0xFFCDD1F4),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () => showPrivacy(context),
                  icon: const Icon(Icons.privacy_tip_outlined),
                  label: Text(l10n.privacyPolicy),
                ),
                TextButton.icon(
                  onPressed: () => showLicensePage(
                    context: context,
                    applicationName: l10n.appTitle,
                  ),
                  icon: const Icon(Icons.description_outlined),
                  label: Text(
                    MaterialLocalizations.of(context).licensesPageTitle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo(this.id, {required this.size});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      id == 'liquid-sort-puzzle'
          ? 'assets/images/app_icon.png'
          : 'assets/images/about/$id.webp',
      excludeFromSemantics: true,
      filterQuality: FilterQuality.high,
    );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * .24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1827305F),
            blurRadius: 7,
            offset: Offset(0, 2),
          ),
        ],
      ),
      // The supplied SendFastMail wordmark has its symbol in the left 30%.
      child: id == 'sendfastmail'
          ? FittedBox(
              child: ClipRect(
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: .3,
                  child: image,
                ),
              ),
            )
          : image,
    );
  }
}
