import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:el_karma_ph/features/employees_view/models/employee_model.dart';

enum ExceptionType { lateArrival, dayOff }

extension ExceptionTypeKey on ExceptionType {
  String get key => switch (this) {
    ExceptionType.lateArrival => 'late_arrival',
    ExceptionType.dayOff => 'day_off',
  };
}

ExceptionType exceptionTypeFromKey(String? key) => switch (key) {
  'day_off' => ExceptionType.dayOff,
  _ => ExceptionType.lateArrival,
};

class AttendanceException {
  const AttendanceException({
    required this.id,
    required this.employeeId,
    required this.type,
    required this.date,
    this.minutes,
    this.reason = '',
  });

  final String id;
  final String employeeId;
  final ExceptionType type;
  final DateTime date;

  /// عدد دقايق التأخير/الانصراف المبكر المسموح بيها (null للإجازة).
  final int? minutes;
  final String reason;

  factory AttendanceException.fromDocument(
    String id,
    Map<String, dynamic> data,
  ) {
    final ts = data['date'];
    return AttendanceException(
      id: id,
      employeeId: (data['employee_id'] as String?) ?? '',
      type: exceptionTypeFromKey(data['type'] as String?),
      date: ts is Timestamp
          ? ts.toDate()
          : DateTime.fromMillisecondsSinceEpoch(0),
      minutes: (data['minutes'] as num?)?.toInt(),
      reason: (data['reason'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type.key,
      'date': Timestamp.fromDate(DateTime(date.year, date.month, date.day)),
      'minutes': minutes,
      'reason': reason,
    };
  }
}

class ExceptionsFilter {
  const ExceptionsFilter({
    required this.employee,
    required this.from,
    required this.to,
  });

  final EmployeeModel employee;
  final DateTime from;
  final DateTime to;
}
