import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/course.dart';
import '../../services/firestore_service.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import 'certificate_page.dart';

String newCertificateId() =>
    'MTA-${DateTime.now().year}-${Random().nextInt(899999) + 100000}';

class QuizPage extends StatefulWidget {
  final Course course;

  const QuizPage({super.key, required this.course});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  /// One response per question: `int`, `Set<int>` or `String` depending on type.
  late List<Object?> _answers;
  final _shortControllers = <int, TextEditingController>{};
  int _index = 0;
  QuizResult? _result;

  /// Course with the answer key merged in, available after submitting.
  Course? _marked;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  void dispose() {
    for (final c in _shortControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _reset() {
    _answers = List<Object?>.filled(widget.course.questions.length, null);
    for (final c in _shortControllers.values) {
      c.clear();
    }
    _index = 0;
    _result = null;
    _marked = null;
  }

  Future<void> _submit() async {
    final course = widget.course;
    setState(() => _saving = true);
    final app = context.read<AppState>();
    try {
      // The answer key is only readable once the learner is enrolled.
      final marked = course.withAnswerKey(await Db.answerKey(course.id));
      final result = gradeQuiz(marked.questions, _answers, course.passingScore);
      setState(() {
        _marked = marked;
        _result = result;
      });
      final data = <String, dynamic>{'quizScore': result.percent};
      if (result.passed) {
        data['passed'] = true;
        data['certificateId'] = newCertificateId();
        data['completedAt'] = FieldValue.serverTimestamp();
      }
      await Db.updateEnrolment(app.uid, course.id, data);
    } catch (e) {
      if (mounted) showSnack(context, 'Could not mark or save your attempt: $e');
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final questions = course.questions;
    if (questions.isEmpty) {
      return const PageScaffold(
        title: 'Assessment',
        child: EmptyState(
          icon: Icons.quiz_outlined,
          title: 'No questions yet',
          message: 'The trainer has not added an assessment to this course.',
        ),
      );
    }
    return PageScaffold(
      title: 'Assessment: ${course.title}',
      maxWidth: 760,
      child: _result == null ? _questionView(questions) : _resultView(),
    );
  }

  Widget _optionTile({
    required String text,
    required bool selected,
    required bool multi,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? navy : borderColor),
        ),
        tileColor: selected ? yellow.withValues(alpha: 0.15) : null,
        leading: Icon(
          multi
              ? (selected ? Icons.check_box : Icons.check_box_outline_blank)
              : (selected ? Icons.radio_button_checked : Icons.radio_button_unchecked),
          color: navy,
        ),
        title: Text(text),
        onTap: onTap,
      ),
    );
  }

  Widget _responseInput(QuizQuestion q) {
    switch (q.type) {
      case QuestionType.multi:
        final picked = (_answers[_index] as Set<int>?) ?? <int>{};
        return Column(children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Text('Select all that apply.', style: TextStyle(color: Colors.black54)),
            ),
          ),
          for (var i = 0; i < q.choices.length; i++)
            _optionTile(
              text: q.choices[i],
              selected: picked.contains(i),
              multi: true,
              onTap: () => setState(() {
                final next = {...picked};
                next.contains(i) ? next.remove(i) : next.add(i);
                _answers[_index] = next;
              }),
            ),
        ]);
      case QuestionType.short:
        final controller = _shortControllers.putIfAbsent(
            _index, () => TextEditingController(text: (_answers[_index] as String?) ?? ''));
        return TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Your answer',
            helperText: 'A word or short phrase is enough.',
          ),
          onChanged: (v) => setState(() => _answers[_index] = v),
        );
      default:
        return Column(children: [
          for (var i = 0; i < q.choices.length; i++)
            _optionTile(
              text: q.choices[i],
              selected: _answers[_index] == i,
              multi: false,
              onTap: () => setState(() => _answers[_index] = i),
            ),
        ]);
    }
  }

  Widget _questionView(List<QuizQuestion> questions) {
    final q = questions[_index];
    final answered = _answers.where(QuizQuestion.isAnswered).length;
    final allAnswered = answered == questions.length;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Text('Question ${_index + 1} of ${questions.length}',
                style: const TextStyle(color: Colors.black54)),
            const Spacer(),
            Chip(
              visualDensity: VisualDensity.compact,
              label: Text(QuestionType.labels[q.type] ?? 'Question',
                  style: const TextStyle(fontSize: 12)),
            ),
          ]),
          const SizedBox(height: 8),
          Semantics(
            label: '$answered of ${questions.length} answered',
            child: LinearProgressIndicator(
              value: answered / questions.length,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 20),
          Text(q.question,
              style: const TextStyle(color: navy, fontSize: 21, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _responseInput(q),
          const SizedBox(height: 12),
          Row(
            children: [
              OutlinedButton(
                onPressed: _index > 0 ? () => setState(() => _index--) : null,
                child: const Text('Back'),
              ),
              const Spacer(),
              if (_index < questions.length - 1)
                FilledButton(
                  onPressed: QuizQuestion.isAnswered(_answers[_index])
                      ? () => setState(() => _index++)
                      : null,
                  child: const Text('Next question'),
                )
              else
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: success),
                  onPressed: allAnswered && !_saving ? _submit : null,
                  child: Text(_saving ? 'Marking…' : 'Submit'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _responseText(QuizQuestion q, Object? r) => switch (r) {
        int i when i < q.choices.length => q.choices[i],
        Set<int> s => [for (final i in s.toList()..sort()) if (i < q.choices.length) q.choices[i]]
            .join(', '),
        String s => s.trim(),
        _ => '-',
      };

  Widget _resultView() {
    final r = _result!;
    final questions = _marked!.questions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          color: (r.passed ? success : danger).withValues(alpha: 0.07),
          child: Column(children: [
            Icon(r.passed ? Icons.emoji_events : Icons.refresh,
                size: 56, color: r.passed ? success : danger),
            const SizedBox(height: 8),
            Text(r.passed ? 'Well done, you passed!' : 'Not quite there yet',
                style: const TextStyle(color: navy, fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('Score: ${r.correct} / ${r.total} (${r.percent}%) • '
                'Pass mark ${r.passingScore}%'),
            const SizedBox(height: 16),
            if (r.passed)
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: navy),
                onPressed: _saving
                    ? null
                    : () => openCertificate(context, widget.course.id, replace: true),
                icon: const Icon(Icons.workspace_premium),
                label: const Text('View Certificate'),
              )
            else
              FilledButton.icon(
                onPressed: () => setState(_reset),
                icon: const Icon(Icons.replay),
                label: const Text('Retake Assessment'),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        const SectionTitle('Review answers'),
        for (var i = 0; i < questions.length; i++)
          Builder(builder: (context) {
            final q = questions[i];
            final ok = q.isCorrect(_answers[i]);
            return Card(
              child: ListTile(
                leading: Icon(ok ? Icons.check_circle : Icons.cancel,
                    color: ok ? success : danger,
                    semanticLabel: ok ? 'Correct' : 'Incorrect'),
                title: Text(q.question),
                subtitle: Text(
                  'Your answer: ${_responseText(q, _answers[i])}\n'
                  'Correct answer: ${q.correctAnswerText}'
                  '${q.explanation.isEmpty ? '' : '\n${q.explanation}'}',
                ),
              ),
            );
          }),
      ],
    );
  }
}
