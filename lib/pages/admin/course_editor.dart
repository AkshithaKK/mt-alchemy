import 'package:flutter/material.dart';

import '../../models/course.dart';
import '../../services/firestore_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';

/// Create / edit a course with its modules and quiz.
/// Trainers use the same screen in [trainerMode], which hides pricing,
/// publishing and trainer assignment (admin-only fields).
class CourseEditorPage extends StatefulWidget {
  final Course? course;
  final bool trainerMode;

  const CourseEditorPage({super.key, this.course, this.trainerMode = false});

  @override
  State<CourseEditorPage> createState() => _CourseEditorPageState();
}

class _ModuleDraft {
  final title = TextEditingController();
  final content = TextEditingController();
  final minutes = TextEditingController(text: '10');
  String type = 'text';
}

class _QuestionDraft {
  final question = TextEditingController();
  final options = TextEditingController();
  final explanation = TextEditingController();

  /// Multiple answer: correct option numbers, e.g. "1, 3".
  final correctNumbers = TextEditingController();

  /// Short answer: accepted answers separated by |.
  final accepted = TextEditingController();
  String type = QuestionType.single;
  int answer = 0;

  void applyKey(QuizQuestion q) {
    answer = q.answer;
    explanation.text = q.explanation;
    correctNumbers.text = q.answers.map((i) => i + 1).join(', ');
    accepted.text = q.accepted.join(' | ');
  }

  static List<String> splitBar(String s) =>
      s.split('|').map((x) => x.trim()).where((x) => x.isNotEmpty).toList();

  static List<int> parseNumbers(String s) => [
        for (final part in s.split(','))
          if (int.tryParse(part.trim()) != null) int.parse(part.trim()) - 1,
      ];

  QuizQuestion build() => QuizQuestion(
        question: question.text.trim(),
        type: type,
        options: type == QuestionType.trueFalse
            ? const ['True', 'False']
            : type == QuestionType.short
                ? const []
                : splitBar(options.text),
        answer: type == QuestionType.single || type == QuestionType.trueFalse ? answer : 0,
        answers: type == QuestionType.multi ? parseNumbers(correctNumbers.text) : const [],
        accepted: type == QuestionType.short ? splitBar(accepted.text) : const [],
        explanation: explanation.text.trim(),
      );
}

