import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../theme.dart';

/// One unit of learning content inside a course.
/// [type] decides which viewer the course player uses (text, video, pdf).
class CourseModule {
  final String title;
  final String type;
  final String content;
  final int minutes;

  const CourseModule({
    required this.title,
    this.type = 'text',
    this.content = '',
    this.minutes = 10,
  });

  factory CourseModule.fromMap(Map<String, dynamic> m) => CourseModule(
        title: (m['title'] ?? '') as String,
        type: (m['type'] ?? 'text') as String,
        content: (m['content'] ?? '') as String,
        minutes: (m['minutes'] as num?)?.toInt() ?? 10,
      );

  Map<String, dynamic> toMap() =>
      {'title': title, 'type': type, 'content': content, 'minutes': minutes};
}

/// Question types supported by the assessment (Scope 4.14).
class QuestionType {
  static const single = 'single'; // multiple choice, one correct option
  static const trueFalse = 'trueFalse';
  static const multi = 'multi'; // multiple answer, all correct options
  static const short = 'short'; // short typed answer

  static const all = [single, trueFalse, multi, short];
  static const labels = {
    single: 'Multiple choice',
    trueFalse: 'True / false',
    multi: 'Multiple answer',
    short: 'Short answer',
  };
}

/// An assessment question.
///
/// The public part (question, type, options) is stored on the course
/// document. The answer key ([answer], [answers], [accepted], [explanation])
/// is stored separately in `courses/{id}/private/answerKey` so it cannot be
/// read from the public catalogue; see [Course.answerKeyMap].
///
/// Expected responses when marking:
/// single / trueFalse: `int` option index; multi: `Set<int>`; short: `String`.
class QuizQuestion {
  final String question;
  final String type;
  final List<String> options;
  final int answer;
  final List<int> answers;
  final List<String> accepted;
  final String explanation;

  const QuizQuestion({
    required this.question,
    this.type = QuestionType.single,
    this.options = const [],
    this.answer = 0,
    this.answers = const [],
    this.accepted = const [],
    this.explanation = '',
  });

  /// Options actually shown to the learner.
  List<String> get choices =>
      type == QuestionType.trueFalse ? const ['True', 'False'] : options;

  factory QuizQuestion.fromMap(Map<String, dynamic> m) => QuizQuestion(
        question: (m['question'] ?? '') as String,
        // Questions saved before types existed are single-choice.
        type: (m['type'] ?? QuestionType.single) as String,
        options: List<String>.from(m['options'] ?? const []),
        answer: (m['answer'] as num?)?.toInt() ?? 0,
        answers: [for (final x in (m['answers'] as List? ?? const [])) (x as num).toInt()],
        accepted: List<String>.from(m['accepted'] ?? const []),
        explanation: (m['explanation'] ?? '') as String,
      );

  /// Copy with the answer key fields taken from [key].
  QuizQuestion withKey(Map<String, dynamic> key) => QuizQuestion(
        question: question,
        type: type,
        options: options,
        answer: (key['answer'] as num?)?.toInt() ?? answer,
        answers: key['answers'] == null
            ? answers
            : [for (final x in key['answers'] as List) (x as num).toInt()],
        accepted: key['accepted'] == null ? accepted : List<String>.from(key['accepted']),
        explanation: (key['explanation'] ?? explanation) as String,
      );

  Map<String, dynamic> toPublicMap() => {
        'question': question,
        'type': type,
        'options': type == QuestionType.trueFalse ? const ['True', 'False'] : options,
      };

  Map<String, dynamic> toKeyMap() => {
        'answer': answer,
        'answers': answers,
        'accepted': accepted,
        'explanation': explanation,
      };

  Map<String, dynamic> toMap() => {...toPublicMap(), ...toKeyMap()};

  static String _normalise(String s) =>
      s.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ').replaceAll(RegExp(r'[.!?]$'), '');

  /// True when [response] has been given (used to enable Next / Submit).
  static bool isAnswered(Object? response) => switch (response) {
        null => false,
        Set<int> s => s.isNotEmpty,
        String s => s.trim().isNotEmpty,
        _ => true,
      };

  bool isCorrect(Object? response) {
    switch (type) {
      case QuestionType.multi:
        if (response is! Set<int>) return false;
        return response.length == answers.length && response.containsAll(answers);
      case QuestionType.short:
        if (response is! String || response.trim().isEmpty) return false;
        final given = _normalise(response);
        return accepted.any((a) => _normalise(a) == given);
      default:
        return response is int && response == answer;
    }
  }

