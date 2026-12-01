import 'package:flutter/material.dart';

import '../dashboard/dashboards.dart';
import '../../theme.dart';
import 'site_widgets.dart';

class DashboardPage extends StatelessWidget {
  final String role;
  final ValueChanged<String> onNavigate;
  final VoidCallback onSignOut;

  const DashboardPage({
    super.key,
    required this.role,
    required this.onNavigate,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == 'Super Admin';
    final isEmployer = role == 'Employer';
    final isTrainer = role == 'Trainer';

    final title = isAdmin
        ? 'Administrator Dashboard'
        : isEmployer
        ? 'Employer Dashboard'
        : isTrainer
        ? 'Trainer Dashboard'
        : 'My Learning Dashboard';

    final subtitle = isAdmin
        ? 'Manage the MT Alchemy learning platform.'
        : isEmployer
        ? 'Explore learning solutions for your organisation.'
        : isTrainer
        ? 'Access learning resources and training tools.'
        : 'Continue your learning and discover new resources.';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [navy, blue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: yellow.withValues(alpha: 0.45)),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 20,
                  runSpacing: 18,
                  children: [
                    SizedBox(
                      width: 650,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'MT ALCHEMY  /  YOUR WORKSPACE',
                            style: TextStyle(
                              color: yellow,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.4,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              color: Colors.white70,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: yellow.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: yellow.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              'Account role: $role',
                              style: const TextStyle(
                                color: yellow,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: onSignOut,
                      style: FilledButton.styleFrom(
                        backgroundColor: yellow,
                        foregroundColor: navy,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                      ),
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Sign out'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              RoleDashboard(role: role, onNavigate: onNavigate),
              const SizedBox(height: 35),
              const SiteFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
