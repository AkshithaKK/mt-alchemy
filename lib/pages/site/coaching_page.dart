import 'package:flutter/material.dart';

import '../../theme.dart';
import '../../widgets/ui.dart';
import 'content_widgets.dart';
import 'site_widgets.dart';

/// Individual Coaching (Scope 4.6).
class CoachingPage extends StatelessWidget {
  const CoachingPage({super.key});

  static const _faqs = [
    (
      'How is coaching different from counselling?',
      'Coaching looks forward. We work on goals, choices and habits in your life '
          'and career now. If something deeper comes up that needs clinical support, '
          'we will say so and point you to the right professional.'
    ),
    (
      'How many sessions will I need?',
      'Most people book a block of four to six sessions, spaced two weeks apart. '
          'Some come for a single session to think through one decision.'
    ),
    (
      'Are sessions online or in person?',
      'Both. Online sessions run on video call; in-person sessions can be arranged '
          'in the Klang Valley.'
    ),
    (
      'Is what I share confidential?',
      'Yes. What you discuss stays between you and your coach. If your employer is '
          'paying, they receive attendance only, never content, unless you agree.'
    ),
    (
      'What does it cost?',
      'Fees depend on the number of sessions and the format. Book a free '
          'introductory call and we will recommend an option and confirm the price.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    void book() => AppNav.go(context, 'Contact', arg: 'Individual Coaching');
    return SingleChildScrollView(
      child: Column(
        children: [
          const PageBanner(
            image: 'assets/images/photo25.jpg',
            title: 'Individual Coaching',
            subtitle:
                'One-to-one support to understand yourself better and move forward with '
                'clarity, at work and beyond.',
          ),

          // Who it's for
          const SiteSection(
            maxWidth: 900,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlockTitle("Who it's for", eyebrow: 'Is this you?'),
                Para(
                  'Coaching suits people who feel stuck, stretched or at a turning point '
                  'and want a thinking partner rather than advice from the sidelines. '
                  'Clients include professionals preparing for a bigger role, people '
                  'returning to work, graduates choosing a direction and anyone who '
                  'wants calmer, more honest relationships.',
                ),
              ],
            ),
          ),

          // Focus areas
          SiteSection(
            background: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BlockTitle('Coaching focus', eyebrow: 'What we work on'),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: const [
                    InfoTile(
                      icon: Icons.explore_outlined,
                      title: 'Career guidance',
                      text: 'Clarify your strengths and values and what kind of work fits them.',
                    ),
                    InfoTile(
                      icon: Icons.swap_horiz,
                      title: 'Career transitions',
                      text: 'Plan a move into a new role, industry or stage of life with confidence.',
                    ),
                    InfoTile(
                      icon: Icons.favorite_border,
                      title: 'Relationships',
                      text: 'Communicate needs, set boundaries and handle conflict with less stress.',
                    ),
                    InfoTile(
                      icon: Icons.spa_outlined,
                      title: 'Personal development',
                      text: 'Build self-awareness, emotional balance and habits that last.',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // How it works
          SiteSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BlockTitle('How it works', eyebrow: 'Four steps'),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: const [
                    _Step(1, 'Free intro call',
                        'A 20-minute chat to hear what is going on and check we are a good fit.'),
                    _Step(2, 'Set your goals',
                        'In the first session we agree what you want to be different, and how '
                            'you will know.'),
                    _Step(3, 'Coaching sessions',
                        '60-minute sessions with reflection tools and small experiments to try '
                            'between meetings.'),
                    _Step(4, 'Review',
                        'We look back at progress together and plan how you will keep going on '
                            'your own.'),
                  ],
                ),
              ],
            ),
          ),

          // Programmes
          SiteSection(
            background: const Color(0xFFF3E7C8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BlockTitle('Available programmes', eyebrow: 'Choose a format'),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _Offer(
                      title: 'Clarity Session',
                      detail: 'One 90-minute session to work through a single decision.',
                      onTap: book,
                    ),
                    _Offer(
                      title: 'Growth Series',
                      detail: 'Six fortnightly sessions on a goal you choose.',
                      onTap: book,
                    ),
                    _Offer(
                      title: 'Self-paced + Coaching',
                      detail: 'An online EQ course plus three one-to-one check-ins.',
                      onTap: () => AppNav.go(context, 'Upskilling'),
                      button: 'See courses',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: () => AppNav.go(context, 'EQ Assessment'),
                  icon: const Icon(Icons.psychology_alt_outlined),
                  label: const Text('Not sure where to begin? Try the free EQ self-assessment'),
                ),
              ],
            ),
          ),

          // FAQs
          SiteSection(
            maxWidth: 900,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BlockTitle('Frequently asked questions', eyebrow: 'FAQs'),
                for (final f in _faqs)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ExpansionTile(
                      shape: const Border(),
                      title: Text(f.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      expandedAlignment: Alignment.centerLeft,
                      children: [Text(f.$2, style: const TextStyle(height: 1.65))],
                    ),
                  ),
              ],
            ),
          ),

          // Testimonials
          const SiteSection(
            background: Colors.white,
            child: Column(
              children: [
                BlockTitle('What participants say', eyebrow: 'Testimonials'),
                TestimonialGrid(limit: 3, programme: 'Mindfulness'),
              ],
            ),
          ),

          CtaBand(
            dark: true,
            title: 'Book a Coaching Session',
            text: 'Send us a short note about what you would like to work on and we will '
                'reply to arrange your free intro call.',
            button: 'Book a Coaching Session',
            onPressed: book,
          ),
          const SiteFooter(),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final int n;
  final String title;
  final String text;
  const _Step(this.n, this.title, this.text);

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 250,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: navy,
              child: Text('$n', style: const TextStyle(color: yellow, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),
            Text(title,
                style: const TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            Text(text, style: const TextStyle(color: Colors.black54, height: 1.55)),
          ],
        ),
      );
}

class _Offer extends StatelessWidget {
  final String title;
  final String detail;
  final VoidCallback onTap;
  final String button;
  const _Offer(
      {required this.title, required this.detail, required this.onTap, this.button = 'Book'});

  @override
  Widget build(BuildContext context) => Container(
        width: 300,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(color: navy, fontWeight: FontWeight.w800, fontSize: 17)),
            const SizedBox(height: 6),
            Text(detail, style: const TextStyle(height: 1.55)),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onTap, child: Text(button)),
          ],
        ),
      );
}
