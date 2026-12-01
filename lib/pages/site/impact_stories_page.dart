import 'package:flutter/material.dart';

import '../../models/content.dart';
import '../../services/firestore_service.dart';
import '../../widgets/ui.dart';
import 'content_widgets.dart';
import 'site_widgets.dart';

/// Searchable, filterable impact stories (Scope 4.27).
class ImpactStoriesPage extends StatefulWidget {
  final String? initialFilter;
  const ImpactStoriesPage({super.key, this.initialFilter});

  @override
  State<ImpactStoriesPage> createState() => _ImpactStoriesPageState();
}

class _ImpactStoriesPageState extends State<ImpactStoriesPage> {
  late final _stream = Db.impactStories();
  late String? _filter = widget.initialFilter;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const PageBanner(
            image: 'assets/images/photo24.jpg',
            title: 'Impact Stories',
            subtitle:
                'A selection of workshops from our portfolio: who we worked with, what we '
                'set out to do and what changed.',
          ),
          SiteSection(
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search by programme, audience or outcome',
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _filter == null,
                      onSelected: (_) => setState(() => _filter = null),
                    ),
                    for (final f in impactFilters)
                      ChoiceChip(
                        label: Text(f),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = _filter == f ? null : f),
                      ),
                  ],
                ),
                const SizedBox(height: 26),
                StreamView<List<ImpactStory>>(
                  stream: _stream,
                  builder: (context, stories) {
                    final shown = filterStories(stories, query: _query, filter: _filter);
                    final people = shown.fold<int>(0, (s, x) => s + x.participants);
                    return Column(
                      children: [
                        Text(
                          '${shown.length} ${shown.length == 1 ? 'story' : 'stories'} • '
                          '$people participants',
                          style: const TextStyle(color: Colors.black54),
                        ),
                        const SizedBox(height: 16),
                        if (shown.isEmpty)
                          const EmptyState(
                            icon: Icons.search_off,
                            title: 'No matching stories',
                            message: 'Try another filter or a different search word.',
                          )
                        else
                          Wrap(
                            spacing: 20,
                            runSpacing: 20,
                            alignment: WrapAlignment.center,
                            children: [
                              for (final s in shown) ImpactStoryCard(story: s),
                            ],
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          CtaBand(
            title: 'Want a story like this for your team?',
            text: 'Tell us who you work with and what you hope will change.',
            button: 'Start a conversation',
            onPressed: () => AppNav.go(context, 'Contact', arg: 'Corporate Training'),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }
}
