/// Pure calculations behind the employer's learning report, kept separate
/// from the UI so they can be unit tested.
library;

/// One employee-course assignment line in the report.
typedef ReportLine = ({
  String employee,
  String department,
  String course,
  int progress,
  String status,
  bool completed,
  int? score,
});

class DepartmentStat {
  final String department;
  final int assignments;
  final int completed;
  final int avgProgress;
  final int? avgScore;

  const DepartmentStat({
    required this.department,
    required this.assignments,
    required this.completed,
    required this.avgProgress,
    this.avgScore,
  });

  int get completionRate => assignments == 0 ? 0 : (completed * 100 / assignments).round();
}

/// Groups [lines] by department, sorted by completion rate (best first) and
/// then by name so the order is stable.
List<DepartmentStat> departmentStats(Iterable<ReportLine> lines) {
  final groups = <String, List<ReportLine>>{};
  for (final l in lines) {
    groups.putIfAbsent(l.department.isEmpty ? 'Unassigned' : l.department, () => []).add(l);
  }
  final stats = [
    for (final e in groups.entries)
      DepartmentStat(
        department: e.key,
        assignments: e.value.length,
        completed: e.value.where((l) => l.completed).length,
        avgProgress:
            (e.value.fold<int>(0, (s, l) => s + l.progress) / e.value.length).round(),
        avgScore: () {
          final scores = e.value.map((l) => l.score).whereType<int>().toList();
          return scores.isEmpty
              ? null
              : (scores.reduce((a, b) => a + b) / scores.length).round();
        }(),
      ),
  ];
  stats.sort((a, b) {
    final byRate = b.completionRate.compareTo(a.completionRate);
    return byRate != 0 ? byRate : a.department.compareTo(b.department);
  });
  return stats;
}

const reportCsvHeader = ['Employee', 'Department', 'Course', 'Progress (%)', 'Status', 'Score (%)'];

List<List<Object?>> reportCsvRows(Iterable<ReportLine> lines) => [
      for (final l in lines)
        [
          l.employee,
          l.department,
          l.course,
          l.progress,
          l.status,
          l.score ?? '',
        ],
    ];
