part of 'dashboard_attendance_cubit.dart';

sealed class DashboardAttendanceState {}

final class DashboardAttendanceLoading extends DashboardAttendanceState {}

final class DashboardAttendanceSuccess extends DashboardAttendanceState {
  DashboardAttendanceSuccess(this.data, {this.currentOrdersCount});

  final DashboardData data;

  final int? currentOrdersCount;
}

final class DashboardAttendanceFailure extends DashboardAttendanceState {
  DashboardAttendanceFailure(this.errorMessage);

  final String errorMessage;
}
