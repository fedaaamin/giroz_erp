import 'package:get_it/get_it.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/security/biometric_auth_service.dart';
import 'package:giroz_erp/core/storage/token_storage.dart';
import 'package:giroz_erp/features/settings/logic/cubit/app_settings_cubit.dart';
import 'package:giroz_erp/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:giroz_erp/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:giroz_erp/features/auth/data/repos/auth_repository_impl.dart';
import 'package:giroz_erp/features/auth/data/repos/auth_repository.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/dashboard/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/dashboard/data/repos/dashboard_repository_impl.dart';
import 'package:giroz_erp/features/dashboard/data/repos/dashboard_repository.dart';
import 'package:giroz_erp/features/dashboard/logic/cubit/dashboard_cubit.dart';
import 'package:giroz_erp/features/profile/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/profile/data/repos/profile_repository_impl.dart';
import 'package:giroz_erp/features/profile/data/repos/profile_repository.dart';
import 'package:giroz_erp/features/profile/logic/cubit/profile_cubit.dart';
import 'package:giroz_erp/features/settings/logic/cubit/preferences_cubit.dart';
import 'package:giroz_erp/features/crm/data/datasources/crm_remote_datasource.dart';
import 'package:giroz_erp/features/crm/data/repos/crm_repository_impl.dart';
import 'package:giroz_erp/features/crm/data/repos/crm_repository.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_cubit.dart';
import 'package:giroz_erp/features/crm/logic/cubit/customers_cubit.dart';
import 'package:giroz_erp/features/crm/logic/cubit/leads_cubit.dart';
import 'package:giroz_erp/features/crm/logic/cubit/opportunities_cubit.dart';
import 'package:giroz_erp/features/hr/data/datasources/hr_remote_datasource.dart';
import 'package:giroz_erp/features/hr/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repository_impl.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repository.dart';
import 'package:giroz_erp/features/hr/logic/cubit/attendance_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employee_dashboard_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/employees_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/my_attendance_cubit.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/data/repos/hr_requests_repository_impl.dart';
import 'package:giroz_erp/features/hr_requests/data/repos/hr_requests_repository.dart';
import 'package:giroz_erp/features/kpi/data/datasources/manager_kpi_local_datasource.dart';
import 'package:giroz_erp/features/kpi/data/repos/employee_kpi_repository_impl.dart';
import 'package:giroz_erp/features/kpi/data/repos/manager_kpi_repository_impl.dart';
import 'package:giroz_erp/features/kpi/data/repos/employee_kpi_repository.dart';
import 'package:giroz_erp/features/kpi/data/repos/manager_kpi_repository.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_score_detail_cubit.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_scores_cubit.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/manager_kpi_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/leave_requests_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll_detail_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll_periods_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payslip_detail_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payslips_cubit.dart';
import 'package:giroz_erp/features/sales/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository_impl.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/logic/cubit/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/returns_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/sales_analytics_cubit.dart';
import 'package:giroz_erp/features/task_manager/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/task_manager/data/repos/task_manager_repository_impl.dart';
import 'package:giroz_erp/features/task_manager/data/repos/task_manager_repository.dart';
import 'package:giroz_erp/features/task_manager/logic/cubit/assignments_cubit.dart';
import 'package:giroz_erp/features/task_manager/logic/cubit/projects_cubit.dart';
import 'package:giroz_erp/features/task_manager/logic/cubit/tasks_cubit.dart';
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
  _registerDashboard();
  _registerSales();
  _registerHr();
  _registerTaskManager();
  _registerCrm();

  // Wire 401 → logout after AuthCubit exists.
  sl<ApiClient>().setUnauthorizedHandler(() => sl<AuthCubit>().logout());
}

void _registerNetwork() {
  sl.registerLazySingleton(() => TokenStorage());
  sl.registerLazySingleton(() => BiometricAuthService());
  sl.registerLazySingleton(
    () => ApiClient(tokenStorage: sl(), prefs: sl()),
  );
}

void _registerDashboard() {
  sl.registerLazySingleton(() => DashboardLocalDataSource());
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(sl()),
  );
  sl.registerFactory(() => DashboardCubit(repository: sl()));
}

void _registerProfile() {
  sl.registerLazySingleton(() => ProfileLocalDataSource());
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(sl()),
  );
  sl.registerFactory(() => ProfileCubit(repository: sl()));
}

