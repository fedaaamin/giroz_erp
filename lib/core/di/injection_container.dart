import 'package:get_it/get_it.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/security/biometric_auth_service.dart';
import 'package:giroz_erp/core/storage/token_storage.dart';
import 'package:giroz_erp/features/settings/logic/cubit/app_settings_cubit.dart';
import 'package:giroz_erp/features/auth/data/repos/auth_repository.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/dashboard/data/repos/dashboard_repository.dart';
import 'package:giroz_erp/features/dashboard/logic/cubit/dashboard_cubit.dart';
import 'package:giroz_erp/features/profile/data/repos/profile_repository.dart';
import 'package:giroz_erp/features/profile/logic/cubit/profile_cubit.dart';
import 'package:giroz_erp/features/settings/logic/cubit/preferences_cubit.dart';
import 'package:giroz_erp/features/claims/data/repos/claims_repository.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/company_config/data/repos/company_config_repository.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/features/crm/data/repos/crm_repository.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_cubit.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_attendance_repository.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_dashboard_repository.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_employees_repository.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_payroll_repository.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_payslips_repository.dart';
import 'package:giroz_erp/features/hr/logic/cubit/attendance/attendance_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/dashboard/hr_dashboard_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/dashboard/hr_dashboard_filters_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee/employee_dashboard_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee/employee_details_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee/employees_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/attendance/my_attendance_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/profile/profile_dashboard_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/data/repos/hr_requests_repository.dart';
import 'package:giroz_erp/features/kpi/data/repos/employee_kpi_repository.dart';
import 'package:giroz_erp/features/kpi/data/repos/manager_kpi_repository.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/employee_kpi_score_detail_cubit.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_scores_cubit.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/manager_kpi_list_cubit.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/manager_kpi_score_detail_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll/payroll_detail_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll/payroll_periods_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll/payslip_detail_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll/payslips_cubit.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/logic/cubit/customer_create_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/customers_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/returns_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/sales_analytics_cubit.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_dashboard_repository.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_list_repository.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_projects_repository.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/project_details_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/project_home_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/task_details/task_details_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/dashboard/tasks_dashboard_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/all_tasks/tasks_list_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/projects/tasks_projects_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/services/task_timer_tracker.dart';
import 'package:giroz_erp/features/tracker/data/datasources/tracker_datasource.dart';
import 'package:giroz_erp/features/tracker/data/mock/tracker_mock_datasource.dart';
import 'package:giroz_erp/features/tracker/data/repos/tracker_repo.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_approvals_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_customers_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_itinerary_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_notifications_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_printing_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_tasks_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_tasks_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerLazySingleton(() => AppSettingsCubit(sl()));
  sl.registerLazySingleton(() => PreferencesCubit(sl()));

  _registerNetwork();
  _registerProfile();
  _registerAuth();
  _registerClaims();
  _registerCrm();
  _registerDashboard();
  _registerSales();
  _registerHr();
  _registerTasks();
  _registerTracker();
  // Wire 401 → logout after AuthCubit exists.
  sl<ApiClient>().setUnauthorizedHandler(() => sl<AuthCubit>().logout());
}

void _registerTracker() {
  final trackerMock = TrackerMockDatasource();
  sl.registerLazySingleton<TrackerMockDatasource>(() => trackerMock);
  sl.registerLazySingleton<TrackerDatasource>(() => trackerMock);
  sl.registerLazySingleton(() => TrackerRepo(sl()));
  sl.registerFactory(
    () => TrackerSessionCubit(repository: sl(), preferences: sl()),
  );
  sl.registerFactory(() => TrackerTeamCubit(repository: sl()));
  sl.registerFactory(() => TrackerApprovalsCubit(repository: sl()));
  sl.registerFactory(() => TrackerTasksCubit(repository: sl()));
  sl.registerFactory(() => TrackerNotificationsCubit(repository: sl()));
  sl.registerFactory(() => TrackerPrintingCubit(repository: sl()));
  sl.registerFactory(() => TrackerCustomersCubit(repository: sl()));
  sl.registerFactory(() => TrackerTeamTasksCubit(repository: sl()));
  sl.registerFactory(() => TrackerItineraryCubit(repository: sl()));
}

void _registerTasks() {
  sl.registerLazySingleton(() => TasksProjectsRepository(sl()));
  sl.registerFactory(() => TasksProjectsCubit(repository: sl()));
  sl.registerFactory(() => ProjectDetailsCubit(repository: sl()));
  sl.registerLazySingleton(() => TasksDashboardRepository(sl()));
  sl.registerFactory(() => TasksDashboardCubit(repository: sl()));
  sl.registerLazySingleton(() => TasksListRepository(sl()));
  sl.registerFactory(
    () => TasksListCubit(
      repository: sl(),
      projectsRepository: sl(),
      dashboardRepository: sl(),
    ),
  );
  sl.registerFactory(
    () => TaskDetailsCubit(
      repository: sl(),
      projectsRepository: sl(),
    ),
  );
  sl.registerFactory(
    () => ProjectHomeCubit(projectsRepository: sl(), dashboardRepository: sl()),
  );
  sl.registerLazySingleton(() => TaskTimerTracker());
}

