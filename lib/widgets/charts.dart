import 'package:flutter/material.dart';

import '../services/report_service.dart';
import '../theme.dart';

/// Horizontal bar chart comparing departments on average progress and
/// completion rate. Built from plain widgets so it needs no chart package
/// and scales down to phone width.
class DepartmentChart extends StatelessWidget {
  final List<DepartmentStat> stats;
  const DepartmentChart({super.key, required this.stats});

  static const _progressColor = navy;
  static const _completionColor = Color(0xFFC49A3F);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(spacing: 18, runSpacing: 6, children: const [
          _Legend(color: _progressColor, label: 'Average progress'),
          _Legend(color: _completionColor, label: 'Completion rate'),
        ]),
        const SizedBox(height: 16),
        for (final d in stats)
          Semantics(
            label: '${d.department}: average progress ${d.avgProgress} percent, '
                'completion rate ${d.completionRate} percent, '
                '${d.assignments} assignments',
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(d.department,
                          style: const TextStyle(fontWeight: FontWeight.bold, color: navy)),
                    ),
                    Text(
                      '${d.assignments} assigned'
                      '${d.avgScore == null ? '' : ' • avg score ${d.avgScore}%'}',
                      style: const TextStyle(color: Colors.black54, fontSize: 12.5),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  _Bar(value: d.avgProgress, color: _progressColor),
                  const SizedBox(height: 4),
                  _Bar(value: d.completionRate, color: _completionColor),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  final int value;
  final Color color;
  const _Bar({required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
        child: Container(
          height: 14,
          decoration: BoxDecoration(
            color: borderColor,
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.centerLeft,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value / 100),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => FractionallySizedBox(
              widthFactor: v.clamp(0, 1),
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
            ),
          ),
        ),
      ),
      SizedBox(
        width: 48,
        child: Text('$value%',
            textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    ]);
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
      ]);
}
