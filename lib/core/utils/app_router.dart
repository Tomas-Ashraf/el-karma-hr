// ignore_for_file: unused_field

import 'package:el_karma_ph/features/add_employee_view/presentation/view/add_employee_view.dart';
import 'package:el_karma_ph/features/attendance_exception_view/presentation/view/attendance_exception_view.dart';
import 'package:el_karma_ph/features/attendance_view.dart/presentation/view/attendance_view.dart';
import 'package:el_karma_ph/features/count_salary_view/models/salary_sheet.dart';
import 'package:el_karma_ph/features/count_salary_view/presentation/view/count_salary_view.dart';
import 'package:el_karma_ph/features/count_salary_view/presentation/view/salary_sheet_view.dart';
import 'package:el_karma_ph/features/current_orders_view/presentation/view/current_orders_view.dart';
import 'package:el_karma_ph/features/dashboard_view/presentation/view/dashboard_view.dart';
import 'package:el_karma_ph/features/employee_details_view/presentation/view/employee_details_view.dart';
import 'package:el_karma_ph/features/employees_view/models/employee_model.dart';
import 'package:el_karma_ph/features/employees_view/presentation/view/employees_list_view.dart';
import 'package:el_karma_ph/features/finished_orders_view/presentation/view/finished_orders_view.dart';
import 'package:el_karma_ph/features/inactive_account_view/presentation/view/inactive_account_view.dart';
import 'package:el_karma_ph/features/login_view/presentation/view/login_view.dart';
import 'package:el_karma_ph/features/notes_records_view/models/notes_models.dart';
import 'package:el_karma_ph/features/notes_records_view/presentation/view/notes_employee_details_view.dart';
import 'package:el_karma_ph/features/notes_records_view/presentation/view/notes_records_view.dart';
import 'package:el_karma_ph/features/notes_records_view/presentation/view/notes_summary_view.dart';
import 'package:el_karma_ph/features/orders_recording_view/presentation/view/orders_recording_view.dart';
import 'package:el_karma_ph/features/record_details_view/presentation/view/record_details_view.dart';
import 'package:el_karma_ph/features/records_view/models/record_preview_models.dart';
import 'package:el_karma_ph/features/records_view/presentation/view/records_view.dart';
import 'package:el_karma_ph/features/reset_email_sent_view/presentation/view/reset_email_sent_view.dart';
import 'package:el_karma_ph/features/reset_pass_view/presentation/view/reset_pass_view.dart';
import 'package:el_karma_ph/features/salary_history_view/presentation/view/salary_history_view.dart';
import 'package:el_karma_ph/features/settings_view/presentation/view/about_view.dart';
import 'package:el_karma_ph/features/settings_view/presentation/view/settings_view.dart';
import 'package:el_karma_ph/features/splash_view/presentation/views/splash_view.dart';
import 'package:go_router/go_router.dart';

abstract class AppRouter {
  static const kDashboardView = '/dashboardView';
  static const kLoginView = '/loginView';
  static const kResetPassView = '/resetPassView';
  static const kResetEmailSentView = '/resetEmailSentView';
  static const kInactiveAccountView = '/inactiveAccountView';
  static const kSettingsView = '/settingsView';
  static const kEmployeeListView = '/employeeListView';
  static const kAddEmployeeView = '/addEmployeeView';
  static const kEmployeeDetailsView = '/employeeDetailsView';
  static const kAttendanceView = '/attendanceView';
  static const kRecordsView = '/recordsView';
  static const kRecordDetailsView = '/recordDetailsView';
  static const kNotesRecordsView = '/notesRecordsView';
  static const kNotesSummaryView = '/notesSummaryView';
  static const kNotesEmployeeDetailsView = '/notesEmployeeDetailsView';
  static const kOrdersRecordingView = '/ordersRecordingView';
  static const kCurrentOrdersView = '/currentOrdersView';
  static const kFinishedOrdersView = '/finishedOrdersView';
  static const kCountSalaryView = '/countSalaryView';
  static const kSalarySheetView = '/salarySheetView';
  static const kAttendanceExceptionView = '/attendanceExceptionView';
  static const kSalaryHistoryView = '/salaryHistoryView';
  static const kAboutView = '/aboutView';