  /// Human-readable correct answer for the review screen.
  String get correctAnswerText {
    switch (type) {
      case QuestionType.multi:
        return [for (final i in answers) if (i < choices.length) choices[i]].join(', ');
      case QuestionType.short:
        return accepted.isEmpty ? '-' : accepted.first;
      default:
        return answer < choices.length ? choices[answer] : '-';
    }
  }
}

/// Result of marking a quiz attempt.
class QuizResult {
  final int correct;
  final int total;
  final int passingScore;

  const QuizResult(this.correct, this.total, this.passingScore);

  int get percent => total == 0 ? 0 : (correct * 100 / total).round();
  bool get passed => percent >= passingScore;
}

/// Marks [answers], one response per question (null = unanswered). See
/// [QuizQuestion] for the response type each question type expects.
QuizResult gradeQuiz(
  List<QuizQuestion> questions,
  List<Object?> answers,
  int passingScore,
) {
  var correct = 0;
  for (var i = 0; i < questions.length; i++) {
    if (i < answers.length && questions[i].isCorrect(answers[i])) correct++;
  }
  return QuizResult(correct, questions.length, passingScore);
}

class Course {
  final String id;
  final String title;
  final String category;
  final String description;
  final String instructor;
  final String trainerEmail;
  final String level;
  final String audience;
  final double durationHours;
  final double price;
  final double rating;
  final String status; // Draft, Published, Archived
  final int passingScore;
  final List<String> objectives;
  final List<CourseModule> modules;
  final List<QuizQuestion> questions;

  const Course({
    this.id = '',
    required this.title,
    required this.category,
    this.description = '',
    this.instructor = '',
    this.trainerEmail = '',
    this.level = 'Beginner',
    this.audience = '',
    this.durationHours = 1,
    this.price = 0,
    this.rating = 4.8,
    this.status = 'Draft',
    this.passingScore = 70,
    this.objectives = const [],
    this.modules = const [],
    this.questions = const [],
  });

  IconData get icon => categoryVisual(category).icon;
  Color get color => categoryVisual(category).color;
  bool get isFree => price <= 0;

  factory Course.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    return Course(
      id: doc.id,
      title: (m['title'] ?? '') as String,
      category: (m['category'] ?? '') as String,
      description: (m['description'] ?? '') as String,
      instructor: (m['instructor'] ?? '') as String,
      trainerEmail: (m['trainerEmail'] ?? '') as String,
      level: (m['level'] ?? 'Beginner') as String,
      audience: (m['audience'] ?? '') as String,
      durationHours: (m['durationHours'] as num?)?.toDouble() ?? 1,
      price: (m['price'] as num?)?.toDouble() ?? 0,
      rating: (m['rating'] as num?)?.toDouble() ?? 4.8,
      status: (m['status'] ?? 'Draft') as String,
      passingScore: (m['passingScore'] as num?)?.toInt() ?? 70,
      objectives: List<String>.from(m['objectives'] ?? const []),
      modules: [
        for (final x in (m['modules'] as List? ?? const []))
          CourseModule.fromMap(Map<String, dynamic>.from(x as Map)),
      ],
      questions: [
        for (final x in (m['questions'] as List? ?? const []))
          QuizQuestion.fromMap(Map<String, dynamic>.from(x as Map)),
      ],
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'category': category,
        'description': description,
        'instructor': instructor,
        'trainerEmail': trainerEmail,
        'level': level,
        'audience': audience,
        'durationHours': durationHours,
        'price': price,
        'rating': rating,
        'status': status,
        'passingScore': passingScore,
        'objectives': objectives,
        'modules': modules.map((m) => m.toMap()).toList(),
        // Answers are deliberately left out; they live in the answer key doc.
        'questions': questions.map((q) => q.toPublicMap()).toList(),
      };

  /// Contents of `courses/{id}/private/answerKey`.
  Map<String, dynamic> answerKeyMap() => {
        'keys': questions.map((q) => q.toKeyMap()).toList(),
      };

  /// Copy of this course with the answer key merged into its questions.
  Course withAnswerKey(Map<String, dynamic>? key) {
    final keys = (key?['keys'] as List?) ?? const [];
    if (keys.isEmpty) return this;
    return Course(
      id: id,
      title: title,
      category: category,
      description: description,
      instructor: instructor,
      trainerEmail: trainerEmail,
      level: level,
      audience: audience,
      durationHours: durationHours,
      price: price,
      rating: rating,
      status: status,
      passingScore: passingScore,
      objectives: objectives,
      modules: modules,
      questions: [
        for (var i = 0; i < questions.length; i++)
          i < keys.length
              ? questions[i].withKey(Map<String, dynamic>.from(keys[i] as Map))
              : questions[i],
      ],
    );
  }
}
