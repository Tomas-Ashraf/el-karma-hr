import 'package:el_karma_ph/constants.dart';
import 'package:el_karma_ph/core/utils/app_localization/app_localizations.dart';
import 'package:el_karma_ph/features/dashboard_view/models/dashboard_models.dart';
import 'package:el_karma_ph/features/dashboard_view/presentation/widgets/attendance_list_sheet.dart';
import 'package:el_karma_ph/features/dashboard_view/presentation/widgets/stat_card_widget.dart';
import 'package:el_karma_ph/features/employees_view/models/employee_model.dart';
import 'package:flutter/material.dart';
import 'package:el_karma_ph/features/dashboard_view/presentation/widgets/special_shifts_sheet.dart';

class StatsGrid extends StatelessWidget {
  const StatsGrid({
    super.key,
    required this.data,
    required this.specialShiftEmployees,
  });

  final DashboardData data;

  final List<EmployeeModel> specialShiftEmployees;

  @override
  Widget build(BuildContext context) {
    const spacing = 12.0;
    final stats = data.stats;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 640 ? 4 : 2;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        final unit = context.tr('dashboard.employees_unit');

        void open(
          String titleKey,
          List<EmployeeDayStatus> entries,
          AttendanceListKind kind,
        ) {
          showAttendanceListSheet(
            context,
            title: context.tr(titleKey),
            entries: entries,
            kind: kind,
          );
        }

        final morning = data.morningShift;
        final evening = data.eveningShift;
        final dawn = data.dawnShift;

        final cards = <Widget>[
          StatCardWidget(
            icon: Icons.login_rounded,
            label: context.tr('dashboard.check_in'),
            value: '${stats.checkedIn}',
            subtitle: unit,
            onTap: () => open(
              'dashboard.check_in',
              data.checkedIn,
              AttendanceListKind.checkIn,
            ),
          ),
          StatCardWidget(
            icon: Icons.logout_rounded,
            label: context.tr('dashboard.check_out'),
            value: '${stats.checkedOut}',
            subtitle: unit,
            onTap: () => open(
              'dashboard.check_out',
              data.checkedOut,
              AttendanceListKind.checkOut,
            ),
          ),
          StatCardWidget(
            icon: Icons.schedule_rounded,
            label: context.tr('dashboard.late'),
            value: '${stats.late}',
            subtitle: unit,
            accentColor: const Color(0xFFEF4444),
            onTap: () =>
                open('dashboard.late', data.late, AttendanceListKind.late),
          ),
          StatCardWidget(
            icon: Icons.task_alt_rounded,
            label: context.tr('dashboard.on_time'),
            value: '${stats.onTime}',
            subtitle: unit,
            onTap: () => open(
              'dashboard.on_time',
              data.onTime,
              AttendanceListKind.onTime,
            ),
          ),
          StatCardWidget(
            icon: Icons.wb_sunny_rounded,
            label: context.tr('dashboard.shift_morning'),
            value: '${morning.length}',
            subtitle: context.tr('dashboard.shift_morning_hint'),
            accentColor: warning,
            onTap: () => open(
              'dashboard.shift_morning',
              morning,
              AttendanceListKind.checkIn,
            ),
          ),
          StatCardWidget(
            icon: Icons.wb_twilight_rounded,
            label: context.tr('dashboard.shift_evening'),
            value: '${evening.length}',
            subtitle: context.tr('dashboard.shift_evening_hint'),
            accentColor: notePurple,
            onTap: () => open(
              'dashboard.shift_evening',
              evening,
              AttendanceListKind.checkIn,
            ),
          ),
          StatCardWidget(
            icon: Icons.bedtime_rounded,
            label: context.tr('dashboard.shift_dawn'),
            value: '${dawn.length}',
            subtitle: context.tr('dashboard.shift_dawn_hint'),
            accentColor: kDarkBlue,
            onTap: () =>
                open('dashboard.shift_dawn', dawn, AttendanceListKind.checkIn),
          ),
          StatCardWidget(
            icon: Icons.more_time_rounded,
            label: context.tr('dashboard.special_shifts'),
            value: '${specialShiftEmployees.length}',
            subtitle: unit,
            accentColor: kDarkBlue,
            onTap: () => showSpecialShiftsSheet(
              context,
              employees: specialShiftEmployees,
            ),
          ),
        ];

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final card in cards) SizedBox(width: cardWidth, child: card),
          ],
        );
      },
    );
  }
}
