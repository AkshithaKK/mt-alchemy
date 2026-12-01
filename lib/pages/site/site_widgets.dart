import 'package:flutter/material.dart';

import '../../models/course.dart';
import '../../theme.dart';

class FloatingIcon extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color color;

  const FloatingIcon({
    super.key,
    required this.icon,
    required this.size,
    required this.color,
  });

  @override
  State<FloatingIcon> createState() => _FloatingIconState();
}

class _FloatingIconState extends State<FloatingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _floatAnimation = Tween<double>(begin: -7, end: 7).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _floatAnimation,
      child: Icon(widget.icon, size: widget.size, color: widget.color),
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _floatAnimation.value),
        child: child,
      ),
    );
  }
}

// -------------------- REUSABLE WIDGETS --------------------

/// Page header. With [image] (an asset path) the photo fills the banner
/// behind a dark navy overlay so the white text stays readable.
class PageBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? image;

  const PageBanner({
    super.key,
    required this.title,
    required this.subtitle,
    this.image,
  });

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: image == null ? 48 : (narrow ? 60 : 90)),
      decoration: BoxDecoration(
        gradient: image == null
            ? const LinearGradient(
                colors: [navy, blue, yellow],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              )
            : null,
        image: image == null
            ? null
            : DecorationImage(
                image: AssetImage(image!),
                fit: BoxFit.cover,
                colorFilter: const ColorFilter.mode(Color(0xB30B1426), BlendMode.darken),
              ),
      ),
      child: Column(
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: narrow ? 28 : 34,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 15,
                height: 1.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;

  const SectionHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Text(
            eyebrow,
            style: const TextStyle(
              color: purple,
              fontWeight: FontWeight.bold,
              fontSize: 11,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: navy,
              fontWeight: FontWeight.w800,
              fontSize: 28,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54, height: 1.6),
          ),
        ],
      ),
    );
  }
}

class FeatureCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback? onTap;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    this.onTap,
  });

  @override
  State<FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<FeatureCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onTap == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        width: 285,
        transform: Matrix4.translationValues(0, _hovering ? -7 : 0, 0),
        child: Card(
          elevation: _hovering ? 9 : 0,
          shadowColor: widget.color.withValues(alpha: 0.18),
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: _hovering
                  ? widget.color.withValues(alpha: 0.35)
                  : const Color(0xFFE7EAF2),
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.all(23),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: widget.color.withValues(
                        alpha: _hovering ? 0.18 : 0.10,
                      ),
                      borderRadius: BorderRadius.circular(_hovering ? 19 : 15),
                    ),
                    child: Icon(widget.icon, color: widget.color, size: 28),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    widget.title,
                    style: const TextStyle(
                      color: navy,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.description,
                    style: const TextStyle(
                      color: Colors.black54,
                      height: 1.7,
                    ),
                  ),
                  if (widget.onTap != null) ...[
                    const SizedBox(height: 15),
                    const Row(
                      children: [
                        Text(
                          'Explore',
                          style: TextStyle(
                            color: purple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_forward, color: purple, size: 17),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Photo shown on course cards for each learning category.
String courseImage(String category) {
  switch (category) {
    case 'Emotional Intelligence':
      return 'assets/images/photo5.jpg';
    case 'Mindfulness':
      return 'assets/images/photo6.jpg';
    case 'Leadership':
      return 'assets/images/photo7.jpg';
    case 'Communication':
      return 'assets/images/photo8.jpg';
    case 'Team Effectiveness':
      return 'assets/images/photo9.jpg';
    case 'Workplace Well-being':
      return 'assets/images/photo10.jpg';
    case 'Personal Development':
      return 'assets/images/photo11.jpg';
    case 'Organizational Development':
      return 'assets/images/photo12.jpg';
    default:
      return 'assets/images/learning.jpg';
  }
}

class CourseCard extends StatefulWidget {
  final Course course;
  final VoidCallback onTap;

  const CourseCard({
    super.key,
    required this.course,
    required this.onTap,
  });

  @override
  State<CourseCard> createState() => _CourseCardState();
}

class _CourseCardState extends State<CourseCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final course = widget.course;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        width: 285,
        transform: Matrix4.translationValues(0, _hovering ? -7 : 0, 0),
        child: Card(
          elevation: _hovering ? 9 : 0,
          shadowColor: course.color.withValues(alpha: 0.18),
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: _hovering
                  ? course.color.withValues(alpha: 0.35)
                  : const Color(0xFFE5E8F0),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 150,
                width: double.infinity,
                child: ClipRect(
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 300),
                    scale: _hovering ? 1.06 : 1.0,
                    child: Image.asset(
                      courseImage(course.category),
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => Container(
                        color: course.color.withValues(alpha: 0.10),
                        child: Icon(course.icon, color: course.color, size: 55),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.category.toUpperCase(),
                      style: const TextStyle(
                        color: purple,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      course.title,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (course.instructor.isNotEmpty)
                      Text('with ${course.instructor}',
                          style: const TextStyle(color: Colors.black54, fontSize: 12.5)),
                    const SizedBox(height: 9),
                    Text(
                      course.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black54,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        _Meta(Icons.schedule, _hours(course.durationHours)),
                        _Meta(Icons.view_module_outlined, '${course.modules.length} modules'),
                        _Meta(Icons.signal_cellular_alt, course.level),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Color(0xFFE0A526), size: 18),
                        const SizedBox(width: 3),
                        Text(course.rating.toStringAsFixed(1),
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        const Spacer(),
                        Text(
                          course.isFree ? 'Free' : 'RM ${course.price.toStringAsFixed(0)}',
                          style: const TextStyle(
                              color: navy, fontWeight: FontWeight.w800, fontSize: 17),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: widget.onTap,
                        child: const Text('View Course'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _hours(double h) {
  if (h < 1) return '${(h * 60).round()} min';
  final whole = h == h.roundToDouble();
  return '${whole ? h.toInt() : h} hr${h == 1 ? '' : 's'}';
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Meta(this.icon, this.text);

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.black45),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontSize: 12.5, color: Colors.black87)),
        ],
      );
}

/// Centred, width-limited block used by the content pages.
class SiteSection extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsets padding;
  final Color? background;

  const SiteSection({
    super.key,
    required this.child,
    this.maxWidth = 1100,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: background,
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}

/// Left-aligned heading for a block of copy.
class BlockTitle extends StatelessWidget {
  final String eyebrow;
  final String title;
  const BlockTitle(this.title, {super.key, this.eyebrow = ''});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow.isNotEmpty) ...[
          Text(eyebrow.toUpperCase(),
              style: const TextStyle(
                  color: brandPurple,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  letterSpacing: 2)),
          const SizedBox(height: 8),
        ],
        Semantics(
          header: true,
          child: Text(title,
              style: const TextStyle(color: navy, fontSize: 26, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

/// Body paragraph with comfortable line height.
class Para extends StatelessWidget {
  final String text;
  const Para(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(text, style: const TextStyle(fontSize: 15.5, height: 1.8)),
      );
}

/// Simple ticked list.
class TickList extends StatelessWidget {
  final List<String> items;
  final IconData icon;
  final Color color;
  const TickList(this.items,
      {super.key, this.icon = Icons.check_circle_outline, this.color = success});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final i in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 19, color: color),
                const SizedBox(width: 10),
                Expanded(child: Text(i, style: const TextStyle(height: 1.5))),
              ],
            ),
          ),
      ],
    );
  }
}

/// Full-width call to action band.
class CtaBand extends StatelessWidget {
  final String title;
  final String text;
  final String button;
  final VoidCallback onPressed;
  final bool dark;

  const CtaBand({
    super.key,
    required this.title,
    required this.text,
    required this.button,
    required this.onPressed,
    this.dark = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = dark ? Colors.white : navy;
    return SiteSection(
      background: dark ? navy : const Color(0xFFF3E7C8),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Wrap(
        spacing: 25,
        runSpacing: 20,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(color: fg, fontWeight: FontWeight.bold, fontSize: 26)),
                const SizedBox(height: 10),
                Text(text,
                    style: TextStyle(
                        height: 1.7, color: dark ? Colors.white70 : Colors.black87)),
              ],
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: dark ? yellow : navy,
              foregroundColor: dark ? navy : Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
            ),
            onPressed: onPressed,
            child: Text(button),
          ),
        ],
      ),
    );
  }
}

/// Card with an icon, title and a few lines of text; used for challenge and
/// solution grids.
class InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final Color color;
  final double width;

  const InfoTile({
    super.key,
    required this.icon,
    required this.title,
    this.text = '',
    this.color = brandPurple,
    this.width = 250,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 10),
          Text(title,
              style: const TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 16)),
          if (text.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(text, style: const TextStyle(color: Colors.black54, height: 1.55)),
          ],
        ],
      ),
    );
  }
}

class ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const ServiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return FeatureCard(
      icon: icon,
      title: title,
      description: text,
      color: purple,
    );
  }
}

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF0D1C38),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 30),
      child: const Column(
        children: [
          Icon(Icons.auto_awesome, color: yellow, size: 30),
          SizedBox(height: 12),
          Text(
            'MT ALCHEMY',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              fontSize: 17,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Consultancy • Training • Organizational Development',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
          SizedBox(height: 18),
          Text(
            'WhatsApp +6011-7239 9249   |   mabeltan.alchemy@gmail.com',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 12.5),
          ),
          SizedBox(height: 10),
          Text(
            '© 2026 MT Alchemy, operated by Kaedae Event Management',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
