import 'package:flutter_test/flutter_test.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';

void main() {
  test('parseKpiScoresList reads GET /api/kpi-scores Data.Scores', () {
    const body = {
      'Success': true,
      'Message': 'Operation completed successfully',
      'ErrorCode': null,
      'FieldErrors': null,
      'Warnings': null,
      'TraceId': null,
      'Data': {
        'Scores': [
          {
            'Id': 'd156f22b-bbae-4e39-9282-7e714edbbb3f',
            'EmployeeId': 'd8506542-47e1-489e-ab35-0ceae490e7d9',
            'EmployeeName': 'yousef',
            'StatusName': 'Pending Employee Feedback',
            'CycleStartDate': '2026-11-01T00:00:00',
            'CycleEndDate': '2026-11-30T00:00:00',
            'TotalScore': null,
            'EmployeeScore': 235,
            'ManagerScore': 700,
          },
          {
            'Id': 'fd2897c7-0956-41bf-b6f7-7a131ff41668',
            'EmployeeId': 'd8506542-47e1-489e-ab35-0ceae490e7d9',
            'EmployeeName': 'yousef',
            'StatusName': 'Pending Employee',
            'CycleStartDate': '2026-09-06T00:00:00',
            'CycleEndDate': '2026-09-17T00:00:00',
            'TotalScore': null,
            'EmployeeScore': null,
            'ManagerScore': null,
          },
        ],
      },
      'Errors': <Object>[],
    };

    final items = parseKpiScoresList(body);

    expect(items, hasLength(2));

    expect(items[0].id, 'd156f22b-bbae-4e39-9282-7e714edbbb3f');
    expect(items[0].employeeId, 'd8506542-47e1-489e-ab35-0ceae490e7d9');
    expect(items[0].employeeName, 'yousef');
    expect(items[0].statusName, 'Pending Employee Feedback');
    expect(items[0].cycleStartDate, DateTime.parse('2026-11-01T00:00:00'));
    expect(items[0].cycleEndDate, DateTime.parse('2026-11-30T00:00:00'));
    expect(items[0].totalScore, isNull);
    expect(items[0].employeeScore, 235);
    expect(items[0].managerScore, 700);

    expect(items[1].id, 'fd2897c7-0956-41bf-b6f7-7a131ff41668');
    expect(items[1].statusName, 'Pending Employee');
    expect(items[1].employeeScore, isNull);
    expect(items[1].managerScore, isNull);
  });
}
