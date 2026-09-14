import 'package:get_it/get_it.dart';
import 'package:giroz_erp/core/network/api_client.dart';
import 'package:giroz_erp/core/security/biometric_auth_service.dart';
import 'package:giroz_erp/core/storage/token_storage.dart';
import 'package:giroz_erp/features/settings/presentation/cubits/app_settings_cubit.dart';
import 'package:giroz_erp/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:giroz_erp/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:giroz_erp/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:giroz_erp/features/auth/domain/repositories/auth_repository.dart';
import 'package:giroz_erp/features/auth/domain/usecases/login_usecase.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:giroz_erp/features/dashboard/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:giroz_erp/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:giroz_erp/features/dashboard/domain/usecases/get_dashboard_metrics.dart';
import 'package:giroz_erp/features/dashboard/presentation/cubits/dashboard_cubit.dart';
import 'package:giroz_erp/features/profile/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:giroz_erp/features/profile/domain/repositories/profile_repository.dart';
import 'package:giroz_erp/features/profile/domain/usecases/profile_usecases.dart';
import 'package:giroz_erp/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:giroz_erp/features/settings/presentation/cubits/preferences_cubit.dart';
import 'package:giroz_erp/features/crm/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/crm/data/repositories/crm_repository_impl.dart';
import 'package:giroz_erp/features/crm/domain/repositories/crm_repository.dart';
import 'package:giroz_erp/features/crm/domain/usecases/crm_usecases.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_cubit.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/customers_cubit.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/leads_cubit.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/opportunities_cubit.dart';
import 'package:giroz_erp/features/hr/data/datasources/hr_remote_datasource.dart';
import 'package:giroz_erp/features/hr/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/hr/data/repositories/hr_repository_impl.dart';
import 'package:giroz_erp/features/hr/domain/repositories/hr_repository.dart';
import 'package:giroz_erp/features/hr/domain/usecases/hr_usecases.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/attendance_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/employee_dashboard_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/employees_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/my_attendance_cubit.dart';
import 'package:giroz_erp/features/hr_requests/presentation/cubits/my_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/data/repositories/hr_requests_repository_impl.dart';
import 'package:giroz_erp/features/hr_requests/domain/repositories/hr_requests_repository.dart';
import 'package:giroz_erp/features/hr_requests/domain/usecases/hr_requests_usecases.dart';
import 'package:giroz_erp/features/kpi/data/datasources/manager_kpi_local_datasource.dart';
import 'package:giroz_erp/features/kpi/data/repositories/employee_kpi_repository_impl.dart';
import 'package:giroz_erp/features/kpi/data/repositories/manager_kpi_repository_impl.dart';
import 'package:giroz_erp/features/kpi/domain/repositories/employee_kpi_repository.dart';
import 'package:giroz_erp/features/kpi/domain/repositories/manager_kpi_repository.dart';
import 'package:giroz_erp/features/kpi/domain/usecases/employee_kpi_usecases.dart';
import 'package:giroz_erp/features/kpi/domain/usecases/manager_kpi_usecases.dart';
import 'package:giroz_erp/features/kpi/presentation/cubits/kpi_score_detail_cubit.dart';
import 'package:giroz_erp/features/kpi/presentation/cubits/kpi_scores_cubit.dart';
import 'package:giroz_erp/features/kpi/presentation/cubits/manager_kpi_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/leave_requests_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/payroll_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/payroll_detail_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/payroll_periods_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/payslip_detail_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/payslips_cubit.dart';
import 'package:giroz_erp/features/sales/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/sales/data/repositories/sales_repository_impl.dart';
import 'package:giroz_erp/features/sales/domain/repositories/sales_repository.dart';
import 'package:giroz_erp/features/sales/domain/usecases/sales_usecases.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/orders_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/returns_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/sales_analytics_cubit.dart';
import 'package:giroz_erp/features/task_manager/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/task_manager/data/repositories/task_manager_repository_impl.dart';
import 'package:giroz_erp/features/task_manager/domain/repositories/task_manager_repository.dart';
import 'package:giroz_erp/features/task_manager/domain/usecases/task_manager_usecases.dart';
import 'package:giroz_erp/features/task_manager/presentation/cubits/assignments_cubit.dart';
import 'package:giroz_erp/features/task_manager/presentation/cubits/projects_cubit.dart';
import 'package:giroz_erp/features/task_manager/presentation/cubits/tasks_cubit.dart';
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
  sl.registerLazySingleton(() => ApiClient(tokenStorage: sl()));
}

