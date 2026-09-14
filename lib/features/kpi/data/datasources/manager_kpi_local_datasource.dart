import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';

class ManagerKpiLocalDataSource {
  ManagerKpiLocalDataSource() {
    _seed();
  }

  final List<ManagerKpiEmployee> _employees = [];

  void _seed() {
    final names = <(String, String, String, String)>[
      ('e1', 'admin', 'Administration', 'Admin'),
      ('e2', 'abdelrahman', 'Engineering', 'Developer'),
      ('e3', 'ahmed', 'Engineering', 'Team Lead'),
      ('e4', 'moustafa', 'Sales', 'Sales Executive'),
      ('e5', 'khaled', 'Operations', 'Operations Manager'),
      ('e6', 'mahmoud seifelden', 'HR', 'HR Specialist'),
      ('e7', 'sara', 'Marketing', 'Marketing Specialist'),
      ('e8', 'omar', 'Engineering', 'Developer'),
    ];

    for (final (id, name, dept, position) in names) {
      _employees.add(
        ManagerKpiEmployee(
          id: id,
          name: name,
          department: dept,
          position: position,
          scores: [
            _score(
              id: '$id-s1',
              name: 'Attendance Performance',
              start: DateTime(2026, 8, 1),
              end: DateTime(2026, 8, 31),
              status: 'Pending Manager',
              confirmed: false,
              withManager: false,
            ),
            _score(
              id: '$id-s2',
              name: 'Working Time',
              start: DateTime(2026, 7, 1),
              end: DateTime(2026, 7, 31),
              status: 'Confirmed',
              confirmed: true,
              withManager: true,
            ),
            _score(
              id: '$id-s3',
              name: 'General KPI',
              start: DateTime(2026, 6, 1),
              end: DateTime(2026, 6, 30),
              status: 'Confirmed',
              confirmed: true,
              withManager: true,
            ),
          ],
        ),
      );
    }
  }

  ManagerKpiScore _score({
    required String id,
    required String name,
    required DateTime start,
    required DateTime end,
    required String status,
    required bool confirmed,
    required bool withManager,
  }) {
    final attrs = [
      ManagerKpiAttribute(
        id: '$id-a1',
        name: 'Attendance',
        description: 'On-time attendance rate',
        weight: 300,
        minAcceptedScore: 225,
        employeeScore: withManager ? 270 : 250,
        employeeScorePercent: withManager ? 90.0 : 83.3,
        employeeComment: withManager ? 'Good month' : '',
        managerScore: withManager ? 280 : null,
        managerScorePercent: withManager ? 93.3 : 0.0,
        managerComment: withManager ? 'Approved' : '',
      ),
      ManagerKpiAttribute(
        id: '$id-a2',
        name: 'Productivity',
        description: '',
        weight: 150,
        minAcceptedScore: 100,
        employeeScore: withManager ? 140 : 120,
        employeeScorePercent: withManager ? 93.3 : 80.0,
        employeeComment: '',
        managerScore: withManager ? 135 : null,
        managerScorePercent: withManager ? 90.0 : 0.0,
        managerComment: withManager ? '' : '',
      ),
      ManagerKpiAttribute(
        id: '$id-a3',
        name: 'Quality',
        weight: 150,
        minAcceptedScore: 100,
        employeeScore: withManager ? 130 : 110,
        employeeScorePercent: withManager ? 86.7 : 73.3,
        managerScore: withManager ? 140 : null,
        managerScorePercent: withManager ? 93.3 : 0.0,
      ),
    ];

    final cats = [
      ManagerKpiCategory(
        id: '$id-c1',
        name: 'General',
        totalWeight: 300,
        attributes: [attrs[0]],
      ),
      ManagerKpiCategory(
        id: '$id-c2',
        name: 'Teamwork',
        totalWeight: 150,
        attributes: [attrs[1]],
      ),
      ManagerKpiCategory(
        id: '$id-c3',
        name: 'Working Time',
        totalWeight: 150,
        attributes: [attrs[2]],
      ),
    ];

    final empTotal = attrs.fold<int>(0, (s, a) => s + (a.employeeScore ?? 0));
    final mgrTotal = withManager
        ? attrs.fold<int>(0, (s, a) => s + (a.managerScore ?? 0))
        : null;
    final total = attrs.fold<int>(0, (s, a) => s + (a.weight ?? 0));

    return ManagerKpiScore(
      id: id,
      name: name,
      startDate: start,
      endDate: end,
      statusName: status,
      totalScore: total,
      totalEmployeeScore: empTotal,
      totalManagerScore: mgrTotal,
      confirmed: confirmed,
      categories: cats,
    );
  }

  Future<List<ManagerKpiEmployee>> getEmployees() async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    return List.unmodifiable(_employees);
  }

  Future<ManagerKpiEmployee?> getEmployeeById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    for (final e in _employees) {
      if (e.id == id) return e;
    }
    return null;
  }

  Future<ManagerKpiScore?> getScore({
    required String employeeId,
    required String scoreId,
  }) async {
    final emp = await getEmployeeById(employeeId);
    if (emp == null) return null;
    for (final s in emp.scores) {
      if (s.id == scoreId) return s;
    }
    return null;
  }

  Future<ManagerKpiEmployee> updateAttribute({
    required String employeeId,
    required String scoreId,
    required ManagerKpiAttribute attribute,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final ei = _employees.indexWhere((e) => e.id == employeeId);
    if (ei == -1) throw StateError('Employee not found');
    final emp = _employees[ei];
    final scores = emp.scores.map((s) {
      if (s.id != scoreId) return s;
      final cats = s.categories.map((c) {
        final attrs = c.attributes
            .map((a) => a.id == attribute.id ? attribute : a)
            .toList(growable: false);
        return c.copyWith(attributes: attrs);
      }).toList(growable: false);

      var empTotal = 0;
      var mgrTotal = 0;
      var hasMgr = false;
      for (final c in cats) {
        for (final a in c.attributes) {
          empTotal += a.employeeScore ?? 0;
          if (a.managerScore != null) {
            hasMgr = true;
            mgrTotal += a.managerScore!;
          }
        }
      }
      return s.copyWith(
        categories: cats,
        totalEmployeeScore: empTotal,
        totalManagerScore: hasMgr ? mgrTotal : null,
      );
    }).toList(growable: false);

    final updated = emp.copyWith(scores: scores);
    _employees[ei] = updated;
    return updated;
  }

  Future<ManagerKpiEmployee> confirmScore({
    required String employeeId,
    required String scoreId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final ei = _employees.indexWhere((e) => e.id == employeeId);
    if (ei == -1) throw StateError('Employee not found');
    final emp = _employees[ei];
    final scores = emp.scores
        .map(
          (s) => s.id == scoreId
              ? s.copyWith(confirmed: true, statusName: 'Confirmed')
              : s,
        )
        .toList(growable: false);
    final updated = emp.copyWith(scores: scores);
    _employees[ei] = updated;
    return updated;
  }
}
