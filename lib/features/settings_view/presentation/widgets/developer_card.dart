import 'package:el_karma_ph/constants.dart';
import 'package:el_karma_ph/core/utils/app_localization/app_localizations.dart';
import 'package:el_karma_ph/core/utils/app_theme/app_theme.dart';
import 'package:el_karma_ph/core/utils/whatsapp_sender.dart';
import 'package:el_karma_ph/features/notes_records_view/presentation/widgets/card_decoration.dart';
import 'package:el_karma_ph/features/settings_view/models/about_data.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class DeveloperCard extends StatelessWidget {
  const DeveloperCard({super.key, required this.developer});

  final Developer developer;

  Future<void> _open(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.tr('about.open_failed');
    try {
      final ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (ok) return;
    } catch (_) {}
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(failed), backgroundColor: Colors.red),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = AppLocalizations.of(context).locale.languageCode == 'ar';
    final d = developer;
    final whatsapp = d.whatsapp == null
        ? null
        : normalizeWhatsAppNumber(d.whatsapp!);

    final links = <Widget>[
      if (d.linkedin != null && d.linkedin!.isNotEmpty)
        _LinkButton(
          tooltip: 'LinkedIn',
          icon: FontAwesomeIcons.linkedinIn,
          onTap: () => _open(context, d.linkedin!),
        ),
      if (d.github != null && d.github!.isNotEmpty)
        _LinkButton(
          tooltip: 'GitHub',
          icon: FontAwesomeIcons.github,
          onTap: () => _open(context, d.github!),
        ),
      if (whatsapp != null)
        _LinkButton(
          tooltip: 'WhatsApp',
          icon: FontAwesomeIcons.whatsapp,
          onTap: () => _open(context, 'https://wa.me/$whatsapp'),
        ),
      if (d.email != null && d.email!.isNotEmpty)
        _LinkButton(
          tooltip: 'Email',
          icon: FontAwesomeIcons.envelope,
          onTap: () => _open(context, 'mailto:${d.email}'),
        ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(context),
      child: Row(
        children: [
          _Avatar(developer: d),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  d.name(isAr),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: kPrimaryBlue.withAlpha(31),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    d.role(isAr),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: kPrimaryBlue,
                    ),
                  ),
                ),
                if (links.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: links),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.developer});

  final Developer developer;

  @override
  Widget build(BuildContext context) {
    final photo = developer.photoAsset;

    Widget initials() => Container(
      color: context.colors.surface,
      alignment: Alignment.center,
      child: Text(
        developer.initials,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: kPrimaryBlue,
        ),
      ),
    );

    return Container(
      width: 72,
      height: 72,
      padding: const EdgeInsets.all(2.5),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kPrimaryBlue, kDarkBlue],
        ),
      ),
      child: ClipOval(
        child: photo == null || photo.isEmpty
            ? initials()
            : Image.asset(
                photo,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => initials(),
              ),
      ),
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final FaIconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: kPrimaryBlue.withAlpha(31),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Center(
              child: FaIcon(icon as FaIconData?, size: 16, color: kPrimaryBlue),
            ),
          ),
        ),
      ),
    );
  }
}
