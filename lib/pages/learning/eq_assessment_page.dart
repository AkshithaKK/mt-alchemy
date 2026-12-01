import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/eq_assessment.dart';
import '../../services/firestore_service.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import '../site/site_widgets.dart';
import 'course_pages.dart';

/// Free EQ self-assessment: one statement at a time, then a profile across
/// five areas with tips and course suggestions.
class EqAssessmentPage extends StatefulWidget {
  const EqAssessmentPage({super.key});

  @override
  State<EqAssessmentPage> createState() => _EqAssessmentPageState();
}

class _EqAssessmentPageState extends State<EqAssessmentPage> {
  static const _scale = [
    (1, 'Strongly disagree'),
    (2, 'Disagree'),
    (3, 'Neutral'),
    (4, 'Agree'),
    (5, 'Strongly agree'),
  ];

  bool _started = false;
  int _index = 0;
  final List<int?> _answers = List.filled(eqStatements.length, null);
  EqResult? _result;
  bool _saved = false;

  void _answer(int value) {
    setState(() {
      _answers[_index] = value;
      if (_index < eqStatements.length - 1) {
        _index++;
      } else {
        _result = scoreEq(_answers.cast<int>());
      }
    });
    if (_result != null) _save();
  }

  Future<void> _save() async {
    final app = context.read<AppState>();
    if (!app.isLoggedIn || _result == null) return;
    try {
      await Db.saveEqResult(app.uid, _result!.toMap());
      if (mounted) setState(() => _saved = true);
    } catch (_) {
      // Saving is a convenience; the result is still shown if it fails.
    }
  }

  void _restart() => setState(() {
        _started = true;
        _index = 0;
        _answers.fillRange(0, _answers.length, null);
        _result = null;
        _saved = false;
      });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const PageBanner(
            image: 'assets/images/photo20.jpg',
            title: 'EQ Self-Assessment',
            subtitle:
                'Twenty quick statements, about five minutes. See where your emotional '
                'intelligence is strongest and where to grow next.',
          ),
          SiteSection(
            maxWidth: 820,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _result != null
                  ? _results(_result!)
                  : _started
                      ? _question()
                      : _intro(),
            ),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }

  Widget _intro() => Panel(
        key: const ValueKey('intro'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('How it works',
                style: TextStyle(color: navy, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            const TickList([
              'Read each statement and choose how true it is for you most of the time.',
              'There are no right or wrong answers. Go with your first instinct.',
              'You will get a score for self-awareness, self-management, motivation, '
                  'empathy and social skills, with a tip and a suggested course for each.',
            ]),
            const SizedBox(height: 8),
            const Text(
              'This is a reflection tool to help you think about your habits. It is not a '
              'clinical or psychometric test.',
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: navy, padding: const EdgeInsets.all(18)),
              onPressed: () => setState(() => _started = true),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start the assessment'),
            ),
          ],
        ),
      );

  Widget _question() {
    final s = eqStatements[_index];
    return Panel(
      key: ValueKey('q$_index'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Statement ${_index + 1} of ${eqStatements.length}  •  ${s.domain}',
              style: const TextStyle(color: brandPurple, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: (_index) / eqStatements.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: yellow,
            backgroundColor: borderColor,
          ),
          const SizedBox(height: 26),
          Text(s.text,
              style: const TextStyle(
                  color: navy, fontSize: 22, height: 1.4, fontWeight: FontWeight.w700)),
          const SizedBox(height: 26),
          for (final o in _scale)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
                  alignment: Alignment.centerLeft,
                  backgroundColor: _answers[_index] == o.$1 ? yellow.withValues(alpha: 0.2) : null,
                ),
                onPressed: () => _answer(o.$1),
                child: Row(children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: navy,
                    child: Text('${o.$1}',
                        style: const TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                  const SizedBox(width: 12),
                  Text(o.$2, style: const TextStyle(fontSize: 15)),
                ]),
              ),
            ),
          if (_index > 0)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _index--),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Previous statement'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _results(EqResult r) {
    final app = context.watch<AppState>();
    return Column(
      key: const ValueKey('results'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Your EQ profile',
                  style: TextStyle(color: navy, fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('Overall ${r.overall}/100: ${EqResult.band(r.overall)}',
                  style: const TextStyle(color: brandPurple, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              for (final d in eqDomains)
                if (r.domainScores.containsKey(d)) _ScoreBar(label: d, score: r.domainScores[d]!),
              const SizedBox(height: 8),
              Text(
                app.isLoggedIn
                    ? (_saved
                        ? 'Saved to your account.'
                        : 'Saving to your account…')
                    : 'Sign in before you start next time to keep a copy of your results.',
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 18,
          runSpacing: 18,
          children: [
            _Summary(
              icon: Icons.star_outline,
              title: 'Your strengths',
              color: success,
              items: [for (final d in r.strengths) '$d (${r.domainScores[d]})'],
            ),
            _Summary(
              icon: Icons.trending_up,
              title: 'Where to grow next',
              color: brandPurple,
              items: [for (final d in r.growthAreas) '$d (${r.domainScores[d]})'],
            ),
          ],
        ),
        const SizedBox(height: 18),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Try this week',
                  style: TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              for (final d in r.growthAreas) ...[
                Text(d, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(eqTips[d] ?? '', style: const TextStyle(height: 1.6)),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => openCourse(context, eqCourseFor[d]!),
                  icon: const Icon(Icons.school_outlined),
                  label: const Text('Suggested course'),
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: navy),
              onPressed: () => AppNav.go(context, 'Individual Coaching'),
              icon: const Icon(Icons.person_search_outlined),
              label: const Text('Talk it through with a coach'),
            ),
            OutlinedButton.icon(
              onPressed: _restart,
              icon: const Icon(Icons.refresh),
              label: const Text('Retake'),
            ),
          ],
        ),
      ],
    );
  }
}

class _ScoreBar extends StatelessWidget {
  final String label;
  final int score;
  const _ScoreBar({required this.label, required this.score});

  @override
  Widget build(BuildContext context) {
    final color = score >= 75
        ? success
        : score >= 50
            ? yellow
            : brandPurple;
    return Semantics(
      label: '$label: $score out of 100, ${EqResult.band(score)}',
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                  child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
              Text('$score  •  ${EqResult.band(score)}',
                  style: const TextStyle(color: Colors.black54, fontSize: 13)),
            ]),
            const SizedBox(height: 6),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: score / 100),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 12,
                borderRadius: BorderRadius.circular(8),
                color: color,
                backgroundColor: borderColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final List<String> items;
  const _Summary(
      {required this.icon, required this.title, required this.color, required this.items});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return SizedBox(
      width: width < 700 ? width - 48 : 391,
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, color: color),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(color: navy, fontWeight: FontWeight.w800, fontSize: 17)),
            ]),
            const SizedBox(height: 10),
            for (final i in items) Text('•  $i', style: const TextStyle(height: 1.7)),
          ],
        ),
      ),
    );
  }
}
