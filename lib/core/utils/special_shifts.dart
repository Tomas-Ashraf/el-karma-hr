import 'package:el_karma_ph/features/add_employee_view/models/add_employee_model.dart';
import 'package:el_karma_ph/features/employees_view/models/employee_model.dart';

const _standardShifts = <(int, int)>[
  (10 * 60, 18 * 60),
  (18 * 60, 2 * 60),
  (2 * 60, 10 * 60),
];

int _minutes(DateTime t) => t.hour * 60 + t.minute;

bool isSpecialShift(ShiftRange s) =>
    !_standardShifts.contains((_minutes(s.start), _minutes(s.end)));

bool hasSpecialShift(EmployeeModel e) => e.shifts.any(isSpecialShift);
