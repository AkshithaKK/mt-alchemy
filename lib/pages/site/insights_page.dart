import 'package:flutter/material.dart';

import '../../models/content.dart';
import '../../services/firestore_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import 'site_widgets.dart';

IconData _typeIcon(String type) => switch (type) {
      'Video' => Icons.play_circle_outline,
      'Guide' => Icons.menu_book_outlined,
      'Resource' => Icons.download_for_offline_outlined,
      _ => Icons.article_outlined,
    };

/// Insights content hub (Scope 4.28): articles, videos, guides and resources.
class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  late final _stream = Db.articles();
  String? _category;
  String? _type;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const PageBanner(
            image: 'assets/images/photo19.jpg',
            title: 'Insights',
            subtitle:
                'Short reads, guides and resources on emotional intelligence, leadership '
                'and healthier workplaces.',
          ),
          SiteSection(
            child: Column(
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    ChoiceChip(
                      label: const Text('All topics'),
                      selected: _category == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    for (final c in insightCategories)
                      ChoiceChip(
                        label: Text(c),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = _category == c ? null : c),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    FilterChip(
                      label: const Text('All formats'),
                      selected: _type == null,
                      onSelected: (_) => setState(() => _type = null),
                    ),
                    for (final t in insightTypes)
                      FilterChip(
                        avatar: Icon(_typeIcon(t), size: 16),
                        label: Text('${t}s'),
                        selected: _type == t,
                        onSelected: (_) => setState(() => _type = _type == t ? null : t),
                      ),
                  ],
                ),
                const SizedBox(height: 26),
                StreamView<List<Article>>(
                  stream: _stream,
                  builder: (context, all) {
                    final list = all
                        .where((a) =>
                            (_category == null || a.category == _category) &&
                            (_type == null || a.type == _type))
                        .toList();
                    if (list.isEmpty) {
                      return EmptyState(
                        icon: _typeIcon(_type ?? 'Article'),
                        title: 'Nothing here yet',
                        message: _type == 'Video'
                            ? 'Video content is coming soon. In the meantime, try our articles and guides.'
                            : 'New content is added regularly. Try another topic or format.',
                      );
                    }
                    return Wrap(
                      spacing: 20,
                      runSpacing: 20,
                      alignment: WrapAlignment.center,
                      children: [for (final a in list) _ArticleCard(article: a)],
                    );
                  },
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

class _ArticleCard extends StatelessWidget {
  final Article article;
  const _ArticleCard({required this.article});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return SizedBox(
      width: width < 400 ? width - 48 : 340,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ArticlePage(article: article)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(_typeIcon(article.type), color: brandPurple, size: 20),
                  const SizedBox(width: 6),
                  Text('${article.type.toUpperCase()}  •  ${article.category}',
                      style: const TextStyle(
                          color: brandPurple, fontSize: 11, fontWeight: FontWeight.bold)),
                ]),
                const SizedBox(height: 10),
                Text(article.title,
                    style: const TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(article.summary, style: const TextStyle(color: Colors.black54, height: 1.6)),
                const SizedBox(height: 12),
                Text('${article.readMinutes} min read  •  ${shortDate(article.publishedAt)}',
                    style: const TextStyle(color: Colors.black45, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ArticlePage extends StatelessWidget {
  final Article article;
  const ArticlePage({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Insights',
      maxWidth: 760,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${article.type.toUpperCase()}  •  ${article.category}',
              style: const TextStyle(color: brandPurple, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Semantics(
            header: true,
            child: Text(article.title,
                style: const TextStyle(color: navy, fontSize: 30, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 8),
          Text(
              '${article.author}  •  ${shortDate(article.publishedAt)}  •  '
              '${article.readMinutes} min read',
              style: const TextStyle(color: Colors.black54)),
          const Divider(height: 36),
          for (final para in article.body.split('\n\n')) Para(para),
          const SizedBox(height: 24),
          Panel(
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Want to go further?',
                    style: TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 16)),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: navy),
                  onPressed: () => AppNav.go(context, 'Upskilling'),
                  child: const Text('Browse courses'),
                ),
                OutlinedButton(
                  onPressed: () => AppNav.go(context, 'Contact'),
                  child: const Text('Talk to us'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
