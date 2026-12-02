import 'package:el_karma_ph/constants.dart';
import 'package:el_karma_ph/core/utils/employee_jobs.dart';
import 'package:el_karma_ph/core/utils/weekdays.dart';
import 'package:el_karma_ph/features/attendance_exception_view/models/attendance_exception_models.dart';
import 'package:el_karma_ph/features/attendance_exception_view/models/excused_note.dart';
import 'package:el_karma_ph/features/attendance_view.dart/models/attendance_entry.dart';
import 'package:el_karma_ph/features/count_salary_view/models/salary_sheet.dart';
import 'package:el_karma_ph/features/employees_view/models/employee_model.dart';
import 'package:el_karma_ph/features/notes_records_view/models/notes_models.dart';
import 'package:el_karma_ph/features/records_view/models/record_preview_models.dart';

class SalaryCalculator {
  SalaryCalculator._();

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  static SalarySheet calculate({
    required EmployeeModel employee,
    required RecordPreview record,
    required List<EmployeeAdjustment> adjustments,
    required List<AttendanceException> exceptions,
    required int deliveryOrdersCount,
    required double deductionPerMinute,
  }) {
    final isDelivery = normalizeJob(employee.job) == kDeliveryJob;
    final sortedAdjustments = [...adjustments]
      ..sort((a, b) => a.date.compareTo(b.date));

    final excusedDays = {
      for (final x in exceptions)
        if (x.type == ExceptionType.dayOff) _day(x.date),
    };

    final days = countDays(employee, record, excusedDays: excusedDays);
    final lateMinutes = _lateMinutesAfterExceptions(record, exceptions);

    return SalarySheet(
      employee: employee,
      record: record,
      isDelivery: isDelivery,
      baseSalary: employee.salary,
      attendedDays: days.attended,
      absentDays: days.absent,
      offDays: days.off,
      lateMinutes: lateMinutes,
      deductionPerMinute: deductionPerMinute,
      lateDeduction: roundMoney(lateMinutes * deductionPerMinute),
      deliveryOrders: isDelivery ? deliveryOrdersCount : 0,
      adjustments: sortedAdjustments,
      excusedNotes: _excusedNotes(record, exceptions),
    );
  }

  static Map<DateTime, int> _lateByDay(RecordPreview record) {
    final lateByDay = <DateTime, int>{};
    for (final e in record.entries) {
      final r = e.record;
      if (r != null && r.isLate) {
        lateByDay.update(
          _day(e.day),
          (v) => v + r.minutesLate,
          ifAbsent: () => r.minutesLate,
        );
      }
    }
    return lateByDay;
  }

  static int _lateMinutesAfterExceptions(
    RecordPreview record,
    List<AttendanceException> exceptions,
  ) {
    final lateByDay = _lateByDay(record);

    final excusedByDay = <DateTime, int>{};
    for (final x in exceptions) {
      if (x.type != ExceptionType.lateArrival) continue;
      excusedByDay.update(
        _day(x.date),
        (v) => v + (x.minutes ?? 0),
        ifAbsent: () => x.minutes ?? 0,
      );
    }

    var total = 0;
    lateByDay.forEach((day, late) {
      final left = late - (excusedByDay[day] ?? 0);
      if (left > 0) total += left;
    });
    return total;
  }

  static List<ExcusedNote> _excusedNotes(
    RecordPreview record,
    List<AttendanceException> exceptions,
  ) {
    final lateByDay = _lateByDay(record);
    final attended = {
      for (final e in record.entries)
        if (e.kind == AttendanceEntryKind.attended) _day(e.day),
    };
    final absent = {
      for (final e in record.entries)
        if (e.kind == AttendanceEntryKind.absent) _day(e.day),
    };

    final byDay = <DateTime, List<AttendanceException>>{};
    for (final x in exceptions) {
      byDay.putIfAbsent(_day(x.date), () => []).add(x);
    }

    final notes = <ExcusedNote>[];
    for (final day in byDay.keys.toList()..sort()) {
      final items = byDay[day]!;
      final reason = items
          .map((x) => x.reason.trim())
          .where((r) => r.isNotEmpty)
          .toSet()
          .join(' - ');

      final lateItems = items.where((x) => x.type == ExceptionType.lateArrival);
      if (lateItems.isNotEmpty) {
        final late = lateByDay[day] ?? 0;
        final allowed = lateItems.fold<int>(0, (s, x) => s + (x.minutes ?? 0));
        final excused = late < allowed ? late : allowed;
        if (excused > 0) {
          notes.add(
            ExcusedNote(
              date: day,
              type: ExceptionType.lateArrival,
              reason: reason,
              lateMinutes: late,
              excusedMinutes: excused,
            ),
          );
        }
      }

      final hasDayOff = items.any((x) => x.type == ExceptionType.dayOff);
      if (hasDayOff && absent.contains(day) && !attended.contains(day)) {
        notes.add(
          ExcusedNote(date: day, type: ExceptionType.dayOff, reason: reason),
        );
      }
    }
    return notes;
  }

  static ({double attended, double absent, int off}) countDays(
    EmployeeModel employee,
    RecordPreview record, {
    Set<DateTime> excusedDays = const {},
  }) {
    var shiftCount = employee.shifts.isEmpty ? 1 : employee.shifts.length;
    for (final e in record.entries) {
      final n = e.shiftNumber;
      if (n != null && n > shiftCount) shiftCount = n;
    }

    var attended = 0.0;
    var absent = 0.0;
    var off = 0;
    final attendedDays = <DateTime>{};
    final excusedAbsent = <DateTime>{};

    for (final e in record.entries) {
      final day = _day(e.day);
      final weight = e.shiftNumber == null ? 1.0 : 1.0 / shiftCount;
      switch (e.kind) {
        case AttendanceEntryKind.attended:
          attended += weight;
          attendedDays.add(day);
        case AttendanceEntryKind.absent:
          if (excusedDays.contains(day)) {
            excusedAbsent.add(day);
          } else {
            absent += weight;
          }
        case AttendanceEntryKind.dayOff:
          off++;
      }
    }

    off += excusedAbsent.where((d) => !attendedDays.contains(d)).length;
    final weeklyOff = employee.dayOff;
    if (weeklyOff.isNotEmpty) {
      off += attendedDays.where((d) => weekdayKey(d) == weeklyOff).length;
    }

    return (attended: attended, absent: absent, off: off);
  }
}
