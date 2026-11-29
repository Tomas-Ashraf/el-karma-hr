import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:el_karma_ph/features/attendance_exception_view/models/attendance_exception_models.dart';

class ExcusedNote {
  const ExcusedNote({
    required this.date,
    required this.type,
    required this.reason,
    this.lateMinutes = 0,
    this.excusedMinutes = 0,
  });

  final DateTime date;
  final ExceptionType type;
  final String reason;
  final int lateMinutes;
  final int excusedMinutes;

  Map<String, dynamic> toMap() => {
    'date': Timestamp.fromDate(date),
    'type': type.key,
    'reason': reason,
    'late_minutes': lateMinutes,
    'excused_minutes': excusedMinutes,
  };

  factory ExcusedNote.fromMap(Map<String, dynamic> m) {
    final ts = m['date'];
    return ExcusedNote(
      date: ts is Timestamp
          ? ts.toDate()
          : DateTime.fromMillisecondsSinceEpoch(0),
      type: exceptionTypeFromKey(m['type'] as String?),
      reason: (m['reason'] as String?) ?? '',
      lateMinutes: (m['late_minutes'] as num?)?.toInt() ?? 0,
      excusedMinutes: (m['excused_minutes'] as num?)?.toInt() ?? 0,
    );
  }
}