void _registerAuth() {
  sl.registerLazySingleton(() => AuthLocalDataSource(sl()));
  sl.registerLazySingleton(() => AuthRemoteDataSource(sl()));
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remote: sl(),
      local: sl(),
      tokenStorage: sl(),
    ),
  );
  sl.registerLazySingleton(
    () => AuthCubit(
      repository: sl(),
      profileLocal: sl(),
    ),
  );
}

void _registerSales() {
  sl.registerLazySingleton(() => SalesLocalDataSource());
  sl.registerLazySingleton<SalesRepository>(
    () => SalesRepositoryImpl(sl()),
  );

  sl.registerFactory(() => SalesAnalyticsCubit(repository: sl()));
  sl.registerFactory(() => QuotationsCubit(repository: sl()));
  sl.registerFactory(() => OrdersCubit(repository: sl()));
  sl.registerFactory(() => DeliveriesCubit(repository: sl()));
  sl.registerFactory(() => ReturnsCubit(repository: sl()));
}

void _registerHr() {
  sl.registerLazySingleton(() => HrLocalDataSource());
  sl.registerLazySingleton(() => HrRemoteDataSource(sl()));
  sl.registerLazySingleton<HrRepository>(() => HrRepositoryImpl(sl()));
  sl.registerLazySingleton<HrRequestsRepository>(
    () => HrRequestsRepositoryImpl(sl()),
  );

  sl.registerFactory(() => EmployeesCubit(repository: sl()));
  sl.registerFactory(() => AttendanceCubit(repository: sl()));
  sl.registerFactory(
    () => EmployeeDashboardCubit(remote: sl(), biometric: sl()),
  );
  sl.registerFactory(() => MyAttendanceCubit(remote: sl()));
  sl.registerFactory(() => MyRequestsCubit(repository: sl()));
  sl.registerLazySingleton(() => ManagerKpiLocalDataSource());
  sl.registerLazySingleton<ManagerKpiRepository>(
    () => ManagerKpiRepositoryImpl(sl()),
  );
  sl.registerFactory(() => ManagerKpiListCubit(repository: sl()));
  sl.registerFactory(() => ManagerKpiDetailCubit(repository: sl()));

  sl.registerLazySingleton<EmployeeKpiRepository>(
    () => EmployeeKpiRepositoryImpl(sl()),
  );
  sl.registerFactory(() => KpiScoresCubit(repository: sl()));
  sl.registerFactory(() => KpiScoreDetailCubit(repository: sl()));
  sl.registerFactory(() => PayslipsCubit(remote: sl()));
  sl.registerFactory(() => PayslipDetailCubit(remote: sl()));
  sl.registerFactory(() => LeaveRequestsCubit(repository: sl()));
  sl.registerFactory(() => PayrollPeriodsCubit(repository: sl()));
  sl.registerFactory(() => PayrollDetailCubit(repository: sl()));
  sl.registerFactory(() => PayrollCubit(repository: sl()));
}

void _registerTaskManager() {
  sl.registerLazySingleton(() => TaskManagerLocalDataSource());
  sl.registerLazySingleton<TaskManagerRepository>(
    () => TaskManagerRepositoryImpl(sl()),
  );

  sl.registerFactory(() => TasksCubit(repository: sl()));
  sl.registerFactory(() => ProjectsCubit(repository: sl()));
  sl.registerFactory(() => AssignmentsCubit(repository: sl()));
}

void _registerCrm() {
  sl.registerLazySingleton<CrmRemoteDataSource>(
    () => CrmRemoteDataSource(sl<ApiClient>()),
  );
  sl.registerLazySingleton<CrmRepository>(
    () => CrmRepositoryImpl(sl<CrmRemoteDataSource>()),
  );

  sl.registerFactory<CrmCubit>(
    () => CrmCubit(repository: sl<CrmRepository>()),
  );
  sl.registerFactory<LeadsCubit>(
    () => LeadsCubit(repository: sl<CrmRepository>()),
  );
  sl.registerFactory<CustomersCubit>(
    () => CustomersCubit(repository: sl<CrmRepository>()),
  );
  sl.registerFactory<OpportunitiesCubit>(
    () => OpportunitiesCubit(repository: sl<CrmRepository>()),
  );
}
