import 'package:flutter/material.dart';

/// One of MT Alchemy's six service lines. Copy is written for this site,
/// based on the service descriptions in the company profile.
class ServiceLine {
  final String name;
  final IconData icon;
  final String summary;
  final String about;
  final String whoFor;
  final List<String> objectives;
  final String enquiryType;

  const ServiceLine({
    required this.name,
    required this.icon,
    required this.summary,
    required this.about,
    required this.whoFor,
    required this.objectives,
    this.enquiryType = 'Corporate Training',
  });
}

const serviceLines = [
  ServiceLine(
    name: 'Organization Well-being Assessment',
    icon: Icons.monitor_heart_outlined,
    summary: 'Find out how your people are really doing before burnout shows up in turnover.',
    about:
        'We combine an anonymous survey, small focus groups and leadership '
        'interviews to build an honest picture of engagement, stress and '
        'culture. You receive a plain-language report and a short list of '
        'priorities rather than a thick binder.',
    whoFor: 'HR teams and leadership groups who want evidence before they invest in training.',
    objectives: [
      'Measure engagement, stress and burnout risk',
      'Understand the causes behind the numbers',
      'Agree practical priorities for retention and well-being',
    ],
  ),
  ServiceLine(
    name: 'Emotional Intelligence & Mindfulness',
    icon: Icons.self_improvement,
    summary: 'Move people from reacting under stress to responding with focus.',
    about:
        'Experiential sessions that help staff notice what they feel, settle '
        'their nervous system and choose a considered response. Participants '
        'leave with short practices they can use at their desk, not just on a '
        'retreat.',
    whoFor: 'Any team facing heavy workload, change or customer pressure.',
    objectives: [
      'Recognise emotional triggers early',
      'Use simple routines to lower day-to-day stress',
      'Make clearer decisions under pressure',
    ],
  ),
  ServiceLine(
    name: 'Leadership & Communication',
    icon: Icons.record_voice_over_outlined,
    summary: 'Develop leaders who listen, give honest feedback and lift team performance.',
    about:
        'Programmes for new and experienced managers built around real '
        'situations: feedback conversations, conflict, motivating a tired '
        'team and leading through uncertainty. We focus on empathy as a '
        'practical leadership skill.',
    whoFor: 'Team leads, supervisors and managers at every level.',
    objectives: [
      'Hold feedback and conflict conversations with confidence',
      'Coach team members instead of only instructing them',
      'Build trust that improves team results',
    ],
    enquiryType: 'Leadership Development',
  ),
  ServiceLine(
    name: 'Team Building & Team Effectiveness',
    icon: Icons.diversity_3_outlined,
    summary: 'Strengthen trust and collaboration so teams cope well with pressure together.',
    about:
        'Activities chosen to reveal how a team actually works, followed by '
        'facilitated debriefs so the insight carries back into the office. '
        'Fun is part of it, but the goal is better day-to-day teamwork.',
    whoFor: 'Intact teams, new teams and cross-department groups.',
    objectives: [
      'Build trust across roles and departments',
      'Practise shared problem solving',
      'Agree working norms the whole team owns',
    ],
    enquiryType: 'Team Development',
  ),
  ServiceLine(
    name: 'CSR & ESG',
    icon: Icons.volunteer_activism_outlined,
    summary: 'Connect your workforce with community causes that reflect your values.',
    about:
        'We design and facilitate community engagement days with local '
        'partners, and build in reflection so staff see how the work links to '
        'their own sense of purpose and to your ESG goals.',
    whoFor: 'Organisations with CSR commitments or ESG reporting needs.',
    objectives: [
      'Create meaningful community engagement',
      'Support ESG goals with a real activity',
      'Grow pride and belonging in the workforce',
    ],
    enquiryType: 'Partnership',
  ),
  ServiceLine(
    name: 'Customized Programmes',
    icon: Icons.tune,
    summary: 'Programmes shaped around your workforce and the change you are facing.',
    about:
        'Mixed generations, shift teams, multilingual groups or a merger in '
        'progress: we start with a discovery conversation and design the '
        'format, content and follow-up around your people.',
    whoFor: 'Any organisation whose needs do not fit an off-the-shelf workshop.',
    objectives: [
      'Address the specific challenge you have',
      'Fit delivery to your people and schedule',
      'Review what changed afterwards',
    ],
  ),
];

/// Workplace challenges named in the company profile.
const orgChallenges = [
  (Icons.local_fire_department_outlined, 'Employee burnout'),
  (Icons.trending_up, 'Rising stress levels'),
  (Icons.link_off, 'Communication breakdowns'),
  (Icons.flash_on_outlined, 'Team conflicts'),
  (Icons.person_off_outlined, 'Leadership gaps'),
  (Icons.battery_2_bar, 'Low employee engagement'),
  (Icons.logout, 'High turnover'),
];

/// Solution areas for the Organizations page.
const orgSolutions = [
  (Icons.groups_outlined, 'Leadership Development'),
  (Icons.psychology_alt_outlined, 'Emotional Intelligence'),
  (Icons.diversity_3_outlined, 'Team Effectiveness'),
  (Icons.forum_outlined, 'Communication'),
  (Icons.spa_outlined, 'Workplace Well-being'),
  (Icons.account_tree_outlined, 'Organizational Development'),
  (Icons.volunteer_activism_outlined, 'CSR & ESG'),
  (Icons.tune, 'Customized Training'),
];
