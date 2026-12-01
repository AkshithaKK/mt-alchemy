import 'package:flutter/material.dart';

import '../../models/content.dart';
import '../../services/firestore_service.dart';
import '../../services/pdf_service.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import 'site_widgets.dart';

/// Corporate Programmes (Scope 4.8). Public programmes have a fixed price per
/// participant; corporate programmes are customised and quoted on request.
class ProgrammesPage extends StatefulWidget {
  const ProgrammesPage({super.key});

  @override
  State<ProgrammesPage> createState() => _ProgrammesPageState();
}

class _ProgrammesPageState extends State<ProgrammesPage> {
  late final _stream = Db.programmes();
  String _kind = 'All';

  Future<void> _brochure(Programme p) async {
    try {
      await PdfService.programmeBrochure(
        title: p.title,
        service: p.service,
        description: p.description,
        objectives: p.objectives,
        modules: p.modules,
        facts: programmeFacts(p),
        priceLine: p.isPublic
            ? '${money(p.price)} per participant'
            : 'Corporate programme: price on request. Ask us for a quote.',
      );
    } catch (e) {
      if (mounted) showSnack(context, 'Could not create the brochure: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const PageBanner(
            image: 'assets/images/photo23.jpg',
            title: 'Corporate Programmes',
            subtitle:
                'Browse ready-made programmes, then shape them around your workforce. '
                'Every programme can be adapted for different teams and demographics.',
          ),
          SiteSection(
            child: Column(
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final k in const ['All', 'Corporate', 'Public'])
                      ChoiceChip(
                        label: Text(k == 'All'
                            ? 'All programmes'
                            : k == 'Corporate'
                                ? 'Corporate (request a quote)'
                                : 'Public (fixed price)'),
                        selected: _kind == k,
                        onSelected: (_) => setState(() => _kind = k),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                StreamView<List<Programme>>(
                  stream: _stream,
                  builder: (context, all) {
                    final list = all.where((p) => _kind == 'All' || p.kind == _kind).toList();
                    if (list.isEmpty) {
                      return const EmptyState(
                        icon: Icons.event_note_outlined,
                        title: 'No programmes listed yet',
                        message: 'Programmes added in the admin portal will appear here.',
                      );
                    }
                    return Wrap(
                      spacing: 20,
                      runSpacing: 20,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final p in list)
                          ProgrammeCard(
                            programme: p,
                            onEnquire: () => AppNav.go(context, 'Contact',
                                arg: p.isPublic ? 'Individual Coaching' : 'Corporate Training'),
                            onBrochure: () => _brochure(p),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          CtaBand(
            title: 'Need something different?',
            text:
                'We regularly adapt programmes for mixed-generation teams, shift workers '
                'and multilingual groups. Tell us about your people.',
            button: 'Request a tailored programme',
            onPressed: () => AppNav.go(context, 'Contact', arg: 'Corporate Training'),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }
}

/// The fact rows shown on a programme card and in its brochure.
Map<String, String> programmeFacts(Programme p) => {
      'Target audience': p.audience,
      'Duration': p.duration,
      'Participants': p.participants,
      'Delivery mode': p.deliveryMode,
      'Trainer': p.trainer,
    }..removeWhere((_, v) => v.isEmpty);

class ProgrammeCard extends StatelessWidget {
  final Programme programme;
  final VoidCallback onEnquire;
  final VoidCallback onBrochure;

  const ProgrammeCard({
    super.key,
    required this.programme,
    required this.onEnquire,
    required this.onBrochure,
  });

  @override
  Widget build(BuildContext context) {
    final p = programme;
    final width = MediaQuery.sizeOf(context).width;
    return Container(
      width: width < 560 ? width - 48 : 500,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(p.service.toUpperCase(),
                    style: const TextStyle(
                        color: brandPurple,
                        fontSize: 10.5,
                        letterSpacing: 1,
                        fontWeight: FontWeight.bold)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (p.isPublic ? success : navy).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(p.isPublic ? 'Public programme' : 'Corporate programme',
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: p.isPublic ? success : navy)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(p.title,
              style: const TextStyle(color: navy, fontSize: 21, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(p.description, style: const TextStyle(height: 1.65)),
          const SizedBox(height: 14),
          for (final e in programmeFacts(p).entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text.rich(TextSpan(children: [
                TextSpan(
                    text: '${e.key}: ', style: const TextStyle(fontWeight: FontWeight.bold)),
                TextSpan(text: e.value),
              ])),
            ),
          if (p.objectives.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text('Learning objectives', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TickList(p.objectives),
          ],
          if (p.modules.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Modules: ${p.modules.join('  •  ')}',
                style: const TextStyle(color: Colors.black54, height: 1.5)),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  p.isPublic ? '${money(p.price)} / participant' : 'Request a Quote',
                  style: const TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: navy),
              onPressed: onEnquire,
              icon: const Icon(Icons.mail_outline),
              label: Text(p.isPublic ? 'Enquire to join' : 'Request a Quote'),
            ),
            OutlinedButton.icon(
              onPressed: onBrochure,
              icon: const Icon(Icons.download_outlined),
              label: const Text('Download brochure'),
            ),
          ]),
        ],
      ),
    );
  }
}
