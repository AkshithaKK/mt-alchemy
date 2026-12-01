import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/ui.dart';
import 'site_data.dart';
import 'site_widgets.dart';

/// Service directory for corporates (Scope 4.5). The full directory is shown
/// to employer accounts, admins and visitors who chose "browsing as Employer";
/// individuals are pointed to coaching and courses instead.
class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return SingleChildScrollView(
      child: Column(
        children: [
          const PageBanner(
            image: 'assets/images/photo22.jpg',
            title: 'Services for Corporates',
            subtitle:
                'Programmes that build emotionally intelligent leaders and resilient '
                'workplace cultures.',
          ),
          if (!app.seesEmployerContent)
            _EmployerGate(app: app)
          else ...[
            SiteSection(
              child: Column(
                children: [
                  for (final s in serviceLines) _ServiceBlock(service: s),
                ],
              ),
            ),
            CtaBand(
              title: 'Not sure where to start?',
              text:
                  'Book a free 30-minute consultation. We will listen to what your teams '
                  'are dealing with and suggest a sensible first step.',
              button: 'Get a Free Consultation',
              onPressed: () => AppNav.go(context, 'Contact', arg: 'Corporate Training'),
            ),
          ],
          const SiteFooter(),
        ],
      ),
    );
  }
}

class _EmployerGate extends StatelessWidget {
  final AppState app;
  const _EmployerGate({required this.app});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      maxWidth: 760,
      child: Panel(
        child: Column(
          children: [
            const Icon(Icons.apartment_outlined, size: 52, color: brandPurple),
            const SizedBox(height: 14),
            const Text('This directory is for organisations',
                textAlign: TextAlign.center,
                style: TextStyle(color: navy, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Text(
              app.isLoggedIn
                  ? 'You are signed in as ${app.role}. Corporate services are shown to '
                      'employer accounts. Looking for personal growth? Try individual '
                      'coaching or our online courses.'
                  : 'Corporate services are shown to employers. Register your organisation, '
                      'or switch to employer view to look around first.',
              textAlign: TextAlign.center,
              style: const TextStyle(height: 1.7),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                if (!app.isLoggedIn) ...[
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: navy),
                    onPressed: () => AppNav.go(context, 'Register'),
                    icon: const Icon(Icons.business),
                    label: const Text('Register organisation'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => app.setBrowsingAs('Employer'),
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('Browse as employer'),
                  ),
                ],
                OutlinedButton.icon(
                  onPressed: () => AppNav.go(context, 'Individual Coaching'),
                  icon: const Icon(Icons.person_search_outlined),
                  label: const Text('Individual coaching'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceBlock extends StatelessWidget {
  final ServiceLine service;
  const _ServiceBlock({required this.service});

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 760;
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(service.name,
            style: const TextStyle(color: navy, fontSize: 21, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(service.about, style: const TextStyle(height: 1.75)),
        const SizedBox(height: 12),
        Text.rich(TextSpan(children: [
          const TextSpan(text: "Who it's for: ", style: TextStyle(fontWeight: FontWeight.bold)),
          TextSpan(text: service.whoFor),
        ])),
        const SizedBox(height: 12),
        const Text('Key objectives', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        TickList(service.objectives),
        const SizedBox(height: 6),
        Wrap(spacing: 10, runSpacing: 10, children: [
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: navy),
            onPressed: () => AppNav.go(context, 'Contact', arg: service.enquiryType),
            icon: const Icon(Icons.mail_outline),
            label: const Text('Enquire'),
          ),
          OutlinedButton(
            onPressed: () => AppNav.go(context, 'Corporate Programmes'),
            child: const Text('See programmes'),
          ),
        ]),
      ],
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: narrow
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _icon(),
              const SizedBox(height: 14),
              details,
            ])
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _icon(),
              const SizedBox(width: 24),
              Expanded(child: details),
            ]),
    );
  }

  Widget _icon() => Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: brandPurple.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(service.icon, color: brandPurple, size: 36),
      );
}