void _registerDashboard() {
  sl.registerLazySingleton(() => DashboardLocalDataSource());
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetDashboardMetrics(sl()));
  sl.registerFactory(() => DashboardCubit(getDashboardMetrics: sl()));
}

void _registerProfile() {
  sl.registerLazySingleton(() => ProfileLocalDataSource());
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetProfile(sl()));
  sl.registerLazySingleton(() => UpdateTwoFactor(sl()));
  sl.registerLazySingleton(() => LogoutUser(sl()));
  sl.registerFactory(
    () => ProfileCubit(
      getProfile: sl(),
      updateTwoFactor: sl(),
      logoutUser: sl(),
    ),
  );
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
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RestoreSessionUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(
    () => AuthCubit(
      loginUseCase: sl(),
      restoreSessionUseCase: sl(),
      logoutUseCase: sl(),
      profileLocal: sl(),
    ),
  );
}

void _registerSales() {
  sl.registerLazySingleton(() => SalesLocalDataSource());
  sl.registerLazySingleton<SalesRepository>(
    () => SalesRepositoryImpl(sl()),
  );

  sl.registerLazySingleton(() => GetSalesDashboard(sl()));
  sl.registerLazySingleton(() => GetQuotations(sl()));
  sl.registerLazySingleton(() => AddQuotation(sl()));
  sl.registerLazySingleton(() => UpdateQuotation(sl()));
  sl.registerLazySingleton(() => GetOrders(sl()));
  sl.registerLazySingleton(() => AddOrder(sl()));
  sl.registerLazySingleton(() => UpdateOrder(sl()));
  sl.registerLazySingleton(() => GetDeliveries(sl()));
  sl.registerLazySingleton(() => AddDelivery(sl()));
  sl.registerLazySingleton(() => UpdateDelivery(sl()));
  sl.registerLazySingleton(() => GetReturns(sl()));
  sl.registerLazySingleton(() => AddReturn(sl()));
  sl.registerLazySingleton(() => UpdateReturn(sl()));

  sl.registerFactory(
    () => SalesAnalyticsCubit(getSalesDashboard: sl()),
  );
  sl.registerFactory(
    () => QuotationsCubit(
      getQuotations: sl(),
      addQuotation: sl(),
      updateQuotation: sl(),
    ),
  );
  sl.registerFactory(
    () => OrdersCubit(
      getOrders: sl(),
      addOrder: sl(),
      updateOrder: sl(),
    ),
  );
  sl.registerFactory(
    () => DeliveriesCubit(
      getDeliveries: sl(),
      addDelivery: sl(),
      updateDelivery: sl(),
    ),
  );
  sl.registerFactory(
    () => ReturnsCubit(
      getReturns: sl(),
      addReturn: sl(),
      updateReturn: sl(),
    ),
  );
}