class _CourseEditorPageState extends State<CourseEditorPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _instructor = TextEditingController();
  final _trainerEmail = TextEditingController();
  final _audience = TextEditingController();
  final _duration = TextEditingController(text: '1');
  final _price = TextEditingController(text: '0');
  final _passing = TextEditingController(text: '70');
  final _objectives = TextEditingController();
  String _category = courseCategories.first;
  String _level = 'Beginner';
  String _status = 'Draft';
  final List<_ModuleDraft> _modules = [];
  final List<_QuestionDraft> _questions = [];
  bool _saving = false;

  /// The answer key lives in a private doc; saving is blocked until it has
  /// loaded so an edit never overwrites the existing answers with defaults.
  bool _keyLoaded = true;

  Future<void> _loadKey(Course c) async {
    setState(() => _keyLoaded = false);
    try {
      final full = c.withAnswerKey(await Db.answerKey(c.id));
      for (var i = 0; i < _questions.length && i < full.questions.length; i++) {
        _questions[i].applyKey(full.questions[i]);
      }
    } catch (e) {
      if (mounted) showSnack(context, 'Could not load the answer key: $e');
    }
    if (mounted) setState(() => _keyLoaded = true);
  }

  @override
  void initState() {
    super.initState();
    final c = widget.course;
    if (c == null) {
      _modules.add(_ModuleDraft());
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadKey(c));
    _title.text = c.title;
    _description.text = c.description;
    _instructor.text = c.instructor;
    _trainerEmail.text = c.trainerEmail;
    _audience.text = c.audience;
    _duration.text = '${c.durationHours}';
    _price.text = c.price.toStringAsFixed(2);
    _passing.text = '${c.passingScore}';
    _objectives.text = c.objectives.join('\n');
    _category = courseCategories.contains(c.category) ? c.category : courseCategories.first;
    _level = c.level;
    _status = c.status;
    for (final m in c.modules) {
      _modules.add(_ModuleDraft()
        ..title.text = m.title
        ..content.text = m.content
        ..minutes.text = '${m.minutes}'
        ..type = m.type);
    }
    for (final q in c.questions) {
      _questions.add(_QuestionDraft()
        ..question.text = q.question
        ..type = QuestionType.all.contains(q.type) ? q.type : QuestionType.single
        ..options.text = q.options.join(' | ')
        ..applyKey(q));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final course = Course(
      id: widget.course?.id ?? '',
      title: _title.text.trim(),
      category: _category,
      description: _description.text.trim(),
      instructor: _instructor.text.trim(),
      trainerEmail: _trainerEmail.text.trim().toLowerCase(),
      level: _level,
      audience: _audience.text.trim(),
      durationHours: double.tryParse(_duration.text) ?? 1,
      price: double.tryParse(_price.text) ?? 0,
      rating: widget.course?.rating ?? 4.8,
      status: _status,
      passingScore: int.tryParse(_passing.text) ?? 70,
      objectives: _objectives.text
          .split('\n')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      modules: [
        for (final m in _modules)
          CourseModule(
            title: m.title.text.trim(),
            type: m.type,
            content: m.content.text.trim(),
            minutes: int.tryParse(m.minutes.text) ?? 10,
          ),
      ],
      questions: [for (final q in _questions) q.build()],
    );
    try {
      await Db.saveCourse(course);
      if (!mounted) return;
      showSnack(context, 'Course saved.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, 'Save failed: $e');
      }
    }
  }

  String? _required(String? v) => (v ?? '').trim().isEmpty ? 'Required' : null;

  /// Inputs for the correct answer, which differ by question type.
  List<Widget> _answerFields(_QuestionDraft q) {
    Widget optionsField() => TextFormField(
          controller: q.options,
          decoration: const InputDecoration(
            labelText: 'Options, separated by |  (e.g. Listen | Interrupt | Ignore)',
          ),
          onChanged: (_) => setState(() {}),
          validator: (v) => _QuestionDraft.splitBar(v ?? '').length < 2
              ? 'Give at least two options'
              : null,
        );
    switch (q.type) {
      case QuestionType.trueFalse:
        return [
          DropdownButtonFormField<int>(
            initialValue: q.answer.clamp(0, 1),
            decoration: const InputDecoration(labelText: 'Correct answer'),
            items: const [
              DropdownMenuItem(value: 0, child: Text('True')),
              DropdownMenuItem(value: 1, child: Text('False')),
            ],
            onChanged: (v) => setState(() => q.answer = v!),
          ),
        ];
      case QuestionType.multi:
        return [
          optionsField(),
          const SizedBox(height: 12),
          TextFormField(
            controller: q.correctNumbers,
            decoration: const InputDecoration(
              labelText: 'Correct option numbers, comma separated (e.g. 1, 3)',
            ),
            validator: (v) {
              final n = _QuestionDraft.splitBar(q.options.text).length;
              final picks = _QuestionDraft.parseNumbers(v ?? '');
              if (picks.isEmpty) return 'Enter at least one option number';
              if (picks.any((p) => p < 0 || p >= n)) return 'Use numbers from 1 to $n';
              return null;
            },
          ),
        ];
      case QuestionType.short:
        return [
          TextFormField(
            controller: q.accepted,
            decoration: const InputDecoration(
              labelText: 'Accepted answers, separated by |  (case and spacing are ignored)',
            ),
            validator: (v) =>
                _QuestionDraft.splitBar(v ?? '').isEmpty ? 'Give at least one answer' : null,
          ),
        ];
      default:
        final n = _QuestionDraft.splitBar(q.options.text).length;
        final count = n < 2 ? 2 : n;
        return [
          optionsField(),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            key: ValueKey('ans${q.hashCode}$count'),
            initialValue: q.answer < count ? q.answer : 0,
            decoration: const InputDecoration(labelText: 'Correct option'),
            items: [
              for (var k = 0; k < count; k++)
                DropdownMenuItem(value: k, child: Text('Option ${k + 1}')),
            ],
            onChanged: (v) => setState(() => q.answer = v!),
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = !widget.trainerMode;
    return PageScaffold(
      title: widget.course == null ? 'New Course' : 'Edit Course',
      maxWidth: 900,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: yellow, foregroundColor: navy),
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.save),
            label: const Text('Save'),
          ),
        ),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Panel(
              child: Column(children: [
                TextFormField(
                  controller: _title,
                  enabled: admin,
                  decoration: const InputDecoration(labelText: 'Course title'),
                  validator: _required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                  validator: _required,
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: [
                        for (final c in courseCategories)
                          DropdownMenuItem(value: c, child: Text(c)),
                      ],
                      onChanged: admin ? (v) => setState(() => _category = v!) : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _level,
                      decoration: const InputDecoration(labelText: 'Level'),
                      items: [
                        for (final l in const ['Beginner', 'Intermediate', 'Advanced'])
                          DropdownMenuItem(value: l, child: Text(l)),
                      ],
                      onChanged: (v) => setState(() => _level = v!),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: TextFormField(
                      controller: _instructor,
                      decoration: const InputDecoration(labelText: 'Instructor name'),
                      validator: _required,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _trainerEmail,
                      enabled: admin,
                      decoration: const InputDecoration(labelText: 'Assigned trainer email'),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _audience,
                  decoration: const InputDecoration(labelText: 'Target audience'),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: TextFormField(
                      controller: _duration,
                      decoration: const InputDecoration(labelText: 'Duration (hours)'),
                      validator: (v) => double.tryParse(v ?? '') == null ? 'Number' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _price,
                      enabled: admin,
                      decoration: const InputDecoration(labelText: 'Price (RM, 0 = free)'),
                      validator: (v) => double.tryParse(v ?? '') == null ? 'Number' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _passing,
                      decoration: const InputDecoration(labelText: 'Pass mark (%)'),
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        return n == null || n < 0 || n > 100 ? '0 to 100' : null;
                      },
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: [
                    for (final s in const ['Draft', 'Published', 'Archived'])
                      DropdownMenuItem(value: s, child: Text(s)),
                  ],
                  onChanged: admin ? (v) => setState(() => _status = v!) : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _objectives,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Learning objectives (one per line)',
                    alignLabelWithHint: true,
                  ),
                ),
              ]),
            ),
            SectionTitle(
              'Modules',
              trailing: TextButton.icon(
                onPressed: () => setState(() => _modules.add(_ModuleDraft())),
                icon: const Icon(Icons.add),
                label: const Text('Add module'),
              ),
            ),
            for (var i = 0; i < _modules.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Panel(
                  child: Column(children: [
                    Row(children: [
                      Text('Module ${i + 1}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: navy)),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Remove module',
                        onPressed: () => setState(() => _modules.removeAt(i)),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ]),
                    Row(children: [
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: _modules[i].title,
                          decoration: const InputDecoration(labelText: 'Title'),
                          validator: _required,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _modules[i].type,
                          decoration: const InputDecoration(labelText: 'Type'),
                          items: const [
                            DropdownMenuItem(value: 'text', child: Text('Text')),
                            DropdownMenuItem(value: 'video', child: Text('Video')),
                            DropdownMenuItem(value: 'pdf', child: Text('PDF')),
                          ],
                          onChanged: (v) => setState(() => _modules[i].type = v!),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _modules[i].minutes,
                          decoration: const InputDecoration(labelText: 'Minutes'),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _modules[i].content,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Lesson content',
                        alignLabelWithHint: true,
                      ),
                    ),
                  ]),
                ),
              ),
            SectionTitle(
              'Quiz questions',
              trailing: TextButton.icon(
                onPressed: () => setState(() => _questions.add(_QuestionDraft())),
                icon: const Icon(Icons.add),
                label: const Text('Add question'),
              ),
            ),
            for (var i = 0; i < _questions.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Panel(
                  child: Column(children: [
                    Row(children: [
                      Text('Question ${i + 1}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: navy)),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Remove question',
                        onPressed: () => setState(() => _questions.removeAt(i)),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ]),
                    DropdownButtonFormField<String>(
                      key: ValueKey('type$i${_questions[i].type}'),
                      initialValue: _questions[i].type,
                      decoration: const InputDecoration(labelText: 'Question type'),
                      items: [
                        for (final t in QuestionType.all)
                          DropdownMenuItem(value: t, child: Text(QuestionType.labels[t]!)),
                      ],
                      onChanged: (v) => setState(() {
                        _questions[i].type = v!;
                        if (v == QuestionType.trueFalse && _questions[i].answer > 1) {
                          _questions[i].answer = 0;
                        }
                      }),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _questions[i].question,
                      decoration: const InputDecoration(labelText: 'Question'),
                      validator: _required,
                    ),
                    const SizedBox(height: 12),
                    ..._answerFields(_questions[i]),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _questions[i].explanation,
                      decoration: const InputDecoration(
                          labelText: 'Explanation (shown after submitting)'),
                    ),
                  ]),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: navy, padding: const EdgeInsets.all(18)),
              onPressed: _saving || !_keyLoaded ? null : _save,
              icon: const Icon(Icons.save),
              label: Text(_keyLoaded ? 'Save course' : 'Loading answer key…'),
            ),
          ],
        ),
      ),
    );
  }
}
