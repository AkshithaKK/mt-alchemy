import 'package:cloud_firestore/cloud_firestore.dart';

/// Marketing and editorial content managed from the admin Content tab:
/// impact stories, Insights articles, corporate/public programmes and
/// participant testimonials. Each model reads from a plain map so the
/// filtering logic can be unit tested without Firestore.

List<String> _strings(dynamic v) => List<String>.from(v ?? const []);
String _s(Map<String, dynamic> m, String k) => (m[k] ?? '') as String;
int _i(Map<String, dynamic> m, String k) => (m[k] as num?)?.toInt() ?? 0;

/// Filters offered on the Impact Stories page (Scope 4.27).
const impactFilters = [
  'Corporate',
  'Education',
  'Youth',
  'NGO',
  'Community',
  'Leadership',
  'Mindfulness',
  'Emotional Intelligence',
  'Team Building',
];

class ImpactStory {
  final String id;
  final String title;
  final String clientType;
  final String programme;
  final int participants;
  final String objective;
  final String activities;
  final String outcome;
  final String relatedService;
  final List<String> tags;
  final String imageUrl;
  final int order;

  const ImpactStory({
    this.id = '',
    required this.title,
    required this.clientType,
    required this.programme,
    required this.participants,
    required this.objective,
    required this.activities,
    required this.outcome,
    required this.relatedService,
    this.tags = const [],
    this.imageUrl = '',
    this.order = 0,
  });

  factory ImpactStory.fromMap(String id, Map<String, dynamic> m) => ImpactStory(
        id: id,
        title: _s(m, 'title'),
        clientType: _s(m, 'clientType'),
        programme: _s(m, 'programme'),
        participants: _i(m, 'participants'),
        objective: _s(m, 'objective'),
        activities: _s(m, 'activities'),
        outcome: _s(m, 'outcome'),
        relatedService: _s(m, 'relatedService'),
        tags: _strings(m['tags']),
        imageUrl: _s(m, 'imageUrl'),
        order: _i(m, 'order'),
      );

  factory ImpactStory.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) =>
      ImpactStory.fromMap(d.id, d.data() ?? {});

  Map<String, dynamic> toMap() => {
        'title': title,
        'clientType': clientType,
        'programme': programme,
        'participants': participants,
        'objective': objective,
        'activities': activities,
        'outcome': outcome,
        'relatedService': relatedService,
        'tags': tags,
        'imageUrl': imageUrl,
        'order': order,
      };
}

/// Search box + filter chip logic for the Impact Stories page.
List<ImpactStory> filterStories(
  List<ImpactStory> stories, {
  String query = '',
  String? filter,
}) {
  final q = query.trim().toLowerCase();
  return stories.where((s) {
    final tagOk = filter == null || s.tags.contains(filter) || s.clientType == filter;
    if (!tagOk) return false;
    if (q.isEmpty) return true;
    final haystack = [
      s.title,
      s.clientType,
      s.programme,
      s.objective,
      s.activities,
      s.outcome,
      s.relatedService,
      ...s.tags,
    ].join(' ').toLowerCase();
    return haystack.contains(q);
  }).toList();
}

/// Insights categories and content types (Scope 4.28).
const insightCategories = [
  'Emotional Intelligence',
  'Leadership',
  'Mindfulness',
  'Communication',
  'Workplace',
  'Personal Development',
  'Organizational Development',
];
const insightTypes = ['Article', 'Video', 'Guide', 'Resource'];

class Article {
  final String id;
  final String title;
  final String category;
  final String type;
  final String summary;
  final String body;
  final String author;
  final int readMinutes;
  final DateTime? publishedAt;

  const Article({
    this.id = '',
    required this.title,
    required this.category,
    this.type = 'Article',
    required this.summary,
    required this.body,
    this.author = 'MT Alchemy',
    this.readMinutes = 4,
    this.publishedAt,
  });

  factory Article.fromMap(String id, Map<String, dynamic> m) => Article(
        id: id,
        title: _s(m, 'title'),
        category: _s(m, 'category'),
        type: (m['type'] ?? 'Article') as String,
        summary: _s(m, 'summary'),
        body: _s(m, 'body'),
        author: (m['author'] ?? 'MT Alchemy') as String,
        readMinutes: (m['readMinutes'] as num?)?.toInt() ?? 4,
        publishedAt: (m['publishedAt'] as Timestamp?)?.toDate(),
      );

  factory Article.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) =>
      Article.fromMap(d.id, d.data() ?? {});

  Map<String, dynamic> toMap() => {
        'title': title,
        'category': category,
        'type': type,
        'summary': summary,
        'body': body,
        'author': author,
        'readMinutes': readMinutes,
        'publishedAt': publishedAt == null
            ? FieldValue.serverTimestamp()
            : Timestamp.fromDate(publishedAt!),
      };
}

class Programme {
  final String id;
  final String title;
  final String service;
  final String description;
  final List<String> objectives;
  final String audience;
  final String duration;
  final String participants;
  final String deliveryMode;
  final List<String> modules;
  final String trainer;

  /// 'Public' programmes have a fixed price per participant.
  /// 'Corporate' programmes are customised and priced on request.
  final String kind;
  final double price;
  final int order;

  const Programme({
    this.id = '',
    required this.title,
    required this.service,
    required this.description,
    this.objectives = const [],
    this.audience = '',
    this.duration = '',
    this.participants = '',
    this.deliveryMode = '',
    this.modules = const [],
    this.trainer = 'Mabel Tan KH',
    this.kind = 'Corporate',
    this.price = 0,
    this.order = 0,
  });

  bool get isPublic => kind == 'Public';

  factory Programme.fromMap(String id, Map<String, dynamic> m) => Programme(
        id: id,
        title: _s(m, 'title'),
        service: _s(m, 'service'),
        description: _s(m, 'description'),
        objectives: _strings(m['objectives']),
        audience: _s(m, 'audience'),
        duration: _s(m, 'duration'),
        participants: _s(m, 'participants'),
        deliveryMode: _s(m, 'deliveryMode'),
        modules: _strings(m['modules']),
        trainer: (m['trainer'] ?? 'Mabel Tan KH') as String,
        kind: (m['kind'] ?? 'Corporate') as String,
        price: (m['price'] as num?)?.toDouble() ?? 0,
        order: _i(m, 'order'),
      );

  factory Programme.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) =>
      Programme.fromMap(d.id, d.data() ?? {});

  Map<String, dynamic> toMap() => {
        'title': title,
        'service': service,
        'description': description,
        'objectives': objectives,
        'audience': audience,
        'duration': duration,
        'participants': participants,
        'deliveryMode': deliveryMode,
        'modules': modules,
        'trainer': trainer,
        'kind': kind,
        'price': price,
        'order': order,
      };
}

class Testimonial {
  final String id;
  final String quote;
  final String source;
  final String programme;
  final int order;

  const Testimonial({
    this.id = '',
    required this.quote,
    required this.source,
    this.programme = '',
    this.order = 0,
  });

  factory Testimonial.fromMap(String id, Map<String, dynamic> m) => Testimonial(
        id: id,
        quote: _s(m, 'quote'),
        source: _s(m, 'source'),
        programme: _s(m, 'programme'),
        order: _i(m, 'order'),
      );

  factory Testimonial.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) =>
      Testimonial.fromMap(d.id, d.data() ?? {});

  Map<String, dynamic> toMap() => {
        'quote': quote,
        'source': source,
        'programme': programme,
        'order': order,
      };
}