void _registerHr() {
  sl.registerLazySingleton(() => HrLocalDataSource());
  sl.registerLazySingleton(() => HrRemoteDataSource(sl()));
  sl.registerLazySingleton<HrRepository>(() => HrRepositoryImpl(sl()));
  sl.registerLazySingleton<HrRequestsRepository>(
    () => HrRequestsRepositoryImpl(sl()),
  );

  sl.registerLazySingleton(() => GetEmployees(sl()));
  sl.registerLazySingleton(() => AddEmployee(sl()));
  sl.registerLazySingleton(() => UpdateEmployee(sl()));
  sl.registerLazySingleton(() => GetAttendance(sl()));
  sl.registerLazySingleton(() => AddAttendance(sl()));
  sl.registerLazySingleton(() => UpdateAttendance(sl()));
  sl.registerLazySingleton(() => GetLeaveRequests(sl()));
  sl.registerLazySingleton(() => AddLeaveRequest(sl()));
  sl.registerLazySingleton(() => UpdateLeaveRequest(sl()));
  sl.registerLazySingleton(() => GetPayroll(sl()));
  sl.registerLazySingleton(() => AddPayroll(sl()));
  sl.registerLazySingleton(() => UpdatePayroll(sl()));
  sl.registerLazySingleton(() => GetPayrollPeriods(sl()));
  sl.registerLazySingleton(() => GetPayrollPeriodById(sl()));
  sl.registerLazySingleton(() => UpdatePayrollEmployeeLine(sl()));
  sl.registerLazySingleton(() => ConfirmPayrollLines(sl()));
  sl.registerLazySingleton(() => GetMyRequests(sl()));
  sl.registerLazySingleton(() => GetRequestById(sl()));
  sl.registerLazySingleton(() => GetRequestTypes(sl()));
  sl.registerLazySingleton(() => CreateEmployeeRequest(sl()));
  sl.registerLazySingleton(() => UpdateEmployeeRequest(sl()));
  sl.registerLazySingleton(() => CancelEmployeeRequest(sl()));

  sl.registerFactory(
    () => EmployeesCubit(
      getEmployees: sl(),
      addEmployee: sl(),
      updateEmployee: sl(),
    ),
  );
  sl.registerFactory(
    () => AttendanceCubit(
      getAttendance: sl(),
      addAttendance: sl(),
      updateAttendance: sl(),
    ),
  );
  sl.registerFactory(
    () => EmployeeDashboardCubit(remote: sl(), biometric: sl()),
  );
  sl.registerFactory(() => MyAttendanceCubit(remote: sl()));
  sl.registerFactory(
    () => MyRequestsCubit(
      getMyRequests: sl(),
      getRequestById: sl(),
      getRequestTypes: sl(),
      createEmployeeRequest: sl(),
      updateEmployeeRequest: sl(),
      cancelEmployeeRequest: sl(),
    ),
  );
  sl.registerLazySingleton(() => ManagerKpiLocalDataSource());
  sl.registerLazySingleton<ManagerKpiRepository>(
    () => ManagerKpiRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetManagerKpiEmployees(sl()));
  sl.registerLazySingleton(() => GetManagerKpiEmployeeById(sl()));
  sl.registerLazySingleton(() => GetManagerKpiScore(sl()));
  sl.registerLazySingleton(() => UpdateManagerKpiAttribute(sl()));
  sl.registerLazySingleton(() => ConfirmManagerKpiScore(sl()));
  sl.registerFactory(
    () => ManagerKpiListCubit(getEmployees: sl()),
  );
  sl.registerFactory(
    () => ManagerKpiDetailCubit(
      getEmployeeById: sl(),
      getScore: sl(),
      updateAttribute: sl(),
      confirmScore: sl(),
    ),
  );

  sl.registerLazySingleton<EmployeeKpiRepository>(
    () => EmployeeKpiRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetKpiScores(sl()));
  sl.registerLazySingleton(() => GetKpiScoreDetail(sl()));
  sl.registerFactory(() => KpiScoresCubit(getScores: sl()));
  sl.registerFactory(() => KpiScoreDetailCubit(getDetail: sl()));
  sl.registerFactory(() => PayslipsCubit(remote: sl()));
  sl.registerFactory(() => PayslipDetailCubit(remote: sl()));
  sl.registerFactory(
    () => LeaveRequestsCubit(
      getLeaveRequests: sl(),
      addLeaveRequest: sl(),
      updateLeaveRequest: sl(),
    ),
  );
  sl.registerFactory(
    () => PayrollPeriodsCubit(getPayrollPeriods: sl()),
  );
  sl.registerFactory(
    () => PayrollDetailCubit(
      getById: sl(),
      getPeriods: sl(),
      updateLine: sl(),
      confirmLines: sl(),
    ),
  );
  sl.registerFactory(
    () => PayrollCubit(
      getPayroll: sl(),
      addPayroll: sl(),
      updatePayroll: sl(),
    ),
  );
}

