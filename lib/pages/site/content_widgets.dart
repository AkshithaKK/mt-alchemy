import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/content.dart';
import '../../services/firestore_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';

/// Visual for an impact story's client type.
({IconData icon, Color color}) clientVisual(String clientType) {
  switch (clientType) {
    case 'Corporate':
      return (icon: Icons.business_center_outlined, color: navy);
    case 'Education':
      return (icon: Icons.school_outlined, color: brandPurple);
    case 'Youth':
      return (icon: Icons.emoji_people_outlined, color: Color(0xFF9C6B10));
    case 'NGO':
      return (icon: Icons.volunteer_activism_outlined, color: success);
    case 'Community':
      return (icon: Icons.diversity_1_outlined, color: Color(0xFF2E7D5B));
    default:
      return (icon: Icons.auto_awesome, color: blue);
  }
}

/// Card summarising one impact story. [compact] hides the detail rows.
class ImpactStoryCard extends StatelessWidget {
  final ImpactStory story;
  final bool compact;
  final double width;

  const ImpactStoryCard({
    super.key,
    required this.story,
    this.compact = false,
    this.width = 340,
  });

  @override
  Widget build(BuildContext context) {
    final v = clientVisual(story.clientType);
    Widget row(String label, String text) => Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(),
                  style: const TextStyle(
                      fontSize: 10.5,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.bold,
                      color: Colors.black45)),
              const SizedBox(height: 3),
              Text(text, style: const TextStyle(height: 1.55)),
            ],
          ),
        );
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: compact ? 90 : 110,
            width: double.infinity,
            color: v.color.withValues(alpha: 0.10),
            child: story.imageUrl.isNotEmpty
                ? Image.network(story.imageUrl,
                    fit: BoxFit.cover,
                    semanticLabel: story.title,
                    errorBuilder: (_, _, _) => Icon(v.icon, color: v.color, size: 44))
                : Stack(
                    children: [
                      Center(child: Icon(v.icon, color: v.color, size: 44)),
                      Positioned(
                        right: 14,
                        bottom: 10,
                        child: Text('${story.participants} participants',
                            style: TextStyle(
                                color: v.color, fontWeight: FontWeight.w800, fontSize: 13)),
                      ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${story.clientType.toUpperCase()}  •  ${story.programme}',
                    style: const TextStyle(
                        color: brandPurple,
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8)),
                const SizedBox(height: 8),
                Text(story.title,
                    style: const TextStyle(
                        color: navy, fontSize: 17, fontWeight: FontWeight.bold)),
                if (compact) ...[
                  const SizedBox(height: 8),
                  Text(story.outcome,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black54, height: 1.55)),
                ] else ...[
                  row('Objective', story.objective),
                  row('Activities', story.activities),
                  row('Outcome', story.outcome),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Chip(
                        visualDensity: VisualDensity.compact,
                        avatar: const Icon(Icons.link, size: 16),
                        label: Text(story.relatedService, style: const TextStyle(fontSize: 12)),
                      ),
                      for (final t in story.tags)
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(t, style: const TextStyle(fontSize: 12)),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Auto-advancing carousel of impact stories for the home page.
class ImpactCarousel extends StatefulWidget {
  final List<ImpactStory> stories;
  final VoidCallback onSeeAll;
  const ImpactCarousel({super.key, required this.stories, required this.onSeeAll});

  @override
  State<ImpactCarousel> createState() => _ImpactCarouselState();
}

class _ImpactCarouselState extends State<ImpactCarousel> {
  final _controller = PageController(viewportFraction: 0.92);
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _go(_index + 1));
  }

  void _go(int i) {
    if (!_controller.hasClients || widget.stories.isEmpty) return;
    final next = i % widget.stories.length;
    _controller.animateToPage(next,
        duration: const Duration(milliseconds: 550), curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stories = widget.stories;
    if (stories.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        SizedBox(
          height: 300,
          child: PageView.builder(
            controller: _controller,
            itemCount: stories.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) {
              final s = stories[i];
              final v = clientVisual(s.clientType);
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Container(
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    children: [
                      if (MediaQuery.sizeOf(context).width > 700) ...[
                        Container(
                          width: 150,
                          height: double.infinity,
                          decoration: BoxDecoration(
                            color: v.color.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(v.icon, color: yellow, size: 40),
                              const SizedBox(height: 10),
                              Text('${s.participants}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 34,
                                      fontWeight: FontWeight.w900)),
                              const Text('participants',
                                  style: TextStyle(color: Colors.white70)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 26),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${s.clientType.toUpperCase()}  •  ${s.programme}',
                                style: const TextStyle(
                                    color: yellow,
                                    fontSize: 11,
                                    letterSpacing: 1,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            Text(s.title,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            Text(s.outcome,
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white70, height: 1.65)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Previous story',
              onPressed: () => _go(_index - 1 + stories.length),
              icon: const Icon(Icons.chevron_left, color: Colors.white),
            ),
            for (var i = 0; i < stories.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _index ? 18 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == _index ? yellow : Colors.white38,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            IconButton(
              tooltip: 'Next story',
              onPressed: () => _go(_index + 1),
              icon: const Icon(Icons.chevron_right, color: Colors.white),
            ),
          ],
        ),
        TextButton.icon(
          onPressed: widget.onSeeAll,
          icon: const Icon(Icons.arrow_forward, color: yellow),
          label: const Text('Browse all impact stories', style: TextStyle(color: yellow)),
        ),
      ],
    );
  }
}

/// Grid of participant quotes. Pass [programme] to show only matching ones.
class TestimonialGrid extends StatefulWidget {
  final int limit;
  final String? programme;
  const TestimonialGrid({super.key, this.limit = 3, this.programme});

  @override
  State<TestimonialGrid> createState() => _TestimonialGridState();
}

class _TestimonialGridState extends State<TestimonialGrid> {
  late final _stream = Db.testimonials();

  @override
  Widget build(BuildContext context) {
    return StreamView<List<Testimonial>>(
      stream: _stream,
      builder: (context, all) {
        final list = all
            .where((t) => widget.programme == null || t.programme == widget.programme)
            .take(widget.limit)
            .toList();
        if (list.isEmpty) return const SizedBox.shrink();
        return Wrap(
          spacing: 18,
          runSpacing: 18,
          alignment: WrapAlignment.center,
          children: [
            for (final t in list)
              Container(
                width: 330,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.format_quote_rounded, color: yellow, size: 34),
                    const SizedBox(height: 6),
                    Text(t.quote,
                        style: const TextStyle(
                            height: 1.65, fontSize: 15, fontStyle: FontStyle.italic)),
                    const SizedBox(height: 14),
                    Text(t.source,
                        style: const TextStyle(color: navy, fontWeight: FontWeight.bold)),
                    if (t.programme.isNotEmpty)
                      Text(t.programme,
                          style: const TextStyle(color: Colors.black54, fontSize: 12.5)),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
