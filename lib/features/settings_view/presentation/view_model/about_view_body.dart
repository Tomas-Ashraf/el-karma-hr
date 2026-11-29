import 'package:el_karma_ph/constants.dart';
import 'package:el_karma_ph/core/utils/app_localization/app_localizations.dart';
import 'package:el_karma_ph/core/utils/app_theme/app_theme.dart';
import 'package:el_karma_ph/core/utils/styles.dart';
import 'package:el_karma_ph/features/dashboard_view/presentation/widgets/section_tile_widget.dart';
import 'package:el_karma_ph/features/login_view/presentation/widgets/logo_widget.dart';
import 'package:el_karma_ph/features/notes_records_view/presentation/widgets/card_decoration.dart';
import 'package:el_karma_ph/features/settings_view/models/about_data.dart';
import 'package:el_karma_ph/features/settings_view/presentation/widgets/developer_card.dart';
import 'package:flutter/material.dart';

class AboutViewBody extends StatelessWidget {
  const AboutViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final muted = context.colors.onSurfaceVariant;

    final features = <(IconData, String)>[
      (Icons.people_alt_outlined, context.tr('drawer.employees')),
      (Icons.fingerprint_rounded, context.tr('drawer.attendance')),
      (
        Icons.calendar_today_outlined,
        context.tr('drawer.attendance_exception'),
      ),
      (Icons.payments_outlined, context.tr('drawer.count_salary')),
      (Icons.motorcycle_rounded, context.tr('drawer.current_orders')),
      (Icons.sticky_note_2_outlined, context.tr('drawer.notes_records')),
    ];

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: screenSize.width * 0.05,
              vertical: screenSize.height * 0.02,
            ),
            children: [
              const _HeroCard(),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: cardDecoration(context),
                child: Text(
                  context.tr('about.description'),
                  style: TextStyle(fontSize: 14, height: 1.6, color: muted),
                ),
              ),
              const SizedBox(height: 20),
              SectionTitleWidget(context.tr('about.features_title')),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (icon, label) in features)
                    _FeaturePill(icon: icon, label: label),
                ],
              ),
              const SizedBox(height: 24),
              SectionTitleWidget(context.tr('about.developers_title')),
              const SizedBox(height: 4),
              Text(
                context.tr('about.developers_subtitle'),
                style: Styles.textStyle14,
              ),
              const SizedBox(height: 12),
              for (final dev in kDevelopers)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DeveloperCard(developer: dev),
                ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  context.tr('about.made_for'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  context.tr(
                    'about.rights',
                    args: {'year': '${DateTime.now().year}'},
                  ),
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kPrimaryBlue, kDarkBlue],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: kPrimaryBlue.withAlpha(60),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 92,
            height: 92,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const ElKarmaLogoWidget(width: 72, height: 72),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr('app.name'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr('about.tagline'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13.5, color: Colors.white70),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(46),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              context.tr('about.version', args: {'v': kAppVersion}),
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: kPrimaryBlue.withAlpha(24),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: kPrimaryBlue),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: kPrimaryBlue,
            ),
          ),
        ],
      ),
    );
  }
}
