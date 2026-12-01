import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mt_alchemy/models/content.dart';
import 'package:mt_alchemy/models/course.dart';
import 'package:mt_alchemy/pages/site/programmes_page.dart';
import 'package:mt_alchemy/services/csv_service.dart';
import 'package:mt_alchemy/services/eq_assessment.dart';
import 'package:mt_alchemy/services/report_service.dart';

void main() {
  group('Question types', () {
    const tf = QuizQuestion(question: 'EQ is fixed', type: QuestionType.trueFalse, answer: 1);
    const multi = QuizQuestion(
      question: 'Pick the triggers',
      type: QuestionType.multi,
      options: ['A', 'B', 'C', 'D'],
      answers: [0, 1, 3],
    );
    const short = QuizQuestion(
      question: 'Step after stop?',
      type: QuestionType.short,
      accepted: ['Breathe', 'Take a breath'],
    );

    test('true/false uses the fixed True and False options', () {
      expect(tf.choices, ['True', 'False']);
      expect(tf.isCorrect(1), isTrue);
      expect(tf.isCorrect(0), isFalse);
    });

    test('multiple answer needs exactly the right set, in any order', () {
      expect(multi.isCorrect({3, 0, 1}), isTrue);
      expect(multi.isCorrect({0, 1}), isFalse, reason: 'missing one');
      expect(multi.isCorrect({0, 1, 2, 3}), isFalse, reason: 'one extra');
      expect(multi.isCorrect(1), isFalse, reason: 'wrong response type');
    });

    test('short answer ignores case, extra spaces and a trailing full stop', () {
      expect(short.isCorrect('breathe'), isTrue);
      expect(short.isCorrect('  Take   a breath. '), isTrue);
      expect(short.isCorrect('name'), isFalse);
      expect(short.isCorrect('   '), isFalse);
    });

    test('a mixed quiz is marked across all types', () {
      const single = QuizQuestion(question: 'Q', options: ['x', 'y'], answer: 0);
      final result = gradeQuiz(
        [single, tf, multi, short],
        [0, 1, {0, 1}, 'Breathe'],
        70,
      );
      expect(result.correct, 3);
      expect(result.percent, 75);
      expect(result.passed, isTrue);
    });

    test('isAnswered treats empty sets and blank text as unanswered', () {
      expect(QuizQuestion.isAnswered(null), isFalse);
      expect(QuizQuestion.isAnswered(<int>{}), isFalse);
      expect(QuizQuestion.isAnswered(' '), isFalse);
      expect(QuizQuestion.isAnswered(0), isTrue);
      expect(QuizQuestion.isAnswered({2}), isTrue);
    });

    test('questions saved before types existed still load as single choice', () {
      final q = QuizQuestion.fromMap({
        'question': 'Old question',
        'options': ['a', 'b', 'c'],
        'answer': 2,
      });
      expect(q.type, QuestionType.single);
      expect(q.isCorrect(2), isTrue);
      expect(q.correctAnswerText, 'c');
    });
  });

  group('Answer key separation', () {
    const course = Course(
      title: 'EQ',
      category: 'Emotional Intelligence',
      questions: [
        QuizQuestion(
            question: 'Q1', options: ['a', 'b'], answer: 1, explanation: 'Because b'),
        QuizQuestion(question: 'Q2', type: QuestionType.short, accepted: ['calm']),
      ],
    );

    test('the public course map contains no answers or explanations', () {
      final questions = course.toMap()['questions'] as List;
      for (final q in questions) {
        final m = q as Map<String, dynamic>;
        expect(m.keys, containsAll(['question', 'type', 'options']));
        expect(m.containsKey('answer'), isFalse);
        expect(m.containsKey('accepted'), isFalse);
        expect(m.containsKey('explanation'), isFalse);
      }
    });

    test('merging the answer key restores marking', () {
      final publicOnly = Course(
        title: course.title,
        category: course.category,
        questions: [
          for (final q in course.toMap()['questions'] as List)
            QuizQuestion.fromMap(Map<String, dynamic>.from(q as Map)),
        ],
      );
      expect(publicOnly.questions[1].isCorrect('calm'), isFalse);
      final marked = publicOnly.withAnswerKey(course.answerKeyMap());
      expect(marked.questions[0].isCorrect(1), isTrue);
      expect(marked.questions[0].explanation, 'Because b');
      expect(marked.questions[1].isCorrect('Calm'), isTrue);
    });
  });

  group('CSV export', () {
    test('quotes commas, quotes and line breaks and ends lines with CRLF', () {
      final csv = buildCsv(
        ['Name', 'Note'],
        [
          ['Tan, Mei', 'said "hi"'],
          ['Ali', 'line1\nline2'],
        ],
      );
      expect(csv, 'Name,Note\r\n"Tan, Mei","said ""hi"""\r\nAli,"line1\nline2"\r\n');
    });

    test('neutralises values that a spreadsheet would run as a formula', () {
      final csv = buildCsv(['Name'], [['=HYPERLINK("x")']]);
      expect(csv, startsWith('Name\r\n"\'=HYPERLINK(""x"")"'));
    });
  });

  group('EQ self-assessment', () {
    test('has four statements in each of the five areas', () {
      for (final d in eqDomains) {
        expect(eqStatements.where((s) => s.domain == d).length, 4, reason: d);
      }
      expect(eqCourseFor.keys.toSet(), eqDomains.toSet());
    });

    test('neutral answers score 50 everywhere', () {
      final r = scoreEq(List.filled(eqStatements.length, 3));
      expect(r.domainScores.values.toSet(), {50});
      expect(r.overall, 50);
    });

    test('reverse-worded statements are scored the other way round', () {
      // "Strongly agree" to everything: three positive items score 5 and the
      // reverse item scores 1, giving an average of 4 → 75 in each area.
      final r = scoreEq(List.filled(eqStatements.length, 5));
      expect(r.domainScores.values.toSet(), {75});
    });

    test('strengths and growth areas come from the highest and lowest areas', () {
      final answers = [
        for (final s in eqStatements)
          s.domain == 'Empathy'
              ? (s.reverse ? 1 : 5)
              : s.domain == 'Self-management'
                  ? (s.reverse ? 5 : 1)
                  : 3,
      ];
      final r = scoreEq(answers);
      expect(r.domainScores['Empathy'], 100);
      expect(r.domainScores['Self-management'], 0);
      expect(r.strengths.first, 'Empathy');
      expect(r.growthAreas.first, 'Self-management');
    });

    test('rejects answer lists of the wrong length or out of range', () {
      expect(() => scoreEq([3, 3]), throwsArgumentError);
      expect(() => scoreEq(List.filled(eqStatements.length, 6)), throwsRangeError);
    });
  });

  group('Impact story search', () {
    const stories = [
      ImpactStory(
        title: 'Calm for welfare staff',
        clientType: 'Community',
        programme: 'Mindfulness & Team Building',
        participants: 15,
        objective: 'Slow down',
        activities: 'Silent practice',
        outcome: 'Lighter and calmer',
        relatedService: 'Emotional Intelligence & Mindfulness',
        tags: ['Community', 'Mindfulness'],
      ),
      ImpactStory(
        title: 'Student leaders',
        clientType: 'Education',
        programme: 'Leadership Workshop',
        participants: 180,
        objective: 'Teamwork',
        activities: 'Team tasks',
        outcome: 'More confident',
        relatedService: 'Leadership & Communication',
        tags: ['Education', 'Youth', 'Leadership'],
      ),
    ];

    test('filters by tag or client type', () {
      expect(filterStories(stories, filter: 'Youth').single.title, 'Student leaders');
      expect(filterStories(stories, filter: 'Community').single.participants, 15);
      expect(filterStories(stories, filter: 'NGO'), isEmpty);
    });

    test('search is case-insensitive and looks at every text field', () {
      expect(filterStories(stories, query: 'CALMER').length, 1);
      expect(filterStories(stories, query: 'team').length, 2);
      expect(filterStories(stories, query: 'team', filter: 'Education').length, 1);
    });
  });

  group('Employer report', () {
    ReportLine line(String dept, int progress, bool done, [int? score]) => (
          employee: 'E',
          department: dept,
          course: 'C',
          progress: progress,
          status: done ? 'Completed' : 'In Progress',
          completed: done,
          score: score,
        );

    test('groups by department and sorts by completion rate', () {
      final stats = departmentStats([
        line('HR', 100, true, 80),
        line('HR', 50, false),
        line('Finance', 100, true, 90),
        line('', 0, false),
      ]);
      expect(stats.map((s) => s.department), ['Finance', 'HR', 'Unassigned']);
      final hr = stats[1];
      expect(hr.assignments, 2);
      expect(hr.completionRate, 50);
      expect(hr.avgProgress, 75);
      expect(hr.avgScore, 80);
      expect(stats.last.avgScore, isNull);
    });

    test('CSV rows follow the header order', () {
      final rows = reportCsvRows([line('HR', 40, false)]);
      expect(rows.single, ['E', 'HR', 'C', 40, 'In Progress', '']);
      expect(reportCsvHeader.length, rows.single.length);
    });
  });

  group('Programme card', () {
    Future<void> pump(WidgetTester tester, Programme p) => tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProgrammeCard(programme: p, onEnquire: () {}, onBrochure: () {}),
            ),
          ),
        ));

    testWidgets('corporate programmes ask for a quote', (tester) async {
      await pump(
        tester,
        const Programme(title: 'Team Day', service: 'Team Building', description: 'd'),
      );
      expect(find.text('Corporate programme'), findsOneWidget);
      expect(find.text('Request a Quote'), findsWidgets);
      expect(find.text('Download brochure'), findsOneWidget);
    });

    testWidgets('public programmes show a fixed price', (tester) async {
      await pump(
        tester,
        const Programme(
          title: 'EQ Foundations',
          service: 'EQ',
          description: 'd',
          kind: 'Public',
          price: 350,
          duration: '1 day',
        ),
      );
      expect(find.text('RM 350.00 / participant'), findsOneWidget);
      expect(find.text('Request a Quote'), findsNothing);
      expect(find.textContaining('1 day'), findsOneWidget);
    });
  });
}
