import 'package:flutter/material.dart';
import 'package:farmer_consultant/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class DealerList extends StatefulWidget {
  const DealerList({super.key, required this.value});

  final String value;

  @override
  State<DealerList> createState() => DealerListState();
}

class DealerListState extends State<DealerList> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final dealers = widget.value
        .split(',')
        .map((dealer) => dealer.trim())
        .where((dealer) => dealer.isNotEmpty)
        .toList();
    if (dealers.isEmpty) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final label = AppLocalizations.of(context)!.nearDealers;
    final more = switch (locale) {
      'hi' => 'और दिखाएं',
      'mr' => 'अधिक दाखवा',
      _ => 'Show more',
    };
    final less = switch (locale) {
      'hi' => 'कम दिखाएं',
      'mr' => 'कमी दाखवा',
      _ => 'Show less',
    };

    final visibleDealers = _expanded ? dealers : dealers.take(2).toList();

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.onSurface)),
          for (final dealer in visibleDealers)
            Builder(builder: (context) {
              final match = RegExp(r'^(.*?)\s*\(([^()]*)\)\s*$').firstMatch(dealer);
              final name = match?.group(1)?.trim() ?? dealer;
              final phone = match?.group(2)?.trim() ?? '';
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(name, style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant))),
                  if (phone.isNotEmpty)
                    InkWell(
                      onTap: () async {
                        final uri = Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^0-9+]'), ''));
                        try {
                          if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
                        } catch (_) {
                          // Report unavailable dialers below.
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Unable to open the dialer')),
                          );
                        }
                      },
                      child: Text(phone, style: TextStyle(fontSize: 11, color: colors.primary, decoration: TextDecoration.underline)),
                    ),
                ],
                ),
              );
            }),
          if (dealers.length > 2)
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(_expanded ? less : more, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.primary)),
              ),
            ),
        ],
      ),
    );
  }
}
