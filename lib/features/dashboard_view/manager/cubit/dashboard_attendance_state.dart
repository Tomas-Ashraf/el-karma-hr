part of 'dashboard_attendance_cubit.dart';

sealed class DashboardAttendanceState {}

final class DashboardAttendanceLoading extends DashboardAttendanceState {}

final class DashboardAttendanceSuccess extends DashboardAttendanceState {
  DashboardAttendanceSuccess(
    this.data, {
    this.specialShiftEmployees = const [],
  });

  final DashboardData data;

  final List<EmployeeModel> specialShiftEmployees;
}

final class DashboardAttendanceFailure extends DashboardAttendanceState {
  DashboardAttendanceFailure(this.errorMessage);

  final String errorMessage;
}
