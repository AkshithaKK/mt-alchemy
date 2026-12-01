import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/content.dart';
import '../../services/firestore_service.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import '../learning/course_pages.dart';
import '../store/store_pages.dart';
import 'content_widgets.dart';
import 'site_data.dart';
import 'site_widgets.dart';

/// Landing page (Scope 4.3): introduces MT Alchemy and routes visitors to
/// Work With Us, Upskill With Us or Shop.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final _stories = Db.impactStories();

  void _go(String page, {Object? arg}) => AppNav.go(context, page, arg: arg);

  void _browseAs(String audience) {
    context.read<AppState>().setBrowsingAs(audience);
    _go(audience == 'Employer' ? 'Organizations' : 'Upskilling');
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 600;
    final app = context.watch<AppState>();

    return SingleChildScrollView(
      child: Column(
        children: [
          // ---------------- Hero ----------------
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
                horizontal: narrow ? 22 : 64, vertical: narrow ? 45 : 76),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [navy, blue, Color(0xFF263A5A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Wrap(
              spacing: 40,
              runSpacing: 35,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: narrow ? width - 44 : 600,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Pill('WORK WITH US  •  UPSKILL WITH US  •  SHOP'),
                      const SizedBox(height: 25),
                      Semantics(
                        header: true,
                        child: Text(
                          'Elevate your value: Master human intelligence in a '
                          'rapidly evolving AI-driven world.',
                          style: TextStyle(
                            fontSize: narrow ? 30 : 40,
                            height: 1.2,
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'We help individuals, teams and organisations grow the '
                        'skills machines cannot replace: self-awareness, empathy, '
                        'steady leadership and trust.',
                        style: TextStyle(color: Color(0xFFE4E9F6), height: 1.8, fontSize: 15.5),
                      ),
                      const SizedBox(height: 28),
                      const Text("I'm browsing as:",
                          style: TextStyle(color: yellow, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _AudienceButton(
                            icon: Icons.person_outline,
                            label: 'Individual',
                            selected: app.browsingAs == 'Individual',
                            onPressed: () => _browseAs('Individual'),
                          ),
                          _AudienceButton(
                            icon: Icons.apartment_outlined,
                            label: 'Employer',
                            selected: app.browsingAs == 'Employer',
                            onPressed: () => _browseAs('Employer'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: narrow ? width - 44 : 330,
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: const Column(
                    children: [
                      FloatingIcon(icon: Icons.auto_awesome, size: 70, color: yellow),
                      SizedBox(height: 18),
                      Text(
                        "We don't just run activities.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 21, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'We shift mindsets, behaviours, and team culture.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70, height: 1.6),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ---------------- About ----------------
          SiteSection(
            child: Wrap(
              spacing: 40,
              runSpacing: 20,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BlockTitle('A people development consultancy', eyebrow: 'About MT Alchemy'),
                      Para(
                        'MT Alchemy works with individuals, teams and organisations on '
                        'emotional intelligence, leadership, team effectiveness and '
                        'well-being at work. Our sessions are experiential: people try '
                        'things, reflect on them and take practical tools back to their '
                        'day-to-day work.',
                      ),
                      Para(
                        'We believe lasting change comes from understanding both people '
                        'and the systems they work in, so we develop the two together.',
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _go('About'),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Meet the team'),
                ),
              ],
            ),
          ),

          // ---------------- What we do ----------------
          const SectionHeading(
            eyebrow: 'WHAT WE DO',
            title: 'Six ways we help people and workplaces thrive',
            subtitle: 'Each programme can run as a workshop, a series or a tailored engagement.',
          ),
          const SizedBox(height: 26),
          SiteSection(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Wrap(
              spacing: 18,
              runSpacing: 18,
              alignment: WrapAlignment.center,
              children: [
                for (final s in serviceLines)
                  FeatureCard(
                    icon: s.icon,
                    title: s.name,
                    description: s.summary,
                    color: brandPurple,
                    onTap: () => _go(app.seesEmployerContent ? 'Services' : 'Organizations'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 50),

          // ---------------- Upskilling ----------------
          const SectionHeading(
            eyebrow: 'UPSKILLING',
            title: 'Learn at your own pace',
            subtitle: 'Short online courses with quizzes and a certificate when you finish.',
          ),
          const SizedBox(height: 24),
          SiteSection(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: CourseCatalogue(
              limit: 3,
              cardBuilder: (course, onTap) => CourseCard(course: course, onTap: onTap),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: navy),
                onPressed: () => _go('Upskilling'),
                child: const Text('Browse all courses'),
              ),
              OutlinedButton.icon(
                onPressed: () => _go('EQ Assessment'),
                icon: const Icon(Icons.psychology_alt_outlined),
                label: const Text('Take the free EQ self-assessment'),
              ),
            ],
          ),
          const SizedBox(height: 40),

          // ---------------- Corporate solutions ----------------
          CtaBand(
            dark: true,
            title: 'Develop your people. Strengthen your organization.',
            text:
                'From a well-being assessment to a leadership programme built around '
                'your teams, we partner with HR and leaders to create workplaces where '
                'people want to stay.',
            button: 'For Organizations',
            onPressed: () => _browseAs('Employer'),
          ),
          const SizedBox(height: 45),

          // ---------------- Store ----------------
          const SectionHeading(
            eyebrow: 'STORE',
            title: 'Tools to keep practising',
            subtitle: 'Workbooks, journals and team kits, in digital and printed form.',
          ),
          const SizedBox(height: 24),
          const SiteSection(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: StoreCatalogue(limit: 3),
          ),
          TextButton(onPressed: () => _go('Store'), child: const Text('Visit the store')),
          const SizedBox(height: 40),

          // ---------------- Impact ----------------
          SiteSection(
            background: navy,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 50),
            child: Column(
              children: [
                const Text('IMPACT',
                    style: TextStyle(
                        color: yellow,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        fontSize: 11)),
                const SizedBox(height: 10),
                const _CountUp(target: 1100, suffix: '+'),
                const Text('participants impacted',
                    style: TextStyle(color: Colors.white, fontSize: 18)),
                const SizedBox(height: 8),
                const Text(
                  'Across schools, corporate teams, youth programmes, NGOs and community groups.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 30),
                StreamView<List<ImpactStory>>(
                  stream: _stories,
                  builder: (context, stories) => ImpactCarousel(
                    stories: stories,
                    onSeeAll: () => _go('Impact Stories'),
                  ),
                ),
              ],
            ),
          ),

          // ---------------- Testimonials ----------------
          const SizedBox(height: 45),
          const SectionHeading(
            eyebrow: 'TESTIMONIALS',
            title: 'What participants tell us',
            subtitle: 'Taken from feedback forms collected after our programmes.',
          ),
          const SizedBox(height: 24),
          const SiteSection(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: TestimonialGrid(limit: 3),
          ),
          const SizedBox(height: 45),

          // ---------------- Final CTA ----------------
          CtaBand(
            title: "Let's build a thriving workplace together.",
            text:
                'Tell us what your team is facing. We will suggest a starting point, '
                'whether that is a single workshop or a longer programme.',
            button: 'Talk to us',
            onPressed: () => _go('Contact'),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  const _Pill(this.text);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        ),
        child: Text(text,
            style: const TextStyle(
                color: yellow, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
      );
}

class _AudienceButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  const _AudienceButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: selected ? Colors.white : yellow,
        foregroundColor: navy,
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 18),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}

/// Animated "1,100+" counter.
class _CountUp extends StatelessWidget {
  final int target;
  final String suffix;
  const _CountUp({required this.target, this.suffix = ''});

  String _fmt(int n) {
    final s = n.toString();
    return s.length > 3 ? '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}' : s;
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target.toDouble()),
      duration: const Duration(milliseconds: 1600),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => Text(
        '${_fmt(v.round())}$suffix',
        semanticsLabel: '${_fmt(target)}$suffix',
        style: const TextStyle(color: yellow, fontSize: 56, fontWeight: FontWeight.w900),
      ),
    );
  }
}
