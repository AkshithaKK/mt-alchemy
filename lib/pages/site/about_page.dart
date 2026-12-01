import 'package:flutter/material.dart';

import '../../theme.dart';
import '../../widgets/ui.dart';
import 'site_widgets.dart';

/// About MT Alchemy (Scope 4.4).
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const PageBanner(
            image: 'assets/images/photo21.jpg',
            title: 'About MT Alchemy',
            subtitle:
                'A human-centred people development consultancy for individuals, '
                'teams and organisations.',
          ),

          // Who we are
          const SiteSection(
            maxWidth: 900,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlockTitle('Who we are', eyebrow: 'Our story'),
                Para(
                  'MT Alchemy helps people and workplaces do well by building '
                  'emotional intelligence, leadership capability, team effectiveness '
                  'and well-being. We are operated by Kaedae Event Management and '
                  'work with companies, schools, youth groups and community '
                  'organisations.',
                ),
                Para(
                  'Our starting point is simple: most workplace problems are not '
                  'solved by new processes alone, and not by focusing only on '
                  'individuals either. Real change happens when both the people and '
                  'the system around them are understood and developed together. '
                  'That is why our programmes mix hands-on activities, practical '
                  'tools and time to reflect.',
                ),
              ],
            ),
          ),

          // Vision & mission
          SiteSection(
            background: Colors.white,
            child: Wrap(
              spacing: 24,
              runSpacing: 24,
              alignment: WrapAlignment.center,
              children: const [
                _Statement(
                  icon: Icons.visibility_outlined,
                  title: 'Vision',
                  text:
                      'Individuals and organisations with the emotional intelligence '
                      'and resilience to create fulfilling, sustainable places to work '
                      'in a technology-driven world.',
                ),
                _Statement(
                  icon: Icons.flag_outlined,
                  title: 'Mission',
                  text:
                      'To develop authentic leaders with emotional strength, who handle '
                      'personal and professional relationships with clarity and '
                      'confidence.',
                ),
              ],
            ),
          ),

          // Approach
          SiteSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BlockTitle('Our approach', eyebrow: 'How we work'),
                const Para(
                  'Behaviour changes through practice, not through slides. Every '
                  'programme builds on four connected outcomes:',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: const [
                    InfoTile(
                      icon: Icons.self_improvement,
                      title: 'Self-awareness',
                      text: 'Knowing what you feel and why, before you react.',
                    ),
                    InfoTile(
                      icon: Icons.forum_outlined,
                      title: 'Effective communication',
                      text: 'Listening well and speaking honestly with care.',
                    ),
                    InfoTile(
                      icon: Icons.verified_user_outlined,
                      title: 'Authentic leadership',
                      text: 'Leading as yourself, with empathy and clarity.',
                    ),
                    InfoTile(
                      icon: Icons.shield_moon_outlined,
                      title: 'Resilient culture',
                      text: 'Teams that recover well and perform under pressure.',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Why EQ matters
          SiteSection(
            background: const Color(0xFFF3E7C8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BlockTitle('Why emotional intelligence matters', eyebrow: 'The case'),
                const Para(
                  'Technical training still gets most of the budget, yet many of the '
                  'problems teams struggle with, such as conflict, disengagement and '
                  'burnout, are emotional and interpersonal.',
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: const [
                    _Stat(
                      value: '8.9% → 31.1%',
                      label: 'Rise in reported mental health issues in Malaysia, 2012 to 2019',
                      source: 'Springer, 2024',
                    ),
                    _Stat(
                      value: 'Higher',
                      label: 'Job performance is linked with stronger emotional intelligence',
                      source: 'NIH, 2023',
                    ),
                    _Stat(
                      value: 'Better',
                      label: 'Emotionally intelligent leaders mentor, coach and resolve conflict more effectively',
                      source: 'Harvard Business School, 2019',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Impact
          SiteSection(
            child: Wrap(
              spacing: 30,
              runSpacing: 20,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BlockTitle('Our impact', eyebrow: 'Reach'),
                      Para(
                        'More than 1,100 people have taken part in our workshops so far, '
                        'from a 10-person youth leadership group to a 350-student school '
                        'hall. We have worked with educational institutions, corporate '
                        'teams, youth leadership programmes, NGOs, community groups and '
                        'social service organisations.',
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: navy),
                  onPressed: () => AppNav.go(context, 'Impact Stories'),
                  icon: const Icon(Icons.auto_stories_outlined),
                  label: const Text('Read our impact stories'),
                ),
              ],
            ),
          ),

          // Founder
          SiteSection(
            background: Colors.white,
            child: Wrap(
              spacing: 32,
              runSpacing: 24,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 70,
                  backgroundColor: Color(0xFFEDE6F6),
                  child: Text('MT',
                      style: TextStyle(
                          color: brandPurple, fontSize: 40, fontWeight: FontWeight.w900)),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BlockTitle('Mabel Tan KH', eyebrow: 'Founder'),
                      Text('Founder | EQ Coach | HRDC Certified Trainer',
                          style: TextStyle(color: brandPurple, fontWeight: FontWeight.bold)),
                      SizedBox(height: 12),
                      Para(
                        'Mabel has always been interested in how systems work and how '
                        'people work, and in the space where the two meet. Trained first '
                        'as a mechanical engineer (MEng) and later in guidance and '
                        'counselling (MEd), she brings both lenses to her coaching.',
                      ),
                      Para(
                        'She helps individuals, teams and organisations grow '
                        'self-awareness, emotional intelligence and resilience through '
                        'experiential learning, and leads the vision and content '
                        'development at MT Alchemy.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Team
          SiteSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BlockTitle('Our team', eyebrow: 'People'),
                const Para(
                  'A small, experienced team, now growing with new trainers, '
                  'facilitators and marketing specialists.',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: const [
                    _TeamCard(
                      initials: 'MT',
                      name: 'Mabel Tan KH',
                      role: 'Founder, EQ Coach, HRDC Certified Trainer',
                      detail: 'Leads vision and content development.',
                    ),
                    _TeamCard(
                      initials: 'EN',
                      name: 'Esther Ng',
                      role: 'Consultant & Operations Advisor',
                      detail:
                          'ISO 9001 auditor with more than 25 years in teaching. Leads '
                          'operations and business development.',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }
}

class _Statement extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  const _Statement({required this.icon, required this.title, required this.text});

  @override
  Widget build(BuildContext context) => Container(
        width: 480,
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
          color: pageBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: yellow, size: 32),
            const SizedBox(height: 12),
            Text(title,
                style: const TextStyle(color: navy, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Text(text, style: const TextStyle(height: 1.75, fontSize: 15.5)),
          ],
        ),
      );
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  final String source;
  const _Stat({required this.value, required this.label, required this.source});

  @override
  Widget build(BuildContext context) => Container(
        width: 320,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: const TextStyle(color: brandPurple, fontSize: 26, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 8),
            Text('Source: $source',
                style: const TextStyle(color: Colors.black45, fontSize: 12)),
          ],
        ),
      );
}

class _TeamCard extends StatelessWidget {
  final String initials;
  final String name;
  final String role;
  final String detail;
  const _TeamCard(
      {required this.initials, required this.name, required this.role, required this.detail});

  @override
  Widget build(BuildContext context) => Container(
        width: 360,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: navy,
              child: Text(initials,
                  style: const TextStyle(color: yellow, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(
                          color: navy, fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(role, style: const TextStyle(color: brandPurple, fontSize: 13)),
                  const SizedBox(height: 8),
                  Text(detail, style: const TextStyle(color: Colors.black54, height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      );
}