void _registerNetwork() {
  sl.registerLazySingleton(() => TokenStorage());
  sl.registerLazySingleton(() => BiometricAuthService());
  sl.registerLazySingleton(() => ApiClient(tokenStorage: sl(), prefs: sl()));
}

void _registerDashboard() {
  sl.registerLazySingleton(() => DashboardRepository());
  sl.registerFactory(() => DashboardCubit(repository: sl()));
}

void _registerProfile() {
  sl.registerLazySingleton(() => ProfileRepository(sl()));
  sl.registerFactory(() => ProfileCubit(repository: sl()));
}

void _registerAuth() {
  sl.registerLazySingleton(
    () => AuthRepository(client: sl(), prefs: sl(), tokenStorage: sl()),
  );
  sl.registerLazySingleton(
    () => AuthCubit(repository: sl(), profileLocal: sl()),
  );
}

void _registerClaims() {
  sl.registerLazySingleton(() => ClaimsRepository(sl()));
  sl.registerLazySingleton(() => ClaimsCubit(repository: sl()));
  sl.registerLazySingleton(() => CompanyConfigRepository(sl()));
  sl.registerLazySingleton(() => CompanyConfigCubit(repository: sl()));
}

void _registerCrm() {
  sl.registerLazySingleton(() => CrmRepository(sl()));
  sl.registerFactory(() => CrmCubit(repository: sl()));
}

void _registerSales() {
  sl.registerLazySingleton(() => SalesRepository(sl()));

  sl.registerFactory(() => SalesAnalyticsCubit(repository: sl()));
  sl.registerFactory(
    () => QuotationsCubit(repository: sl(), claims: sl(), auth: sl()),
  );
  sl.registerFactory(() => CustomerCreateCubit(repository: sl()));
  sl.registerFactory(() => CustomersCubit(repository: sl()));
  sl.registerFactory(
    () => OrdersCubit(repository: sl(), claims: sl(), auth: sl()),
  );
  sl.registerFactory(
    () => DeliveriesCubit(repository: sl(), claims: sl(), auth: sl()),
  );
  sl.registerFactory(
    () => ReturnsCubit(repository: sl(), claims: sl(), auth: sl()),
  );
}

void _registerHr() {
  sl.registerLazySingleton(() => HrEmployeesRepository(sl()));
  sl.registerLazySingleton(() => HrAttendanceRepository(sl()));
  sl.registerLazySingleton(() => HrPayrollRepository(sl()));
  sl.registerLazySingleton(() => HrDashboardRepository(sl()));
  sl.registerLazySingleton(() => HrPayslipsRepository(sl()));
  sl.registerLazySingleton(() => HrRequestsRepository(sl()));

  sl.registerFactory(() => EmployeesCubit(repository: sl()));
  sl.registerFactory(() => EmployeeDetailsCubit(repository: sl()));
  sl.registerFactory(() => AttendanceCubit(repository: sl()));
  sl.registerFactory(() => HrDashboardCubit(dashboard: sl(), attendance: sl()));
  sl.registerFactory(() => HrDashboardFiltersCubit(repository: sl()));
  sl.registerFactory(
    () => EmployeeDashboardCubit(
      attendance: sl(),
      dashboard: sl(),
      biometric: sl(),
    ),
  );
  sl.registerFactory(() => ProfileDashboardCubit(repository: sl()));
  sl.registerFactory(() => MyAttendanceCubit(remote: sl()));
  sl.registerFactory(() => MyRequestsCubit(repository: sl()));
  sl.registerFactory(() => TeamRequestsCubit(repository: sl()));
  sl.registerLazySingleton(() => ManagerKpiRepository(sl()));
  sl.registerFactory(() => ManagerKpiListCubit(repository: sl()));

  sl.registerLazySingleton(() => EmployeeKpiRepository(sl()));
  sl.registerFactory(() => KpiScoresCubit(repository: sl()));
  sl.registerFactory(() => EmployeeKpiScoreDetailCubit(repository: sl()));
  sl.registerFactory(() => ManagerKpiScoreDetailCubit(repository: sl()));
  sl.registerFactory(() => PayslipsCubit(remote: sl()));
  sl.registerFactory(() => PayslipDetailCubit(remote: sl()));
  sl.registerFactory(() => PayrollPeriodsCubit(repository: sl()));
  sl.registerFactory(() => PayrollDetailCubit(repository: sl()));
}
