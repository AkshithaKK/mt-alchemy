/// EQ self-assessment: 20 statements across five areas, answered on a
/// 1 (strongly disagree) to 5 (strongly agree) scale. Statements marked
/// [EqStatement.reverse] are worded negatively and scored the other way round.
///
/// This is a reflection tool to start a conversation, not a validated
/// psychometric test, and the page says so.
library;

class EqStatement {
  final String domain;
  final String text;
  final bool reverse;
  const EqStatement(this.domain, this.text, {this.reverse = false});
}

const eqDomains = [
  'Self-awareness',
  'Self-management',
  'Motivation',
  'Empathy',
  'Social skills',
];

const eqStatements = [
  EqStatement('Self-awareness', 'I can usually name what I am feeling while it is happening.'),
  EqStatement('Self-awareness', 'I know which situations at work are most likely to upset me.'),
  EqStatement('Self-awareness', 'I often realise only afterwards that I overreacted.', reverse: true),
  EqStatement('Self-awareness', 'I have a clear sense of my strengths and my blind spots.'),
  EqStatement('Self-management', 'When I feel a strong emotion, I can pause before I respond.'),
  EqStatement('Self-management', 'I stay fairly calm when plans change at the last minute.'),
  EqStatement('Self-management', 'Stress from work often follows me home.', reverse: true),
  EqStatement('Self-management', 'I have simple habits that help me reset during a busy day.'),
  EqStatement('Motivation', 'I keep going on difficult tasks even when progress is slow.'),
  EqStatement('Motivation', 'I can find meaning in my work beyond the pay.'),
  EqStatement('Motivation', 'Setbacks tend to knock my confidence for days.', reverse: true),
  EqStatement('Motivation', 'I set personal goals for how I want to grow.'),
  EqStatement('Empathy', 'I notice when a colleague is having a hard day, even if they say nothing.'),
  EqStatement('Empathy', 'I try to understand the reasons behind a view I disagree with.'),
  EqStatement('Empathy', 'I find it hard to listen without planning what I will say next.', reverse: true),
  EqStatement('Empathy', 'People tell me I am easy to talk to.'),
  EqStatement('Social skills', 'I can give honest feedback without damaging the relationship.'),
  EqStatement('Social skills', 'I handle disagreements in a team calmly and constructively.'),
  EqStatement('Social skills', 'I avoid difficult conversations for as long as possible.', reverse: true),
  EqStatement('Social skills', 'I build trust quickly with new people I work with.'),
];

class EqResult {
  /// Score per domain, 0 to 100.
  final Map<String, int> domainScores;
  const EqResult(this.domainScores);

  int get overall => domainScores.isEmpty
      ? 0
      : (domainScores.values.reduce((a, b) => a + b) / domainScores.length).round();

  /// Domains sorted from strongest to weakest.
  List<String> get ranked =>
      domainScores.keys.toList()..sort((a, b) => domainScores[b]!.compareTo(domainScores[a]!));

  List<String> get strengths => ranked.take(2).toList();
  List<String> get growthAreas => ranked.reversed.take(2).toList();

  static String band(int score) => score >= 75
      ? 'A real strength'
      : score >= 50
          ? 'Developing well'
          : 'Room to grow';

  Map<String, dynamic> toMap() => {'domainScores': domainScores, 'overall': overall};
}

/// Scores [answers] (one value 1-5 per statement, in order). Throws if the
/// list is the wrong length or a value is out of range.
EqResult scoreEq(List<int> answers, [List<EqStatement> statements = eqStatements]) {
  if (answers.length != statements.length) {
    throw ArgumentError('Expected ${statements.length} answers, got ${answers.length}');
  }
  final totals = <String, int>{};
  final counts = <String, int>{};
  for (var i = 0; i < statements.length; i++) {
    final a = answers[i];
    if (a < 1 || a > 5) throw RangeError.range(a, 1, 5, 'answer');
    final s = statements[i];
    final points = s.reverse ? 6 - a : a;
    totals[s.domain] = (totals[s.domain] ?? 0) + points;
    counts[s.domain] = (counts[s.domain] ?? 0) + 1;
  }
  return EqResult({
    for (final d in totals.keys)
      // Map the average (1-5) onto 0-100.
      d: (((totals[d]! / counts[d]!) - 1) / 4 * 100).round(),
  });
}

/// Course suggested for each growth area (ids match the seeded catalogue).
const eqCourseFor = {
  'Self-awareness': 'eq-fundamentals',
  'Self-management': 'workplace-wellbeing',
  'Motivation': 'workplace-wellbeing',
  'Empathy': 'mindful-leader',
  'Social skills': 'team-engagement',
};

/// One practical tip per domain, shown with the results.
const eqTips = {
  'Self-awareness':
      'For one week, jot down the moments you felt a strong reaction and name the emotion in one word.',
  'Self-management':
      'Practise the pause routine: stop, take one slow breath, name the feeling, then choose your response.',
  'Motivation':
      'Write down one thing in your work that matters to you beyond the task itself, and revisit it on hard days.',
  'Empathy':
      'In your next conversation, reflect back what you heard before you share your own view.',
  'Social skills':
      'Pick one conversation you have been avoiding and plan your first sentence. Keep it short and specific.',
};