  static final router = GoRouter(
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (context, state) => const SplashView()),
      GoRoute(
        path: kDashboardView,
        name: kDashboardView,
        builder: (context, state) => const HomeView(),
      ),
      GoRoute(
        path: kLoginView,
        name: kLoginView,
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: kResetPassView,
        name: kResetPassView,
        builder: (context, state) => const ForgotPasswordView(),
      ),
      GoRoute(
        path: kResetEmailSentView,
        name: kResetEmailSentView,
        builder: (context, state) =>
            ResetEmailSentView(email: state.extra as String? ?? ''),
      ),
      GoRoute(
        path: kInactiveAccountView,
        name: kInactiveAccountView,
        builder: (context, state) => InactiveAccountView(),
      ),
      GoRoute(
        path: kSettingsView,
        name: kSettingsView,
        builder: (context, state) => const SettingsView(),
      ),
      GoRoute(
        path: kEmployeeListView,
        name: kEmployeeListView,
        builder: (context, state) => const EmployeesListView(),
      ),
      GoRoute(
        path: kAddEmployeeView,
        name: kAddEmployeeView,
        builder: (context, state) => const AddEmployeeView(),
      ),
      GoRoute(
        path: kEmployeeDetailsView,
        name: kEmployeeDetailsView,
        redirect: (context, state) =>
            state.extra is EmployeeModel ? null : kEmployeeListView,
        builder: (context, state) =>
            EmployeeDetailsView(employee: state.extra as EmployeeModel),
      ),
      GoRoute(
        path: kAttendanceView,
        name: kAttendanceView,
        builder: (context, state) => const AttendanceView(),
      ),
      GoRoute(
        path: kRecordsView,
        name: kRecordsView,
        builder: (context, state) => const RecordsView(),
      ),
      GoRoute(
        path: kRecordDetailsView,
        name: kRecordDetailsView,
        redirect: (context, state) =>
            state.extra is RecordPreview ? null : kRecordsView,
        builder: (context, state) =>
            RecordDetailsView(record: state.extra as RecordPreview),
      ),
      GoRoute(
        path: kNotesRecordsView,
        name: kNotesRecordsView,
        builder: (context, state) => const NotesRecordsView(),
      ),
      GoRoute(
        path: kNotesSummaryView,
        name: kNotesSummaryView,
        builder: (context, state) => const NotesSummaryView(),
      ),
      GoRoute(
        path: kNotesEmployeeDetailsView,
        name: kNotesEmployeeDetailsView,
        redirect: (context, state) =>
            state.extra is NotesEmployeeArgs ? null : kNotesSummaryView,
        builder: (context, state) =>
            NotesEmployeeDetailsView(args: state.extra as NotesEmployeeArgs),
      ),

      GoRoute(
        path: kOrdersRecordingView,
        name: kOrdersRecordingView,
        builder: (context, state) => const OrdersRecordingView(),
      ),

      GoRoute(
        path: kCurrentOrdersView,
        name: kCurrentOrdersView,
        builder: (context, state) => const CurrentOrdersView(),
      ),
      GoRoute(
        path: kFinishedOrdersView,
        name: kFinishedOrdersView,
        builder: (context, state) => const FinishedOrdersView(),
      ),
      GoRoute(
        path: kCountSalaryView,
        name: kCountSalaryView,
        builder: (context, state) => const CountSalaryView(),
      ),
      GoRoute(
        path: kSalarySheetView,
        name: kSalarySheetView,
        redirect: (context, state) =>
            state.extra is SalarySheet ? null : kCountSalaryView,
        builder: (context, state) =>
            SalarySheetView(sheet: state.extra as SalarySheet),
      ),
      GoRoute(
        path: kSalaryHistoryView,
        name: kSalaryHistoryView,
        redirect: (context, state) =>
            state.extra is EmployeeModel ? null : kEmployeeListView,
        builder: (context, state) =>
            SalaryHistoryView(employee: state.extra as EmployeeModel),
      ),

      GoRoute(
        path: kAttendanceExceptionView,
        name: kAttendanceExceptionView,
        builder: (context, state) => const AttendanceExceptionView(),
      ),
      GoRoute(
        path: kAboutView,
        name: kAboutView,
        builder: (context, state) => const AboutView(),
      ),
    ],
  );
}
