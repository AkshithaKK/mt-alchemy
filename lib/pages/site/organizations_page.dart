import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import 'content_widgets.dart';
import 'site_data.dart';
import 'site_widgets.dart';

/// Main corporate landing page (Scope 4.7) and the start of Journey E.
class OrganizationsPage extends StatelessWidget {
  const OrganizationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return SingleChildScrollView(
      child: Column(
        children: [
          const PageBanner(
            image: 'assets/images/hero_team.jpg',
            title: 'Build emotionally intelligent leaders and resilient workplace cultures.',
            subtitle:
                'For HR teams and leaders who want people to stay, grow and work well together.',
          ),

          // Challenges
          SiteSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BlockTitle('Sound familiar?', eyebrow: 'Organisational challenges'),
                const Para(
                  'Technical skills still matter, but many of the issues that slow '
                  'organisations down are emotional and interpersonal. They show up as '
                  'lower productivity, quiet quitting and weak collaboration.',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    for (final c in orgChallenges)
                      InfoTile(icon: c.$1, title: c.$2, color: danger, width: 230),
                  ],
                ),
              ],
            ),
          ),

          // Solutions
          SiteSection(
            background: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BlockTitle('How we help', eyebrow: 'Solutions'),
                const Para(
                  'We combine assessment, experiential workshops and follow-up so new '
                  'habits last beyond the training day.',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    for (final s in orgSolutions)
                      InfoTile(icon: s.$1, title: s.$2, color: success, width: 230),
                  ],
                ),
                const SizedBox(height: 24),
                Wrap(spacing: 12, runSpacing: 12, children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: navy),
                    onPressed: () {
                      app.setBrowsingAs('Employer');
                      AppNav.go(context, 'Services');
                    },
                    icon: const Icon(Icons.business_center_outlined),
                    label: const Text('Explore our services'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => AppNav.go(context, 'Corporate Programmes'),
                    icon: const Icon(Icons.event_note_outlined),
                    label: const Text('Browse corporate programmes'),
                  ),
                ]),
              ],
            ),
          ),

          // What clients get
          const SiteSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlockTitle('What organisations see afterwards', eyebrow: 'Outcomes'),
                TickList([
                  'More open communication between teams and managers',
                  'Leaders who stay steady under pressure',
                  'Higher engagement and better collaboration',
                  'Improved well-being and fewer signs of burnout',
                  'Performance that holds up over time',
                ]),
              ],
            ),
          ),

          // Proof
          SiteSection(
            background: const Color(0xFFF3E7C8),
            child: Column(
              children: [
                const BlockTitle('In their words', eyebrow: 'Testimonials'),
                const TestimonialGrid(limit: 3, programme: 'Leadership & Communication'),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: () => AppNav.go(context, 'Impact Stories', arg: 'Corporate'),
                  child: const Text('See corporate impact stories'),
                ),
              ],
            ),
          ),

          CtaBand(
            dark: true,
            title: 'Talk to MT Alchemy',
            text:
                'Tell us about your organisation and what you would like to change. We '
                'reply within two working days to arrange a consultation, then propose a '
                'programme shaped around your people.',
            button: 'Talk to MT Alchemy',
            onPressed: () => AppNav.go(context, 'Contact', arg: 'Corporate Training'),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }
}