void _registerTaskManager() {
  sl.registerLazySingleton(() => TaskManagerLocalDataSource());
  sl.registerLazySingleton<TaskManagerRepository>(
    () => TaskManagerRepositoryImpl(sl()),
  );

  sl.registerLazySingleton(() => GetTasks(sl()));
  sl.registerLazySingleton(() => AddTask(sl()));
  sl.registerLazySingleton(() => UpdateTask(sl()));
  sl.registerLazySingleton(() => GetProjects(sl()));
  sl.registerLazySingleton(() => AddProject(sl()));
  sl.registerLazySingleton(() => UpdateProject(sl()));
  sl.registerLazySingleton(() => GetAssignments(sl()));
  sl.registerLazySingleton(() => AddAssignment(sl()));
  sl.registerLazySingleton(() => UpdateAssignment(sl()));

  sl.registerFactory(
    () => TasksCubit(
      getTasks: sl(),
      addTask: sl(),
      updateTask: sl(),
    ),
  );
  sl.registerFactory(
    () => ProjectsCubit(
      getProjects: sl(),
      addProject: sl(),
      updateProject: sl(),
    ),
  );
  sl.registerFactory(
    () => AssignmentsCubit(
      getAssignments: sl(),
      addAssignment: sl(),
      updateAssignment: sl(),
    ),
  );
}

void _registerCrm() {
  sl.registerLazySingleton<CrmLocalDataSource>(() => CrmLocalDataSource());
  sl.registerLazySingleton<CrmRepository>(
    () => CrmRepositoryImpl(sl<CrmLocalDataSource>()),
  );

  sl.registerLazySingleton<GetCrmAnalytics>(
    () => GetCrmAnalytics(sl<CrmRepository>()),
  );
  sl.registerLazySingleton<GetLeads>(() => GetLeads(sl<CrmRepository>()));
  sl.registerLazySingleton<AddLead>(() => AddLead(sl<CrmRepository>()));
  sl.registerLazySingleton<UpdateLead>(() => UpdateLead(sl<CrmRepository>()));
  sl.registerLazySingleton<GetCustomers>(
    () => GetCustomers(sl<CrmRepository>()),
  );
  sl.registerLazySingleton<AddCustomer>(
    () => AddCustomer(sl<CrmRepository>()),
  );
  sl.registerLazySingleton<UpdateCustomer>(
    () => UpdateCustomer(sl<CrmRepository>()),
  );
  sl.registerLazySingleton<GetOpportunities>(
    () => GetOpportunities(sl<CrmRepository>()),
  );
  sl.registerLazySingleton<AddOpportunity>(
    () => AddOpportunity(sl<CrmRepository>()),
  );
  sl.registerLazySingleton<UpdateOpportunity>(
    () => UpdateOpportunity(sl<CrmRepository>()),
  );

  sl.registerFactory<CrmCubit>(
    () => CrmCubit(
      getCrmAnalytics: sl<GetCrmAnalytics>(),
      getLeads: sl<GetLeads>(),
      addLeadUseCase: sl<AddLead>(),
      updateLead: sl<UpdateLead>(),
      getCustomers: sl<GetCustomers>(),
      addCustomer: sl<AddCustomer>(),
      updateCustomer: sl<UpdateCustomer>(),
    ),
  );
  sl.registerFactory<LeadsCubit>(
    () => LeadsCubit(
      getLeads: sl<GetLeads>(),
      addLead: sl<AddLead>(),
      updateLead: sl<UpdateLead>(),
    ),
  );
  sl.registerFactory<CustomersCubit>(
    () => CustomersCubit(
      getCustomers: sl<GetCustomers>(),
      addCustomer: sl<AddCustomer>(),
      updateCustomer: sl<UpdateCustomer>(),
    ),
  );
  sl.registerFactory<OpportunitiesCubit>(
    () => OpportunitiesCubit(
      getOpportunities: sl<GetOpportunities>(),
      addOpportunity: sl<AddOpportunity>(),
      updateOpportunity: sl<UpdateOpportunity>(),
    ),
  );
}
