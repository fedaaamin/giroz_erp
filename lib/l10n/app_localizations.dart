import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Giroz ERP'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @sales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get sales;

  /// No description provided for @hr.
  ///
  /// In en, this message translates to:
  /// **'HR'**
  String get hr;

  /// No description provided for @taskManager.
  ///
  /// In en, this message translates to:
  /// **'Task Manager'**
  String get taskManager;

  /// No description provided for @crm.
  ///
  /// In en, this message translates to:
  /// **'CRM'**
  String get crm;

  /// No description provided for @tracker.
  ///
  /// In en, this message translates to:
  /// **'Tracker'**
  String get tracker;

  /// No description provided for @trackerMap.
  ///
  /// In en, this message translates to:
  /// **'Team Map'**
  String get trackerMap;

  /// No description provided for @trackerKpis.
  ///
  /// In en, this message translates to:
  /// **'KPIs'**
  String get trackerKpis;

  /// No description provided for @trackerTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get trackerTasks;

  /// No description provided for @trackerApprovals.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get trackerApprovals;

  /// No description provided for @trackerHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get trackerHome;

  /// No description provided for @trackerRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get trackerRoute;

  /// No description provided for @trackerStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get trackerStock;

  /// No description provided for @trackerInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get trackerInvoices;

  /// No description provided for @trackerMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get trackerMore;

  /// No description provided for @trackerProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get trackerProfile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightMode;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkMode;

  /// No description provided for @systemMode.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemMode;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @receive.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get receive;

  /// No description provided for @returnedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Returned Quantity'**
  String get returnedQuantity;

  /// No description provided for @deliveredQuantity.
  ///
  /// In en, this message translates to:
  /// **'Delivered Quantity'**
  String get deliveredQuantity;

  /// No description provided for @issueNote.
  ///
  /// In en, this message translates to:
  /// **'Issue Note'**
  String get issueNote;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResults;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGeneric;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @placeholderReady.
  ///
  /// In en, this message translates to:
  /// **'Placeholder screen — ready for design'**
  String get placeholderReady;

  /// No description provided for @quotations.
  ///
  /// In en, this message translates to:
  /// **'Quotations'**
  String get quotations;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @deliveries.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get deliveries;

  /// No description provided for @returns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get returns;

  /// No description provided for @employees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get employees;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @attendanceMonthHistory.
  ///
  /// In en, this message translates to:
  /// **'{count} records this month'**
  String attendanceMonthHistory(int count);

  /// No description provided for @noAttendanceThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No attendance records for this month'**
  String get noAttendanceThisMonth;

  /// No description provided for @attendanceMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Attendance'**
  String get attendanceMonthTitle;

  /// No description provided for @attendanceMonthSummary.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} days completed checkout'**
  String attendanceMonthSummary(int completed, int total);

  /// No description provided for @presentLabel.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get presentLabel;

  /// No description provided for @lateLabel.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get lateLabel;

  /// No description provided for @entryTime.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get entryTime;

  /// No description provided for @exitTime.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitTime;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// No description provided for @daysShort.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get daysShort;

  /// No description provided for @leaveRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get leaveRequests;

  /// No description provided for @payroll.
  ///
  /// In en, this message translates to:
  /// **'Payroll'**
  String get payroll;

  /// No description provided for @latest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get latest;

  /// No description provided for @confirmSelected.
  ///
  /// In en, this message translates to:
  /// **'Confirm Selected'**
  String get confirmSelected;

  /// No description provided for @editable.
  ///
  /// In en, this message translates to:
  /// **'Editable'**
  String get editable;

  /// No description provided for @cycleType.
  ///
  /// In en, this message translates to:
  /// **'Cycle Type'**
  String get cycleType;

  /// No description provided for @totalGrossSalary.
  ///
  /// In en, this message translates to:
  /// **'Total Gross Salary'**
  String get totalGrossSalary;

  /// No description provided for @totalTaxes.
  ///
  /// In en, this message translates to:
  /// **'Total Taxes'**
  String get totalTaxes;

  /// No description provided for @totalBonuses.
  ///
  /// In en, this message translates to:
  /// **'Total Bonuses'**
  String get totalBonuses;

  /// No description provided for @totalDeduction.
  ///
  /// In en, this message translates to:
  /// **'Total Deduction'**
  String get totalDeduction;

  /// No description provided for @totalNetSalary.
  ///
  /// In en, this message translates to:
  /// **'Total Net Salary'**
  String get totalNetSalary;

  /// No description provided for @benefit.
  ///
  /// In en, this message translates to:
  /// **'Benefit'**
  String get benefit;

  /// No description provided for @totalLoans.
  ///
  /// In en, this message translates to:
  /// **'Total Loans'**
  String get totalLoans;

  /// No description provided for @paidLoans.
  ///
  /// In en, this message translates to:
  /// **'Paid loans'**
  String get paidLoans;

  /// No description provided for @unpaidLoans.
  ///
  /// In en, this message translates to:
  /// **'Unpaid loans'**
  String get unpaidLoans;

  /// No description provided for @paymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment Status'**
  String get paymentStatus;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @latestEditableHint.
  ///
  /// In en, this message translates to:
  /// **'Only the latest payroll can be edited and confirmed.'**
  String get latestEditableHint;

  /// No description provided for @searchPayroll.
  ///
  /// In en, this message translates to:
  /// **'Search payroll by name or date'**
  String get searchPayroll;

  /// No description provided for @noPayrollFound.
  ///
  /// In en, this message translates to:
  /// **'No payroll periods found'**
  String get noPayrollFound;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No results match your search'**
  String get noSearchResults;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @projects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projects;

  /// No description provided for @assignments.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get assignments;

  /// No description provided for @leads.
  ///
  /// In en, this message translates to:
  /// **'Leads'**
  String get leads;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @opportunities.
  ///
  /// In en, this message translates to:
  /// **'Opportunities'**
  String get opportunities;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get inProgress;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @won.
  ///
  /// In en, this message translates to:
  /// **'Won'**
  String get won;

  /// No description provided for @lost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get lost;

  /// No description provided for @dashboardWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Giroz ERP'**
  String get dashboardWelcome;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select a module to get started. Screens are stubs awaiting your designs.'**
  String get dashboardSubtitle;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemsCount(int count);

  /// No description provided for @erpBrand.
  ///
  /// In en, this message translates to:
  /// **'ERP'**
  String get erpBrand;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your organization efficiently'**
  String get loginSubtitle;

  /// No description provided for @emailOrUsername.
  ///
  /// In en, this message translates to:
  /// **'Email or Username'**
  String get emailOrUsername;

  /// No description provided for @emailOrUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'Nexus@enterprise.com'**
  String get emailOrUsernameHint;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'••••••••'**
  String get passwordHint;

  /// No description provided for @companyId.
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get companyId;

  /// No description provided for @companyIdHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Company Name'**
  String get companyIdHint;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Password recovery coming soon'**
  String get forgotPasswordComingSoon;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @authFieldsRequired.
  ///
  /// In en, this message translates to:
  /// **'All fields are required'**
  String get authFieldsRequired;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email, password, or company ID'**
  String get authInvalidCredentials;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach HR server. Check internet and try again.'**
  String get authNetworkError;

  /// No description provided for @loginDemoAccountsHint.
  ///
  /// In en, this message translates to:
  /// **'API login uses real HR users.\nDemo manager: manager@giroz.com / 123456\nDemo employee: employee@giroz.com / 123456'**
  String get loginDemoAccountsHint;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @employeePortal.
  ///
  /// In en, this message translates to:
  /// **'Employee portal'**
  String get employeePortal;

  /// No description provided for @employeeRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get employeeRequests;

  /// No description provided for @employeeHomeTasksHint.
  ///
  /// In en, this message translates to:
  /// **'View and update your assigned tasks'**
  String get employeeHomeTasksHint;

  /// No description provided for @employeeHomeAttendanceHint.
  ///
  /// In en, this message translates to:
  /// **'Check your attendance record'**
  String get employeeHomeAttendanceHint;

  /// No description provided for @employeeHomeRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'Submit and track HR requests'**
  String get employeeHomeRequestsHint;

  /// No description provided for @employeeHomeProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Account and security settings'**
  String get employeeHomeProfileHint;

  /// No description provided for @hrCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check In'**
  String get hrCheckIn;

  /// No description provided for @hrCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Check Out'**
  String get hrCheckOut;

  /// No description provided for @hrForceCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Force check out (reset)'**
  String get hrForceCheckOut;

  /// No description provided for @hrCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked In'**
  String get hrCheckedIn;

  /// No description provided for @hrCheckedOut.
  ///
  /// In en, this message translates to:
  /// **'Checked Out'**
  String get hrCheckedOut;

  /// No description provided for @hrCheckInHint.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint, face ID, and location are required for check-in/out'**
  String get hrCheckInHint;

  /// No description provided for @hrSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get hrSummary;

  /// No description provided for @hrWorkHours.
  ///
  /// In en, this message translates to:
  /// **'Work Hours'**
  String get hrWorkHours;

  /// No description provided for @hrVacationBalance.
  ///
  /// In en, this message translates to:
  /// **'Vacation Balance'**
  String get hrVacationBalance;

  /// No description provided for @hrPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'Pending Requests'**
  String get hrPendingRequests;

  /// No description provided for @hrApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get hrApproved;

  /// No description provided for @hrUnitDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get hrUnitDays;

  /// No description provided for @hrUnitHours.
  ///
  /// In en, this message translates to:
  /// **'hrs'**
  String get hrUnitHours;

  /// No description provided for @hrUnitDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'days left'**
  String get hrUnitDaysLeft;

  /// No description provided for @hrEnableLocation.
  ///
  /// In en, this message translates to:
  /// **'Enable location'**
  String get hrEnableLocation;

  /// No description provided for @hrBiometricReasonCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Verify fingerprint or Face ID to check in'**
  String get hrBiometricReasonCheckIn;

  /// No description provided for @hrBiometricReasonCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Verify fingerprint or Face ID to check out'**
  String get hrBiometricReasonCheckOut;

  /// No description provided for @hrBiometricRequired.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or Face ID required for check-in/out'**
  String get hrBiometricRequired;

  /// No description provided for @hrBiometricUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Set up fingerprint or Face ID on this device'**
  String get hrBiometricUnavailable;

  /// No description provided for @hrBiometricCanceled.
  ///
  /// In en, this message translates to:
  /// **'Biometric verification canceled'**
  String get hrBiometricCanceled;

  /// No description provided for @hrKpi.
  ///
  /// In en, this message translates to:
  /// **'KPI'**
  String get hrKpi;

  /// No description provided for @myKpis.
  ///
  /// In en, this message translates to:
  /// **'My KPIs'**
  String get myKpis;

  /// No description provided for @teamKpis.
  ///
  /// In en, this message translates to:
  /// **'Team KPIs'**
  String get teamKpis;

  /// No description provided for @cycles.
  ///
  /// In en, this message translates to:
  /// **'cycles'**
  String get cycles;

  /// No description provided for @kpiCycleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} cycles'**
  String kpiCycleCount(int count);

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get notAvailable;

  /// No description provided for @hrMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get hrMore;

  /// No description provided for @payslips.
  ///
  /// In en, this message translates to:
  /// **'Payslips'**
  String get payslips;

  /// No description provided for @payslipDetails.
  ///
  /// In en, this message translates to:
  /// **'Payslip Details'**
  String get payslipDetails;

  /// No description provided for @payslipHistory.
  ///
  /// In en, this message translates to:
  /// **'Payslip history'**
  String get payslipHistory;

  /// No description provided for @noPayslipsFound.
  ///
  /// In en, this message translates to:
  /// **'No payslips found'**
  String get noPayslipsFound;

  /// No description provided for @yearlySummary.
  ///
  /// In en, this message translates to:
  /// **'Yearly summary'**
  String get yearlySummary;

  /// No description provided for @netSalary.
  ///
  /// In en, this message translates to:
  /// **'Net salary'**
  String get netSalary;

  /// No description provided for @grossSalary.
  ///
  /// In en, this message translates to:
  /// **'Gross salary'**
  String get grossSalary;

  /// No description provided for @basicSalary.
  ///
  /// In en, this message translates to:
  /// **'Basic salary'**
  String get basicSalary;

  /// No description provided for @taxes.
  ///
  /// In en, this message translates to:
  /// **'Taxes'**
  String get taxes;

  /// No description provided for @insurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get insurance;

  /// No description provided for @loanRepayments.
  ///
  /// In en, this message translates to:
  /// **'Loan repayments'**
  String get loanRepayments;

  /// No description provided for @loanDeduction.
  ///
  /// In en, this message translates to:
  /// **'Loan deduction'**
  String get loanDeduction;

  /// No description provided for @remainingLoan.
  ///
  /// In en, this message translates to:
  /// **'Remaining loan'**
  String get remainingLoan;

  /// No description provided for @totalDeductions.
  ///
  /// In en, this message translates to:
  /// **'Total deductions'**
  String get totalDeductions;

  /// No description provided for @bonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get bonus;

  /// No description provided for @bonuses.
  ///
  /// In en, this message translates to:
  /// **'Bonuses'**
  String get bonuses;

  /// No description provided for @totalBonus.
  ///
  /// In en, this message translates to:
  /// **'Total bonus'**
  String get totalBonus;

  /// No description provided for @otherEarnings.
  ///
  /// In en, this message translates to:
  /// **'Other earnings'**
  String get otherEarnings;

  /// No description provided for @overtimePay.
  ///
  /// In en, this message translates to:
  /// **'Overtime pay'**
  String get overtimePay;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @earnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earnings;

  /// No description provided for @deductions.
  ///
  /// In en, this message translates to:
  /// **'Deductions'**
  String get deductions;

  /// No description provided for @attendanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Attendance summary'**
  String get attendanceSummary;

  /// No description provided for @salaryBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Salary breakdown'**
  String get salaryBreakdown;

  /// No description provided for @workingDays.
  ///
  /// In en, this message translates to:
  /// **'Working days'**
  String get workingDays;

  /// No description provided for @presentDays.
  ///
  /// In en, this message translates to:
  /// **'Present days'**
  String get presentDays;

  /// No description provided for @absentDays.
  ///
  /// In en, this message translates to:
  /// **'Absent days'**
  String get absentDays;

  /// No description provided for @overtimeHours.
  ///
  /// In en, this message translates to:
  /// **'Overtime hours'**
  String get overtimeHours;

  /// No description provided for @myAttendance.
  ///
  /// In en, this message translates to:
  /// **'My Attendance'**
  String get myAttendance;

  /// No description provided for @requestDetails.
  ///
  /// In en, this message translates to:
  /// **'Request Details'**
  String get requestDetails;

  /// No description provided for @loanAmount.
  ///
  /// In en, this message translates to:
  /// **'Loan amount'**
  String get loanAmount;

  /// No description provided for @monthlyRepayment.
  ///
  /// In en, this message translates to:
  /// **'Monthly repayment'**
  String get monthlyRepayment;

  /// No description provided for @requestedTime.
  ///
  /// In en, this message translates to:
  /// **'Requested time'**
  String get requestedTime;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutes;

  /// No description provided for @updated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get updated;

  /// No description provided for @approvingManager.
  ///
  /// In en, this message translates to:
  /// **'Approving manager'**
  String get approvingManager;

  /// No description provided for @approvingHr.
  ///
  /// In en, this message translates to:
  /// **'Approving HR'**
  String get approvingHr;

  /// No description provided for @rejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Rejection reason'**
  String get rejectionReason;

  /// No description provided for @rejectedBy.
  ///
  /// In en, this message translates to:
  /// **'Rejected by'**
  String get rejectedBy;

  /// No description provided for @request.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get request;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @myRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Requests'**
  String get myRequestsTitle;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAll;

  /// No description provided for @searchByRequestTypeOrId.
  ///
  /// In en, this message translates to:
  /// **'Search by request type or ID'**
  String get searchByRequestTypeOrId;

  /// No description provided for @showingRequestsCount.
  ///
  /// In en, this message translates to:
  /// **'Showing {count} requests'**
  String showingRequestsCount(int count);

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @hiUser.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String hiUser(String name);

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @mainModules.
  ///
  /// In en, this message translates to:
  /// **'Main Modules'**
  String get mainModules;

  /// No description provided for @modulesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No modules here'**
  String get modulesEmpty;

  /// No description provided for @favoriteDashboard.
  ///
  /// In en, this message translates to:
  /// **'Favorite Dashboard'**
  String get favoriteDashboard;

  /// No description provided for @newLead.
  ///
  /// In en, this message translates to:
  /// **'New Lead'**
  String get newLead;

  /// No description provided for @newLeadSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add prospect to CRM.'**
  String get newLeadSubtitle;

  /// No description provided for @newTask.
  ///
  /// In en, this message translates to:
  /// **'New Task'**
  String get newTask;

  /// No description provided for @newTaskSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule a follow-up.'**
  String get newTaskSubtitle;

  /// No description provided for @taskAction.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get taskAction;

  /// No description provided for @attendanceAction.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendanceAction;

  /// No description provided for @payrollAction.
  ///
  /// In en, this message translates to:
  /// **'Payroll'**
  String get payrollAction;

  /// No description provided for @payrollSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage disbursements.'**
  String get payrollSubtitle;

  /// No description provided for @generateReport.
  ///
  /// In en, this message translates to:
  /// **'Generate Report'**
  String get generateReport;

  /// No description provided for @generateReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create PDF analytic.'**
  String get generateReportSubtitle;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @totalSales.
  ///
  /// In en, this message translates to:
  /// **'Total Sales'**
  String get totalSales;

  /// No description provided for @revenueWinRatio.
  ///
  /// In en, this message translates to:
  /// **'Revenue Win Ratio'**
  String get revenueWinRatio;

  /// No description provided for @efficiencyOptimized.
  ///
  /// In en, this message translates to:
  /// **'Efficiency Optimized'**
  String get efficiencyOptimized;

  /// No description provided for @firstWeek.
  ///
  /// In en, this message translates to:
  /// **'1st Week'**
  String get firstWeek;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @salesAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Sales Analytics'**
  String get salesAnalytics;

  /// No description provided for @hrOverview.
  ///
  /// In en, this message translates to:
  /// **'HR Overview'**
  String get hrOverview;

  /// No description provided for @crmManagement.
  ///
  /// In en, this message translates to:
  /// **'CRM Management'**
  String get crmManagement;

  /// No description provided for @inventoryFlow.
  ///
  /// In en, this message translates to:
  /// **'Inventory Flow'**
  String get inventoryFlow;

  /// No description provided for @appMode.
  ///
  /// In en, this message translates to:
  /// **'App Mode'**
  String get appMode;

  /// No description provided for @profileAndSecurity.
  ///
  /// In en, this message translates to:
  /// **'Profile & Security'**
  String get profileAndSecurity;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal Details'**
  String get personalDetails;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @residentialAddress.
  ///
  /// In en, this message translates to:
  /// **'Residential Address'**
  String get residentialAddress;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @twoFactorAuth.
  ///
  /// In en, this message translates to:
  /// **'Two-Factor Auth'**
  String get twoFactorAuth;

  /// No description provided for @twoFactorEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled via Authenticator'**
  String get twoFactorEnabled;

  /// No description provided for @twoFactorDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get twoFactorDisabled;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Logout?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirmMessage;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @administrator.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get administrator;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @activeEmployees.
  ///
  /// In en, this message translates to:
  /// **'Active Employees'**
  String get activeEmployees;

  /// No description provided for @attendanceOverview.
  ///
  /// In en, this message translates to:
  /// **'Attendance Overview'**
  String get attendanceOverview;

  /// No description provided for @leaveRequestsCount.
  ///
  /// In en, this message translates to:
  /// **'Leave Requests'**
  String get leaveRequestsCount;

  /// No description provided for @leadsPipeline.
  ///
  /// In en, this message translates to:
  /// **'Leads Pipeline'**
  String get leadsPipeline;

  /// No description provided for @conversionRate.
  ///
  /// In en, this message translates to:
  /// **'Conversion Rate'**
  String get conversionRate;

  /// No description provided for @stockFlow.
  ///
  /// In en, this message translates to:
  /// **'Stock Flow'**
  String get stockFlow;

  /// No description provided for @lowStockAlerts.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Alerts'**
  String get lowStockAlerts;

  /// No description provided for @presentRate.
  ///
  /// In en, this message translates to:
  /// **'Present Rate'**
  String get presentRate;

  /// No description provided for @exitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitConfirmTitle;

  /// No description provided for @exitConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure to exit?'**
  String get exitConfirmMessage;

  /// No description provided for @crmKpiTargeted.
  ///
  /// In en, this message translates to:
  /// **'Targeted'**
  String get crmKpiTargeted;

  /// No description provided for @crmKpiClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get crmKpiClosed;

  /// No description provided for @crmKpiPipeline.
  ///
  /// In en, this message translates to:
  /// **'Pipeline'**
  String get crmKpiPipeline;

  /// No description provided for @crmKpiRate.
  ///
  /// In en, this message translates to:
  /// **'Close Rate'**
  String get crmKpiRate;

  /// No description provided for @crmTrendStable.
  ///
  /// In en, this message translates to:
  /// **'stable'**
  String get crmTrendStable;

  /// No description provided for @crmSalesStages.
  ///
  /// In en, this message translates to:
  /// **'Sales Stages'**
  String get crmSalesStages;

  /// No description provided for @crmSuccessRate.
  ///
  /// In en, this message translates to:
  /// **'Success Rate'**
  String get crmSuccessRate;

  /// No description provided for @crmCampaignPerformance.
  ///
  /// In en, this message translates to:
  /// **'Campaign Performance'**
  String get crmCampaignPerformance;

  /// No description provided for @crmCampaignBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Channel reach breakdown'**
  String get crmCampaignBreakdown;

  /// No description provided for @crmRevenueWinRatio.
  ///
  /// In en, this message translates to:
  /// **'Revenue Win Ratio'**
  String get crmRevenueWinRatio;

  /// No description provided for @crmDealsWon.
  ///
  /// In en, this message translates to:
  /// **'Deals Won'**
  String get crmDealsWon;

  /// No description provided for @crmDealsLost.
  ///
  /// In en, this message translates to:
  /// **'Deals Lost'**
  String get crmDealsLost;

  /// No description provided for @crmNavDeletedLeads.
  ///
  /// In en, this message translates to:
  /// **'Deleted Leads'**
  String get crmNavDeletedLeads;

  /// No description provided for @crmNavTickets.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get crmNavTickets;

  /// No description provided for @crmNavFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get crmNavFeedback;

  /// No description provided for @crmKpiOverview.
  ///
  /// In en, this message translates to:
  /// **'KPI Overview'**
  String get crmKpiOverview;

  /// No description provided for @crmAllLeads.
  ///
  /// In en, this message translates to:
  /// **'All Leads'**
  String get crmAllLeads;

  /// No description provided for @crmShowingAllStages.
  ///
  /// In en, this message translates to:
  /// **'Showing: All Stages'**
  String get crmShowingAllStages;

  /// No description provided for @crmShowingStage.
  ///
  /// In en, this message translates to:
  /// **'Showing: {stage}'**
  String crmShowingStage(String stage);

  /// No description provided for @crmMoveBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Action Restricted'**
  String get crmMoveBlockedTitle;

  /// No description provided for @crmMoveBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Leads can only move forward in the pipeline. Backward moves are not allowed.'**
  String get crmMoveBlockedBody;

  /// No description provided for @crmAcknowledge.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge'**
  String get crmAcknowledge;

  /// No description provided for @crmQuotationDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quotation Details'**
  String get crmQuotationDetailsTitle;

  /// No description provided for @crmCreateQuotationTitle.
  ///
  /// In en, this message translates to:
  /// **'Create New Quotation for {leadName}?'**
  String crmCreateQuotationTitle(String leadName);

  /// No description provided for @crmCreateQuotationBody.
  ///
  /// In en, this message translates to:
  /// **'The lead will move to Quotation stage and open the quotation form.'**
  String get crmCreateQuotationBody;

  /// No description provided for @crmMustCreateQuotationTitle.
  ///
  /// In en, this message translates to:
  /// **'Quotation required'**
  String get crmMustCreateQuotationTitle;

  /// No description provided for @crmMustCreateQuotationBody.
  ///
  /// In en, this message translates to:
  /// **'You have not created a quotation for this lead yet. Create the quotation first and move the lead to the Quotation stage before skipping ahead.'**
  String get crmMustCreateQuotationBody;

  /// No description provided for @crmCreateQuotation.
  ///
  /// In en, this message translates to:
  /// **'Create Quotation'**
  String get crmCreateQuotation;

  /// No description provided for @crmQuotationLinked.
  ///
  /// In en, this message translates to:
  /// **'Quotation saved and linked to lead'**
  String get crmQuotationLinked;

  /// No description provided for @crmQuotationNumber.
  ///
  /// In en, this message translates to:
  /// **'Quotation Number'**
  String get crmQuotationNumber;

  /// No description provided for @crmQuotationFreezeTitle.
  ///
  /// In en, this message translates to:
  /// **'Quotation Finalization Check'**
  String get crmQuotationFreezeTitle;

  /// No description provided for @crmQuotationFreezeBody.
  ///
  /// In en, this message translates to:
  /// **'Moving past the Quotation stage will freeze the quotation amount. Do you want to proceed?'**
  String get crmQuotationFreezeBody;

  /// No description provided for @crmConfirmProceed.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Proceed'**
  String get crmConfirmProceed;

  /// No description provided for @crmMoveToNegotiateTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to Negotiation?'**
  String get crmMoveToNegotiateTitle;

  /// No description provided for @crmMoveToNegotiateBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to move {leadName} to the Negotiate stage?'**
  String crmMoveToNegotiateBody(String leadName);

  /// No description provided for @crmMovedToNegotiate.
  ///
  /// In en, this message translates to:
  /// **'Lead moved to Negotiate stage'**
  String get crmMovedToNegotiate;

  /// No description provided for @crmCreateSalesOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Sales Order?'**
  String get crmCreateSalesOrderTitle;

  /// No description provided for @crmCreateSalesOrderBody.
  ///
  /// In en, this message translates to:
  /// **'Moving this lead to Closed Win will automatically generate a new Sales Order for {customerName}. Do you want to proceed?'**
  String crmCreateSalesOrderBody(String customerName);

  /// No description provided for @crmCreateAndConfirm.
  ///
  /// In en, this message translates to:
  /// **'Create & Confirm'**
  String get crmCreateAndConfirm;

  /// No description provided for @crmClosedWonSalesOrderCreated.
  ///
  /// In en, this message translates to:
  /// **'Lead updated to Closed Win & Sales Order {orderNumber} created successfully!'**
  String crmClosedWonSalesOrderCreated(String orderNumber);

  /// No description provided for @crmSkipStagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip Stages?'**
  String get crmSkipStagesTitle;

  /// No description provided for @crmSkipStagesBody.
  ///
  /// In en, this message translates to:
  /// **'You are skipping intermediate stages (Quotation / Action phases). Are you sure you want to fast-track this opportunity?'**
  String get crmSkipStagesBody;

  /// No description provided for @crmClosedWonTitle.
  ///
  /// In en, this message translates to:
  /// **'Close as Won'**
  String get crmClosedWonTitle;

  /// No description provided for @crmFinalDealValue.
  ///
  /// In en, this message translates to:
  /// **'Final Deal Value'**
  String get crmFinalDealValue;

  /// No description provided for @crmCloseDate.
  ///
  /// In en, this message translates to:
  /// **'Close Date'**
  String get crmCloseDate;

  /// No description provided for @crmFeedbackNotes.
  ///
  /// In en, this message translates to:
  /// **'Feedback notes (optional)'**
  String get crmFeedbackNotes;

  /// No description provided for @crmMarkWon.
  ///
  /// In en, this message translates to:
  /// **'Mark as Won'**
  String get crmMarkWon;

  /// No description provided for @crmClosedLostTitle.
  ///
  /// In en, this message translates to:
  /// **'Reason for Loss'**
  String get crmClosedLostTitle;

  /// No description provided for @crmClosedLostBody.
  ///
  /// In en, this message translates to:
  /// **'Select a mandatory reason before closing this opportunity as lost.'**
  String get crmClosedLostBody;

  /// No description provided for @crmMarkLost.
  ///
  /// In en, this message translates to:
  /// **'Mark as Lost'**
  String get crmMarkLost;

  /// No description provided for @crmAdvancedSearch.
  ///
  /// In en, this message translates to:
  /// **'Advanced Search'**
  String get crmAdvancedSearch;

  /// No description provided for @crmSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get crmSearchLabel;

  /// No description provided for @crmSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get crmSearchHint;

  /// No description provided for @crmSalesPersons.
  ///
  /// In en, this message translates to:
  /// **'Sales Persons'**
  String get crmSalesPersons;

  /// No description provided for @crmSelectSalesPerson.
  ///
  /// In en, this message translates to:
  /// **'Please select...'**
  String get crmSelectSalesPerson;

  /// No description provided for @crmCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get crmCustomer;

  /// No description provided for @crmSelectCustomer.
  ///
  /// In en, this message translates to:
  /// **'Please select...'**
  String get crmSelectCustomer;

  /// No description provided for @crmSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get crmSource;

  /// No description provided for @crmSelectSource.
  ///
  /// In en, this message translates to:
  /// **'Please select...'**
  String get crmSelectSource;

  /// No description provided for @crmSourceCampaign.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get crmSourceCampaign;

  /// No description provided for @crmSourceOutside.
  ///
  /// In en, this message translates to:
  /// **'outside'**
  String get crmSourceOutside;

  /// No description provided for @crmSourceOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get crmSourceOther;

  /// No description provided for @crmCampaignChannel.
  ///
  /// In en, this message translates to:
  /// **'Campaign Channel'**
  String get crmCampaignChannel;

  /// No description provided for @crmFromDate.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get crmFromDate;

  /// No description provided for @crmFromDateHint.
  ///
  /// In en, this message translates to:
  /// **'From Date'**
  String get crmFromDateHint;

  /// No description provided for @crmToDate.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get crmToDate;

  /// No description provided for @crmToDateHint.
  ///
  /// In en, this message translates to:
  /// **'To Date'**
  String get crmToDateHint;

  /// No description provided for @crmFromText.
  ///
  /// In en, this message translates to:
  /// **'From Text'**
  String get crmFromText;

  /// No description provided for @crmFromTextHint.
  ///
  /// In en, this message translates to:
  /// **'From Text'**
  String get crmFromTextHint;

  /// No description provided for @crmChannelsOutCampaign.
  ///
  /// In en, this message translates to:
  /// **'Channels Out Campaign'**
  String get crmChannelsOutCampaign;

  /// No description provided for @crmSelectChannel.
  ///
  /// In en, this message translates to:
  /// **'Select Channel'**
  String get crmSelectChannel;

  /// No description provided for @crmApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get crmApplyFilters;

  /// No description provided for @crmResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get crmResetFilters;

  /// No description provided for @crmAddNewLead.
  ///
  /// In en, this message translates to:
  /// **'Add New Lead'**
  String get crmAddNewLead;

  /// No description provided for @crmNewLeadBreadcrumb.
  ///
  /// In en, this message translates to:
  /// **'CRM / New Lead Entry'**
  String get crmNewLeadBreadcrumb;

  /// No description provided for @crmPrimaryDetails.
  ///
  /// In en, this message translates to:
  /// **'Primary Details'**
  String get crmPrimaryDetails;

  /// No description provided for @crmContactChannels.
  ///
  /// In en, this message translates to:
  /// **'Contact Channels'**
  String get crmContactChannels;

  /// No description provided for @crmSalesData.
  ///
  /// In en, this message translates to:
  /// **'Sales Data'**
  String get crmSalesData;

  /// No description provided for @crmAdditionalNotes.
  ///
  /// In en, this message translates to:
  /// **'Additional Notes'**
  String get crmAdditionalNotes;

  /// No description provided for @crmLeadName.
  ///
  /// In en, this message translates to:
  /// **'Lead Name'**
  String get crmLeadName;

  /// No description provided for @crmLeadNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ahmed Mansour'**
  String get crmLeadNameHint;

  /// No description provided for @crmCompanyName.
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get crmCompanyName;

  /// No description provided for @crmCompanyNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Nexus Solutions'**
  String get crmCompanyNameHint;

  /// No description provided for @crmEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get crmEmailAddress;

  /// No description provided for @crmEmailHint.
  ///
  /// In en, this message translates to:
  /// **'ahmed.m@company.com'**
  String get crmEmailHint;

  /// No description provided for @crmPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get crmPhoneNumber;

  /// No description provided for @crmPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'+20 1XX XXX XXXX'**
  String get crmPhoneHint;

  /// No description provided for @crmLeadStatus.
  ///
  /// In en, this message translates to:
  /// **'Lead Status'**
  String get crmLeadStatus;

  /// No description provided for @crmTargetedAmount.
  ///
  /// In en, this message translates to:
  /// **'Targeted Amount'**
  String get crmTargetedAmount;

  /// No description provided for @crmEstimatedValue.
  ///
  /// In en, this message translates to:
  /// **'Estimated Value'**
  String get crmEstimatedValue;

  /// No description provided for @crmAssignedSalesperson.
  ///
  /// In en, this message translates to:
  /// **'Assigned Salesperson'**
  String get crmAssignedSalesperson;

  /// No description provided for @crmNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Enter important details about the lead\'s requirements, meeting summaries, or special instructions...'**
  String get crmNotesHint;

  /// No description provided for @crmSaveLead.
  ///
  /// In en, this message translates to:
  /// **'Save Lead'**
  String get crmSaveLead;

  /// No description provided for @crmFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get crmFieldRequired;

  /// No description provided for @crmInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get crmInvalidEmail;

  /// No description provided for @crmLeadCreated.
  ///
  /// In en, this message translates to:
  /// **'Lead saved'**
  String get crmLeadCreated;

  /// No description provided for @crmClientLabel.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get crmClientLabel;

  /// No description provided for @crmLeadIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Lead ID'**
  String get crmLeadIdLabel;

  /// No description provided for @crmAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get crmAmount;

  /// No description provided for @crmAmountClosed.
  ///
  /// In en, this message translates to:
  /// **'Amount Closed'**
  String get crmAmountClosed;

  /// No description provided for @crmAmountLost.
  ///
  /// In en, this message translates to:
  /// **'Amount Lost'**
  String get crmAmountLost;

  /// No description provided for @crmVendor.
  ///
  /// In en, this message translates to:
  /// **'Vendor'**
  String get crmVendor;

  /// No description provided for @crmVendorPhone.
  ///
  /// In en, this message translates to:
  /// **'Vendor Phone'**
  String get crmVendorPhone;

  /// No description provided for @crmSalesOrders.
  ///
  /// In en, this message translates to:
  /// **'Sales Orders'**
  String get crmSalesOrders;

  /// No description provided for @crmAssignedAdmin.
  ///
  /// In en, this message translates to:
  /// **'Assigned Admin'**
  String get crmAssignedAdmin;

  /// No description provided for @crmQuotationNo.
  ///
  /// In en, this message translates to:
  /// **'Quotation No.'**
  String get crmQuotationNo;

  /// No description provided for @crmTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get crmTabOverview;

  /// No description provided for @crmTabTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get crmTabTimeline;

  /// No description provided for @crmTabNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get crmTabNotes;

  /// No description provided for @crmTabFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get crmTabFiles;

  /// No description provided for @crmContactInformation.
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get crmContactInformation;

  /// No description provided for @crmPrimaryMobile.
  ///
  /// In en, this message translates to:
  /// **'Primary Mobile'**
  String get crmPrimaryMobile;

  /// No description provided for @crmBusinessAddress.
  ///
  /// In en, this message translates to:
  /// **'Business Address'**
  String get crmBusinessAddress;

  /// No description provided for @crmProductInterest.
  ///
  /// In en, this message translates to:
  /// **'Product Interest'**
  String get crmProductInterest;

  /// No description provided for @crmPrimaryCategory.
  ///
  /// In en, this message translates to:
  /// **'Primary Category'**
  String get crmPrimaryCategory;

  /// No description provided for @crmEstimatedUsers.
  ///
  /// In en, this message translates to:
  /// **'Estimated Users'**
  String get crmEstimatedUsers;

  /// No description provided for @crmDecisionStage.
  ///
  /// In en, this message translates to:
  /// **'Decision Stage'**
  String get crmDecisionStage;

  /// No description provided for @crmPrivateNotes.
  ///
  /// In en, this message translates to:
  /// **'Private Notes'**
  String get crmPrivateNotes;

  /// No description provided for @crmAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add Note'**
  String get crmAddNote;

  /// No description provided for @crmNoNotesYet.
  ///
  /// In en, this message translates to:
  /// **'No internal notes for this lead yet.'**
  String get crmNoNotesYet;

  /// No description provided for @crmNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No phone number on this lead'**
  String get crmNoPhone;

  /// No description provided for @crmCalling.
  ///
  /// In en, this message translates to:
  /// **'Calling'**
  String get crmCalling;

  /// No description provided for @crmEditLead.
  ///
  /// In en, this message translates to:
  /// **'Edit Lead'**
  String get crmEditLead;

  /// No description provided for @crmAddComment.
  ///
  /// In en, this message translates to:
  /// **'Add Comment'**
  String get crmAddComment;

  /// No description provided for @crmCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Write your comment...'**
  String get crmCommentHint;

  /// No description provided for @crmPostComment.
  ///
  /// In en, this message translates to:
  /// **'Post Comment'**
  String get crmPostComment;

  /// No description provided for @crmCommentAdded.
  ///
  /// In en, this message translates to:
  /// **'Comment added'**
  String get crmCommentAdded;

  /// No description provided for @crmDeleteNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete note?'**
  String get crmDeleteNoteTitle;

  /// No description provided for @crmDeleteNoteBody.
  ///
  /// In en, this message translates to:
  /// **'Remove this note from the lead?\n\n\"{preview}\"'**
  String crmDeleteNoteBody(String preview);

  /// No description provided for @crmNoteRemoved.
  ///
  /// In en, this message translates to:
  /// **'Note removed'**
  String get crmNoteRemoved;

  /// No description provided for @crmLeadUpdated.
  ///
  /// In en, this message translates to:
  /// **'Lead updated'**
  String get crmLeadUpdated;

  /// No description provided for @crmStageMovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Stage changed'**
  String get crmStageMovedTitle;

  /// No description provided for @crmStageMovedBody.
  ///
  /// In en, this message translates to:
  /// **'{actor} moved this lead from {from} to {to}'**
  String crmStageMovedBody(String actor, String from, String to);

  /// No description provided for @crmStageMovedToBody.
  ///
  /// In en, this message translates to:
  /// **'{actor} moved this lead to {to}'**
  String crmStageMovedToBody(String actor, String to);

  /// No description provided for @crmStageMovedFromBody.
  ///
  /// In en, this message translates to:
  /// **'{actor} moved this lead from {from}'**
  String crmStageMovedFromBody(String actor, String from);

  /// No description provided for @crmStageCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get crmStageCreatedTitle;

  /// No description provided for @crmStageCreatedBody.
  ///
  /// In en, this message translates to:
  /// **'{actor} created this lead'**
  String crmStageCreatedBody(String actor);

  /// No description provided for @crmNoStageHistory.
  ///
  /// In en, this message translates to:
  /// **'No stage move history yet.'**
  String get crmNoStageHistory;

  /// No description provided for @crmSameCustomerLeads.
  ///
  /// In en, this message translates to:
  /// **'Customer leads ({count})'**
  String crmSameCustomerLeads(int count);

  /// No description provided for @crmNoSameCustomerLeads.
  ///
  /// In en, this message translates to:
  /// **'No other leads for this customer.'**
  String get crmNoSameCustomerLeads;

  /// No description provided for @crmCurrentLead.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get crmCurrentLead;

  /// No description provided for @crmCustomerDetails.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get crmCustomerDetails;

  /// No description provided for @crmThisLeadDetails.
  ///
  /// In en, this message translates to:
  /// **'This Lead Details'**
  String get crmThisLeadDetails;

  /// No description provided for @crmCustomerLeadsCount.
  ///
  /// In en, this message translates to:
  /// **'Leads count'**
  String get crmCustomerLeadsCount;

  /// No description provided for @crmCustomerPipelineValue.
  ///
  /// In en, this message translates to:
  /// **'Pipeline value'**
  String get crmCustomerPipelineValue;

  /// No description provided for @crmAllCustomerLeadsDetails.
  ///
  /// In en, this message translates to:
  /// **'All leads for this customer'**
  String get crmAllCustomerLeadsDetails;

  /// No description provided for @crmAllCustomerLeadsDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Shown because this lead is Closed Won or Closed Lost.'**
  String get crmAllCustomerLeadsDetailsHint;

  /// No description provided for @crmSameCustomerLeadsClosedHint.
  ///
  /// In en, this message translates to:
  /// **'Full lead details for every customer lead appear when this lead is Closed Won or Closed Lost.'**
  String get crmSameCustomerLeadsClosedHint;

  /// No description provided for @crmMergedCustomerCards.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get crmMergedCustomerCards;

  /// No description provided for @crmMergedLeadsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} merged leads'**
  String crmMergedLeadsCount(int count);

  /// No description provided for @crmLeadsTotalCount.
  ///
  /// In en, this message translates to:
  /// **'{count} leads total'**
  String crmLeadsTotalCount(int count);

  /// No description provided for @crmAddFile.
  ///
  /// In en, this message translates to:
  /// **'Add file'**
  String get crmAddFile;

  /// No description provided for @crmSaveFiles.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get crmSaveFiles;

  /// No description provided for @crmNoFiles.
  ///
  /// In en, this message translates to:
  /// **'No files yet'**
  String get crmNoFiles;

  /// No description provided for @crmFilesSaved.
  ///
  /// In en, this message translates to:
  /// **'Files saved'**
  String get crmFilesSaved;

  /// No description provided for @crmFileDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String crmFileDownloaded(String path);

  /// No description provided for @crmFileMissing.
  ///
  /// In en, this message translates to:
  /// **'File not found'**
  String get crmFileMissing;

  /// No description provided for @crmFilePickFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not add file'**
  String get crmFilePickFailed;

  /// No description provided for @crmDeleteFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove file?'**
  String get crmDeleteFileTitle;

  /// No description provided for @crmDeleteFileBody.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from this lead?'**
  String crmDeleteFileBody(String name);

  /// No description provided for @crmFileRemoved.
  ///
  /// In en, this message translates to:
  /// **'File removed'**
  String get crmFileRemoved;

  /// No description provided for @crmFileRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove file'**
  String get crmFileRemoveFailed;

  /// No description provided for @crmPendingFilesHint.
  ///
  /// In en, this message translates to:
  /// **'New files — tap Save to keep them on this lead'**
  String get crmPendingFilesHint;

  /// No description provided for @crmSearchDeletedLeadsHint.
  ///
  /// In en, this message translates to:
  /// **'Search deleted leads...'**
  String get crmSearchDeletedLeadsHint;

  /// No description provided for @crmNoDeletedLeadsFound.
  ///
  /// In en, this message translates to:
  /// **'No Deleted Leads Found'**
  String get crmNoDeletedLeadsFound;

  /// No description provided for @crmRestoreLead.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get crmRestoreLead;

  /// No description provided for @crmPermanentDelete.
  ///
  /// In en, this message translates to:
  /// **'Permanent Delete'**
  String get crmPermanentDelete;

  /// No description provided for @crmPermanentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete lead?'**
  String get crmPermanentDeleteTitle;

  /// No description provided for @crmPermanentDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\" forever? This cannot be undone.'**
  String crmPermanentDeleteBody(String title);

  /// No description provided for @crmLeadRestored.
  ///
  /// In en, this message translates to:
  /// **'Lead restored to CRM'**
  String get crmLeadRestored;

  /// No description provided for @crmLeadPermanentlyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Lead permanently deleted'**
  String get crmLeadPermanentlyDeleted;

  /// No description provided for @crmReasonForDeletion.
  ///
  /// In en, this message translates to:
  /// **'Reason for Deletion'**
  String get crmReasonForDeletion;

  /// No description provided for @crmDeletionReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason from the list below'**
  String get crmDeletionReasonHint;

  /// No description provided for @crmAddNewDeletionReason.
  ///
  /// In en, this message translates to:
  /// **'+ Add New Reason'**
  String get crmAddNewDeletionReason;

  /// No description provided for @crmCustomDeletionReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Enter custom reason'**
  String get crmCustomDeletionReasonHint;

  /// No description provided for @crmSaveReason.
  ///
  /// In en, this message translates to:
  /// **'Save Reason'**
  String get crmSaveReason;

  /// No description provided for @crmDeleteLead.
  ///
  /// In en, this message translates to:
  /// **'Delete Lead'**
  String get crmDeleteLead;

  /// No description provided for @crmLeadDeleted.
  ///
  /// In en, this message translates to:
  /// **'Lead moved to Deleted Leads'**
  String get crmLeadDeleted;

  /// No description provided for @crmDeletedLeadTitle.
  ///
  /// In en, this message translates to:
  /// **'Lead title'**
  String get crmDeletedLeadTitle;

  /// No description provided for @crmDeletedLeadDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get crmDeletedLeadDescription;

  /// No description provided for @crmDeletedLeadIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get crmDeletedLeadIcon;

  /// No description provided for @crmDeletedLeadErrorAccent.
  ///
  /// In en, this message translates to:
  /// **'Highlight as critical'**
  String get crmDeletedLeadErrorAccent;

  /// No description provided for @crmReasonErrorAccent.
  ///
  /// In en, this message translates to:
  /// **'Highlight as error reason'**
  String get crmReasonErrorAccent;

  /// No description provided for @crmDeletedLeadAdded.
  ///
  /// In en, this message translates to:
  /// **'Deleted lead added'**
  String get crmDeletedLeadAdded;

  /// No description provided for @crmDeletedLeadUpdated.
  ///
  /// In en, this message translates to:
  /// **'Deleted lead updated'**
  String get crmDeletedLeadUpdated;

  /// No description provided for @crmDeletedLeadRemoved.
  ///
  /// In en, this message translates to:
  /// **'Deleted lead removed'**
  String get crmDeletedLeadRemoved;

  /// No description provided for @crmDeleteDeletedLeadTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove deleted lead?'**
  String get crmDeleteDeletedLeadTitle;

  /// No description provided for @crmDeleteDeletedLeadBody.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\" from the deleted leads list?'**
  String crmDeleteDeletedLeadBody(String title);

  /// No description provided for @crmStageOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Pipeline step {step}'**
  String crmStageOrderHint(int step);

  /// No description provided for @crmStagesTitle.
  ///
  /// In en, this message translates to:
  /// **'CRM Stages'**
  String get crmStagesTitle;

  /// No description provided for @crmSearchStagesHint.
  ///
  /// In en, this message translates to:
  /// **'Search stages...'**
  String get crmSearchStagesHint;

  /// No description provided for @crmNoStagesFound.
  ///
  /// In en, this message translates to:
  /// **'No stages match your search'**
  String get crmNoStagesFound;

  /// No description provided for @crmStageHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} Hours'**
  String crmStageHours(int hours);

  /// No description provided for @crmStageActionQuotation.
  ///
  /// In en, this message translates to:
  /// **'Quotation'**
  String get crmStageActionQuotation;

  /// No description provided for @crmStageActionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get crmStageActionConfirm;

  /// No description provided for @crmStageActionOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get crmStageActionOrder;

  /// No description provided for @crmStageActionSalesOrder.
  ///
  /// In en, this message translates to:
  /// **'Sales Order'**
  String get crmStageActionSalesOrder;

  /// No description provided for @crmStageActionClosedLose.
  ///
  /// In en, this message translates to:
  /// **'Closed Lose'**
  String get crmStageActionClosedLose;

  /// No description provided for @crmAddStage.
  ///
  /// In en, this message translates to:
  /// **'Add Stage'**
  String get crmAddStage;

  /// No description provided for @crmEditStage.
  ///
  /// In en, this message translates to:
  /// **'Edit Stage'**
  String get crmEditStage;

  /// No description provided for @crmStageTitleEn.
  ///
  /// In en, this message translates to:
  /// **'Title (English)'**
  String get crmStageTitleEn;

  /// No description provided for @crmStageTitleAr.
  ///
  /// In en, this message translates to:
  /// **'Title (Arabic)'**
  String get crmStageTitleAr;

  /// No description provided for @crmStageHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get crmStageHoursLabel;

  /// No description provided for @crmStageNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Stage no.'**
  String get crmStageNumberLabel;

  /// No description provided for @crmStageUseSalesOrder.
  ///
  /// In en, this message translates to:
  /// **'Use Sales Order action'**
  String get crmStageUseSalesOrder;

  /// No description provided for @crmStageAdded.
  ///
  /// In en, this message translates to:
  /// **'Stage added'**
  String get crmStageAdded;

  /// No description provided for @crmStageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Stage updated'**
  String get crmStageUpdated;

  /// No description provided for @crmStageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Stage deleted'**
  String get crmStageDeleted;

  /// No description provided for @crmDeleteStageTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete stage?'**
  String get crmDeleteStageTitle;

  /// No description provided for @crmDeleteStageBody.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\" from CRM stages?'**
  String crmDeleteStageBody(String title);

  /// No description provided for @crmStageMapHint.
  ///
  /// In en, this message translates to:
  /// **'Map status (unique across stages)'**
  String get crmStageMapHint;

  /// No description provided for @crmStageSelectStatus.
  ///
  /// In en, this message translates to:
  /// **'Select status'**
  String get crmStageSelectStatus;

  /// No description provided for @crmSaveStageConfig.
  ///
  /// In en, this message translates to:
  /// **'Save Stage Mapping'**
  String get crmSaveStageConfig;

  /// No description provided for @crmStageConfigSaved.
  ///
  /// In en, this message translates to:
  /// **'Stage mapping saved'**
  String get crmStageConfigSaved;

  /// No description provided for @crmStageConfigInvalid.
  ///
  /// In en, this message translates to:
  /// **'Fix stage mapping before saving'**
  String get crmStageConfigInvalid;

  /// No description provided for @crmStageDuplicateWarning.
  ///
  /// In en, this message translates to:
  /// **'{status} is already mapped to another stage.'**
  String crmStageDuplicateWarning(String status);

  /// No description provided for @crmStageEmptyMappings.
  ///
  /// In en, this message translates to:
  /// **'Map a status for every stage before saving.'**
  String get crmStageEmptyMappings;

  /// No description provided for @crmAddTicket.
  ///
  /// In en, this message translates to:
  /// **'Add Ticket'**
  String get crmAddTicket;

  /// No description provided for @crmEditTicket.
  ///
  /// In en, this message translates to:
  /// **'Edit Ticket'**
  String get crmEditTicket;

  /// No description provided for @crmTicketTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Ticket title'**
  String get crmTicketTitleHint;

  /// No description provided for @crmTicketDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get crmTicketDescription;

  /// No description provided for @crmTicketStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get crmTicketStatus;

  /// No description provided for @crmSearchTicketsHint.
  ///
  /// In en, this message translates to:
  /// **'Search tickets...'**
  String get crmSearchTicketsHint;

  /// No description provided for @crmNoTicketsFound.
  ///
  /// In en, this message translates to:
  /// **'No tickets found'**
  String get crmNoTicketsFound;

  /// No description provided for @crmTicketAdded.
  ///
  /// In en, this message translates to:
  /// **'Ticket added'**
  String get crmTicketAdded;

  /// No description provided for @crmTicketUpdated.
  ///
  /// In en, this message translates to:
  /// **'Ticket updated'**
  String get crmTicketUpdated;

  /// No description provided for @crmTicketDeleted.
  ///
  /// In en, this message translates to:
  /// **'Ticket deleted'**
  String get crmTicketDeleted;

  /// No description provided for @crmDeleteTicketTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete ticket?'**
  String get crmDeleteTicketTitle;

  /// No description provided for @crmDeleteTicketBody.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\" from tickets?'**
  String crmDeleteTicketBody(String title);

  /// No description provided for @crmAddFeedback.
  ///
  /// In en, this message translates to:
  /// **'Add Feedback'**
  String get crmAddFeedback;

  /// No description provided for @crmEditFeedback.
  ///
  /// In en, this message translates to:
  /// **'Edit Feedback'**
  String get crmEditFeedback;

  /// No description provided for @crmFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get crmFeedbackTitle;

  /// No description provided for @crmFeedbackBody.
  ///
  /// In en, this message translates to:
  /// **'Feedback details'**
  String get crmFeedbackBody;

  /// No description provided for @crmFeedbackRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get crmFeedbackRating;

  /// No description provided for @crmSearchFeedbackHint.
  ///
  /// In en, this message translates to:
  /// **'Search feedback...'**
  String get crmSearchFeedbackHint;

  /// No description provided for @crmNoFeedbackFound.
  ///
  /// In en, this message translates to:
  /// **'No feedback found'**
  String get crmNoFeedbackFound;

  /// No description provided for @crmFeedbackAdded.
  ///
  /// In en, this message translates to:
  /// **'Feedback added'**
  String get crmFeedbackAdded;

  /// No description provided for @crmFeedbackUpdated.
  ///
  /// In en, this message translates to:
  /// **'Feedback updated'**
  String get crmFeedbackUpdated;

  /// No description provided for @crmFeedbackDeleted.
  ///
  /// In en, this message translates to:
  /// **'Feedback deleted'**
  String get crmFeedbackDeleted;

  /// No description provided for @crmDeleteFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete feedback?'**
  String get crmDeleteFeedbackTitle;

  /// No description provided for @crmDeleteFeedbackBody.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\" from feedback?'**
  String crmDeleteFeedbackBody(String title);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @widgetMenu.
  ///
  /// In en, this message translates to:
  /// **'Widget Menu'**
  String get widgetMenu;

  /// No description provided for @widgetCategorySalesDashboard.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get widgetCategorySalesDashboard;

  /// No description provided for @widgetCategoryCrmDashboard.
  ///
  /// In en, this message translates to:
  /// **'Customer Lead (CRM)'**
  String get widgetCategoryCrmDashboard;

  /// No description provided for @widgetCategoryTasksDashboard.
  ///
  /// In en, this message translates to:
  /// **'Task Management'**
  String get widgetCategoryTasksDashboard;

  /// No description provided for @widgetCategoryHrDashboard.
  ///
  /// In en, this message translates to:
  /// **'Human Resources (HR)'**
  String get widgetCategoryHrDashboard;

  /// No description provided for @widgetSalesCards.
  ///
  /// In en, this message translates to:
  /// **'Sales Cards'**
  String get widgetSalesCards;

  /// No description provided for @widgetSalesOrders.
  ///
  /// In en, this message translates to:
  /// **'Sales Orders'**
  String get widgetSalesOrders;

  /// No description provided for @widgetSalesNetPerformance.
  ///
  /// In en, this message translates to:
  /// **'Net Performance Overview'**
  String get widgetSalesNetPerformance;

  /// No description provided for @widgetSalesQuotationsByStatus.
  ///
  /// In en, this message translates to:
  /// **'Quotations by Status'**
  String get widgetSalesQuotationsByStatus;

  /// No description provided for @widgetSalesOrdersByStatus.
  ///
  /// In en, this message translates to:
  /// **'Sales Orders by Status'**
  String get widgetSalesOrdersByStatus;

  /// No description provided for @widgetSalesTopCustomers.
  ///
  /// In en, this message translates to:
  /// **'Top Customers'**
  String get widgetSalesTopCustomers;

  /// No description provided for @widgetSalesPerformanceRankings.
  ///
  /// In en, this message translates to:
  /// **'Performance Rankings'**
  String get widgetSalesPerformanceRankings;

  /// No description provided for @widgetTargetedKpi.
  ///
  /// In en, this message translates to:
  /// **'Targeted KPI'**
  String get widgetTargetedKpi;

  /// No description provided for @widgetClosedKpi.
  ///
  /// In en, this message translates to:
  /// **'Closed KPI'**
  String get widgetClosedKpi;

  /// No description provided for @widgetPipelineKpi.
  ///
  /// In en, this message translates to:
  /// **'Pipeline KPI'**
  String get widgetPipelineKpi;

  /// No description provided for @widgetRateKpi.
  ///
  /// In en, this message translates to:
  /// **'Rate KPI'**
  String get widgetRateKpi;

  /// No description provided for @widgetSalesStagesRadial.
  ///
  /// In en, this message translates to:
  /// **'Sales Stages Radial'**
  String get widgetSalesStagesRadial;

  /// No description provided for @chartAddedToHome.
  ///
  /// In en, this message translates to:
  /// **'Added to Favorite Dashboard'**
  String get chartAddedToHome;

  /// No description provided for @chartRemovedFromHome.
  ///
  /// In en, this message translates to:
  /// **'Removed from Favorite Dashboard'**
  String get chartRemovedFromHome;

  /// No description provided for @widgetTaskStatus.
  ///
  /// In en, this message translates to:
  /// **'Task Status'**
  String get widgetTaskStatus;

  /// No description provided for @widgetPriorityMatrix.
  ///
  /// In en, this message translates to:
  /// **'Priority Matrix'**
  String get widgetPriorityMatrix;

  /// No description provided for @widgetProjectOverview.
  ///
  /// In en, this message translates to:
  /// **'Project Overview'**
  String get widgetProjectOverview;

  /// No description provided for @widgetAttendanceGauge.
  ///
  /// In en, this message translates to:
  /// **'Attendance Gauge'**
  String get widgetAttendanceGauge;

  /// No description provided for @widgetPayrollSummary.
  ///
  /// In en, this message translates to:
  /// **'Payroll Summary'**
  String get widgetPayrollSummary;

  /// No description provided for @widgetTotalEmployees.
  ///
  /// In en, this message translates to:
  /// **'Total Employees'**
  String get widgetTotalEmployees;

  /// No description provided for @widgetPayrollByDepartment.
  ///
  /// In en, this message translates to:
  /// **'Payroll by Department'**
  String get widgetPayrollByDepartment;

  /// No description provided for @widgetEmployeeDistribution.
  ///
  /// In en, this message translates to:
  /// **'Employee Distribution'**
  String get widgetEmployeeDistribution;

  /// No description provided for @widgetPayslipAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Payslip Analysis'**
  String get widgetPayslipAnalysis;

  /// No description provided for @widgetPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get widgetPriorityHigh;

  /// No description provided for @widgetPriorityMed.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get widgetPriorityMed;

  /// No description provided for @widgetPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get widgetPriorityLow;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @customize.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get customize;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show More'**
  String get showMore;

  /// No description provided for @openWidgetMenu.
  ///
  /// In en, this message translates to:
  /// **'Open Widget Menu'**
  String get openWidgetMenu;

  /// No description provided for @favoriteWidgetsHint.
  ///
  /// In en, this message translates to:
  /// **'Pick module charts & widgets for your Favorite Dashboard'**
  String get favoriteWidgetsHint;

  /// No description provided for @favoriteWidgetsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No widgets selected. Tap Customize to add some.'**
  String get favoriteWidgetsEmpty;

  /// No description provided for @favoriteWidgetsMax.
  ///
  /// In en, this message translates to:
  /// **'You can choose up to {count} favorites'**
  String favoriteWidgetsMax(int count);

  /// No description provided for @salesDashboard.
  ///
  /// In en, this message translates to:
  /// **'Sales Dashboard'**
  String get salesDashboard;

  /// No description provided for @netPerformanceOverview.
  ///
  /// In en, this message translates to:
  /// **'Net Performance Overview'**
  String get netPerformanceOverview;

  /// No description provided for @totalSalesSold.
  ///
  /// In en, this message translates to:
  /// **'Total Sales Sold'**
  String get totalSalesSold;

  /// No description provided for @returnsLabel.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get returnsLabel;

  /// No description provided for @netRevenue.
  ///
  /// In en, this message translates to:
  /// **'Net Revenue'**
  String get netRevenue;

  /// No description provided for @quotationsByStatus.
  ///
  /// In en, this message translates to:
  /// **'Quotations by Status'**
  String get quotationsByStatus;

  /// No description provided for @salesOrdersByStatus.
  ///
  /// In en, this message translates to:
  /// **'Sales Orders by Status'**
  String get salesOrdersByStatus;

  /// No description provided for @topCustomers.
  ///
  /// In en, this message translates to:
  /// **'Top Customers'**
  String get topCustomers;

  /// No description provided for @salesCustomerDetails.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get salesCustomerDetails;

  /// No description provided for @salesPersonDetails.
  ///
  /// In en, this message translates to:
  /// **'Sales Person Details'**
  String get salesPersonDetails;

  /// No description provided for @salesTeamDetails.
  ///
  /// In en, this message translates to:
  /// **'Sales Team Details'**
  String get salesTeamDetails;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @rank.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get rank;

  /// No description provided for @tier.
  ///
  /// In en, this message translates to:
  /// **'Tier'**
  String get tier;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileName;

  /// No description provided for @performanceRankings.
  ///
  /// In en, this message translates to:
  /// **'Performance Rankings'**
  String get performanceRankings;

  /// No description provided for @salesTeams.
  ///
  /// In en, this message translates to:
  /// **'Sales Teams'**
  String get salesTeams;

  /// No description provided for @quotes.
  ///
  /// In en, this message translates to:
  /// **'Quotes'**
  String get quotes;

  /// No description provided for @logistics.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get logistics;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @partially.
  ///
  /// In en, this message translates to:
  /// **'Partially'**
  String get partially;

  /// No description provided for @fully.
  ///
  /// In en, this message translates to:
  /// **'Fully'**
  String get fully;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show Less'**
  String get showLess;

  /// No description provided for @filterOptions.
  ///
  /// In en, this message translates to:
  /// **'Filter Options'**
  String get filterOptions;

  /// No description provided for @dateRangeType.
  ///
  /// In en, this message translates to:
  /// **'Date Range Type'**
  String get dateRangeType;

  /// No description provided for @selectUsers.
  ///
  /// In en, this message translates to:
  /// **'Select Users'**
  String get selectUsers;

  /// No description provided for @selectCustomers.
  ///
  /// In en, this message translates to:
  /// **'Select Customers'**
  String get selectCustomers;

  /// No description provided for @pleaseSelect.
  ///
  /// In en, this message translates to:
  /// **'Please select...'**
  String get pleaseSelect;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @dateRangeThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get dateRangeThisMonth;

  /// No description provided for @dateRangeLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get dateRangeLastMonth;

  /// No description provided for @dateRangeThisQuarter.
  ///
  /// In en, this message translates to:
  /// **'This Quarter'**
  String get dateRangeThisQuarter;

  /// No description provided for @dateRangeThisYear.
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get dateRangeThisYear;

  /// No description provided for @dateRangeLastYear.
  ///
  /// In en, this message translates to:
  /// **'Last Year'**
  String get dateRangeLastYear;

  /// No description provided for @dateRangeAllTime.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get dateRangeAllTime;

  /// No description provided for @salesOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales Orders'**
  String get salesOrdersTitle;

  /// No description provided for @advancedSearch.
  ///
  /// In en, this message translates to:
  /// **'Advanced Search'**
  String get advancedSearch;

  /// No description provided for @allSalesRepresentatives.
  ///
  /// In en, this message translates to:
  /// **'All Sales Representatives'**
  String get allSalesRepresentatives;

  /// No description provided for @searchCustomerOrId.
  ///
  /// In en, this message translates to:
  /// **'Search customer or ID...'**
  String get searchCustomerOrId;

  /// No description provided for @quotation.
  ///
  /// In en, this message translates to:
  /// **'Quotation'**
  String get quotation;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer Name'**
  String get customerName;

  /// No description provided for @orderDate.
  ///
  /// In en, this message translates to:
  /// **'Order Date'**
  String get orderDate;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// No description provided for @addNewSalesOrder.
  ///
  /// In en, this message translates to:
  /// **'Add New Sales Order'**
  String get addNewSalesOrder;

  /// No description provided for @selectCustomer.
  ///
  /// In en, this message translates to:
  /// **'Select Customer'**
  String get selectCustomer;

  /// No description provided for @createNewCustomer.
  ///
  /// In en, this message translates to:
  /// **'Create new customer'**
  String get createNewCustomer;

  /// No description provided for @createCustomerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Create customer is not available yet'**
  String get createCustomerUnavailable;

  /// No description provided for @createCustomer.
  ///
  /// In en, this message translates to:
  /// **'Create Customer'**
  String get createCustomer;

  /// No description provided for @representativeName.
  ///
  /// In en, this message translates to:
  /// **'Representative Name'**
  String get representativeName;

  /// No description provided for @pleaseChoosePaymentTerm.
  ///
  /// In en, this message translates to:
  /// **'Please Choose Payment Term'**
  String get pleaseChoosePaymentTerm;

  /// No description provided for @customerPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Customer Payment Method'**
  String get customerPaymentMethod;

  /// No description provided for @pleaseChooseCustomerPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Please Choose Customer Payment Method'**
  String get pleaseChooseCustomerPaymentMethod;

  /// No description provided for @customerAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get customerAddress;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @pleaseChooseCountry.
  ///
  /// In en, this message translates to:
  /// **'Please choose country'**
  String get pleaseChooseCountry;

  /// No description provided for @government.
  ///
  /// In en, this message translates to:
  /// **'Government'**
  String get government;

  /// No description provided for @pleaseChooseGovernment.
  ///
  /// In en, this message translates to:
  /// **'Please choose government'**
  String get pleaseChooseGovernment;

  /// No description provided for @communication.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get communication;

  /// No description provided for @selectCustomerHint.
  ///
  /// In en, this message translates to:
  /// **'Select a customer...'**
  String get selectCustomerHint;

  /// No description provided for @chooseCustomerBeforeAddItem.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer first before adding items'**
  String get chooseCustomerBeforeAddItem;

  /// No description provided for @quotationNumberOptional.
  ///
  /// In en, this message translates to:
  /// **'Quotation Number (Optional)'**
  String get quotationNumberOptional;

  /// No description provided for @quotationNumber.
  ///
  /// In en, this message translates to:
  /// **'Quotation Number'**
  String get quotationNumber;

  /// No description provided for @selectQuotation.
  ///
  /// In en, this message translates to:
  /// **'Select quotation'**
  String get selectQuotation;

  /// No description provided for @quotationRequired.
  ///
  /// In en, this message translates to:
  /// **'Select a quotation'**
  String get quotationRequired;

  /// No description provided for @expectedDelivery.
  ///
  /// In en, this message translates to:
  /// **'Expected Delivery'**
  String get expectedDelivery;

  /// No description provided for @salesOrderCurrency.
  ///
  /// In en, this message translates to:
  /// **'Sales Order Currency'**
  String get salesOrderCurrency;

  /// No description provided for @paymentTerms.
  ///
  /// In en, this message translates to:
  /// **'Payment Terms'**
  String get paymentTerms;

  /// No description provided for @associatedBy.
  ///
  /// In en, this message translates to:
  /// **'Associated By'**
  String get associatedBy;

  /// No description provided for @selectRepresentative.
  ///
  /// In en, this message translates to:
  /// **'Select representative...'**
  String get selectRepresentative;

  /// No description provided for @lineItems.
  ///
  /// In en, this message translates to:
  /// **'Line Items'**
  String get lineItems;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get addItem;

  /// No description provided for @noItemsAddedYet.
  ///
  /// In en, this message translates to:
  /// **'No items added yet'**
  String get noItemsAddedYet;

  /// No description provided for @internalNotes.
  ///
  /// In en, this message translates to:
  /// **'Internal Notes'**
  String get internalNotes;

  /// No description provided for @specialInstructionsHint.
  ///
  /// In en, this message translates to:
  /// **'Special instructions or notes...'**
  String get specialInstructionsHint;

  /// No description provided for @createOrder.
  ///
  /// In en, this message translates to:
  /// **'Create Order'**
  String get createOrder;

  /// No description provided for @quickActionMenu.
  ///
  /// In en, this message translates to:
  /// **'Quick Action Menu'**
  String get quickActionMenu;

  /// No description provided for @openQuickActionMenu.
  ///
  /// In en, this message translates to:
  /// **'Open Quick Action Menu'**
  String get openQuickActionMenu;

  /// No description provided for @quickActionsHint.
  ///
  /// In en, this message translates to:
  /// **'Pick actions from every module for your home Quick Actions'**
  String get quickActionsHint;

  /// No description provided for @quickActionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No actions selected. Tap Open Quick Action Menu to add some.'**
  String get quickActionsEmpty;

  /// No description provided for @quickActionsMax.
  ///
  /// In en, this message translates to:
  /// **'You can choose up to {count} quick actions'**
  String quickActionsMax(int count);

  /// No description provided for @addLineItem.
  ///
  /// In en, this message translates to:
  /// **'Add Line Item'**
  String get addLineItem;

  /// No description provided for @editLineItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Line Item'**
  String get editLineItem;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get itemName;

  /// No description provided for @itemNameHint.
  ///
  /// In en, this message translates to:
  /// **'Product or service name'**
  String get itemNameHint;

  /// No description provided for @itemNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Item name is required'**
  String get itemNameRequired;

  /// No description provided for @itemSku.
  ///
  /// In en, this message translates to:
  /// **'SKU / Code'**
  String get itemSku;

  /// No description provided for @itemSkuHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. SKU-1001'**
  String get itemSkuHint;

  /// No description provided for @itemDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get itemDescription;

  /// No description provided for @itemDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Optional details...'**
  String get itemDescriptionHint;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @quantityChangedFromTo.
  ///
  /// In en, this message translates to:
  /// **'Quantity changed from {from} to {to}'**
  String quantityChangedFromTo(String from, String to);

  /// No description provided for @quantitySalesLimitRange.
  ///
  /// In en, this message translates to:
  /// **'Choose between {min} and {max}'**
  String quantitySalesLimitRange(String min, String max);

  /// No description provided for @quantitySalesLimitMin.
  ///
  /// In en, this message translates to:
  /// **'Minimum is {min}'**
  String quantitySalesLimitMin(String min);

  /// No description provided for @quantitySalesLimitMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum is {max}'**
  String quantitySalesLimitMax(String max);

  /// No description provided for @categoryUnitEquivalent.
  ///
  /// In en, this message translates to:
  /// **'Equals {quantity} {unit}'**
  String categoryUnitEquivalent(String quantity, String unit);

  /// No description provided for @itemQuantityRequired.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than 0'**
  String get itemQuantityRequired;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit Price'**
  String get unitPrice;

  /// No description provided for @itemPriceRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid unit price'**
  String get itemPriceRequired;

  /// No description provided for @discountPercent.
  ///
  /// In en, this message translates to:
  /// **'Discount %'**
  String get discountPercent;

  /// No description provided for @discountValue.
  ///
  /// In en, this message translates to:
  /// **'Discount Value'**
  String get discountValue;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @lineTotal.
  ///
  /// In en, this message translates to:
  /// **'Line Total'**
  String get lineTotal;

  /// No description provided for @totalBeforeDiscount.
  ///
  /// In en, this message translates to:
  /// **'Total Before Discount'**
  String get totalBeforeDiscount;

  /// No description provided for @totalAfterDiscount.
  ///
  /// In en, this message translates to:
  /// **'Total After Discount'**
  String get totalAfterDiscount;

  /// No description provided for @subtotalAfterDiscount.
  ///
  /// In en, this message translates to:
  /// **'Sub Total After Discount'**
  String get subtotalAfterDiscount;

  /// No description provided for @uom.
  ///
  /// In en, this message translates to:
  /// **'UOM'**
  String get uom;

  /// No description provided for @tax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// No description provided for @taxAmount.
  ///
  /// In en, this message translates to:
  /// **'Tax Amount'**
  String get taxAmount;

  /// No description provided for @deductionAmount.
  ///
  /// In en, this message translates to:
  /// **'Deduction Amount'**
  String get deductionAmount;

  /// No description provided for @afterTax.
  ///
  /// In en, this message translates to:
  /// **'After Tax'**
  String get afterTax;

  /// No description provided for @orderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetails;

  /// No description provided for @orderReference.
  ///
  /// In en, this message translates to:
  /// **'Order Reference'**
  String get orderReference;

  /// No description provided for @purchasedItems.
  ///
  /// In en, this message translates to:
  /// **'Purchased Items'**
  String get purchasedItems;

  /// No description provided for @unitsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Units'**
  String unitsCount(int count);

  /// No description provided for @salesPerson.
  ///
  /// In en, this message translates to:
  /// **'Sales Person'**
  String get salesPerson;

  /// No description provided for @customerInformation.
  ///
  /// In en, this message translates to:
  /// **'Customer Information'**
  String get customerInformation;

  /// No description provided for @primaryContact.
  ///
  /// In en, this message translates to:
  /// **'Primary Contact'**
  String get primaryContact;

  /// No description provided for @billingAddress.
  ///
  /// In en, this message translates to:
  /// **'Billing Address'**
  String get billingAddress;

  /// No description provided for @shippingAddress.
  ///
  /// In en, this message translates to:
  /// **'Shipping Address'**
  String get shippingAddress;

  /// No description provided for @originalPrice.
  ///
  /// In en, this message translates to:
  /// **'Original Price'**
  String get originalPrice;

  /// No description provided for @dimensions.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get dimensions;

  /// No description provided for @additionalInfo.
  ///
  /// In en, this message translates to:
  /// **'Additional Info'**
  String get additionalInfo;

  /// No description provided for @salesOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Sales Order Number'**
  String get salesOrderNumber;

  /// No description provided for @leadId.
  ///
  /// In en, this message translates to:
  /// **'Lead ID'**
  String get leadId;

  /// No description provided for @itemId.
  ///
  /// In en, this message translates to:
  /// **'Item ID'**
  String get itemId;

  /// No description provided for @taxWithPercent.
  ///
  /// In en, this message translates to:
  /// **'Tax ({percent}%)'**
  String taxWithPercent(String percent);

  /// No description provided for @shipping.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get shipping;

  /// No description provided for @downloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get downloadPdf;

  /// No description provided for @editOrder.
  ///
  /// In en, this message translates to:
  /// **'Edit Order'**
  String get editOrder;

  /// No description provided for @deleteOrder.
  ///
  /// In en, this message translates to:
  /// **'Delete Order'**
  String get deleteOrder;

  /// No description provided for @confirmDeleteOrder.
  ///
  /// In en, this message translates to:
  /// **'Delete this sales order? This cannot be undone.'**
  String get confirmDeleteOrder;

  /// No description provided for @approveAndConfirm.
  ///
  /// In en, this message translates to:
  /// **'Approve & Confirm'**
  String get approveAndConfirm;

  /// No description provided for @orderApproved.
  ///
  /// In en, this message translates to:
  /// **'Order approved and confirmed'**
  String get orderApproved;

  /// No description provided for @orderAlreadyConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Order already confirmed'**
  String get orderAlreadyConfirmed;

  /// No description provided for @pdfDownloadStarted.
  ///
  /// In en, this message translates to:
  /// **'Preparing PDF download…'**
  String get pdfDownloadStarted;

  /// No description provided for @pdfSavedTo.
  ///
  /// In en, this message translates to:
  /// **'PDF saved to {path}'**
  String pdfSavedTo(String path);

  /// No description provided for @pdfDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download PDF'**
  String get pdfDownloadFailed;

  /// No description provided for @orderUpdated.
  ///
  /// In en, this message translates to:
  /// **'Order updated'**
  String get orderUpdated;

  /// No description provided for @sendToDelivery.
  ///
  /// In en, this message translates to:
  /// **'Send to Delivery'**
  String get sendToDelivery;

  /// No description provided for @configureItemQuantity.
  ///
  /// In en, this message translates to:
  /// **'Configure Item Quantity'**
  String get configureItemQuantity;

  /// No description provided for @orderedQuantityValue.
  ///
  /// In en, this message translates to:
  /// **'Ordered quantity: {quantity} {unit}'**
  String orderedQuantityValue(String quantity, String unit);

  /// No description provided for @shipmentStatus.
  ///
  /// In en, this message translates to:
  /// **'Shipment Status'**
  String get shipmentStatus;

  /// No description provided for @partiallyShipped.
  ///
  /// In en, this message translates to:
  /// **'Partially Shipped'**
  String get partiallyShipped;

  /// No description provided for @fullyShipped.
  ///
  /// In en, this message translates to:
  /// **'Fully Shipped'**
  String get fullyShipped;

  /// No description provided for @createDelivery.
  ///
  /// In en, this message translates to:
  /// **'Create Delivery'**
  String get createDelivery;

  /// No description provided for @deliveryNumber.
  ///
  /// In en, this message translates to:
  /// **'Delivery Number'**
  String get deliveryNumber;

  /// No description provided for @markDelivered.
  ///
  /// In en, this message translates to:
  /// **'Mark delivered'**
  String get markDelivered;

  /// No description provided for @noDeliverableItems.
  ///
  /// In en, this message translates to:
  /// **'No items left to deliver'**
  String get noDeliverableItems;

  /// No description provided for @orderMovedToDelivery.
  ///
  /// In en, this message translates to:
  /// **'Order moved to Deliveries'**
  String get orderMovedToDelivery;

  /// No description provided for @orderAlreadyInDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery already exists for this order'**
  String get orderAlreadyInDelivery;

  /// No description provided for @quotationSearch.
  ///
  /// In en, this message translates to:
  /// **'Quotation Search'**
  String get quotationSearch;

  /// No description provided for @addNewQuotation.
  ///
  /// In en, this message translates to:
  /// **'Add New Quotation'**
  String get addNewQuotation;

  /// No description provided for @selectAllUsers.
  ///
  /// In en, this message translates to:
  /// **'Select All Users'**
  String get selectAllUsers;

  /// No description provided for @searchByStatus.
  ///
  /// In en, this message translates to:
  /// **'Search By Status'**
  String get searchByStatus;

  /// No description provided for @searchByCustomer.
  ///
  /// In en, this message translates to:
  /// **'Search By Customer'**
  String get searchByCustomer;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @expiredDate.
  ///
  /// In en, this message translates to:
  /// **'Expired Date'**
  String get expiredDate;

  /// No description provided for @expiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get expiry;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @quotationCurrency.
  ///
  /// In en, this message translates to:
  /// **'Quotation Currency'**
  String get quotationCurrency;

  /// No description provided for @quotationStatus.
  ///
  /// In en, this message translates to:
  /// **'Quotation Status'**
  String get quotationStatus;

  /// No description provided for @selectLead.
  ///
  /// In en, this message translates to:
  /// **'Select Lead'**
  String get selectLead;

  /// No description provided for @selectUser.
  ///
  /// In en, this message translates to:
  /// **'Select User'**
  String get selectUser;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethod;

  /// No description provided for @userLacksPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'User Lacks Payment Method'**
  String get userLacksPaymentMethod;

  /// No description provided for @saveQuotation.
  ///
  /// In en, this message translates to:
  /// **'Save Quotation'**
  String get saveQuotation;

  /// No description provided for @editQuotation.
  ///
  /// In en, this message translates to:
  /// **'Edit Quotation'**
  String get editQuotation;

  /// No description provided for @deleteQuotation.
  ///
  /// In en, this message translates to:
  /// **'Delete Quotation'**
  String get deleteQuotation;

  /// No description provided for @confirmDeleteQuotation.
  ///
  /// In en, this message translates to:
  /// **'Delete this quotation? This cannot be undone.'**
  String get confirmDeleteQuotation;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @quotationCreated.
  ///
  /// In en, this message translates to:
  /// **'Quotation created'**
  String get quotationCreated;

  /// No description provided for @lead.
  ///
  /// In en, this message translates to:
  /// **'Lead'**
  String get lead;

  /// No description provided for @quotationDetails.
  ///
  /// In en, this message translates to:
  /// **'Quotation Details'**
  String get quotationDetails;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get reference;

  /// No description provided for @expiryDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get expiryDateLabel;

  /// No description provided for @additionalNotes.
  ///
  /// In en, this message translates to:
  /// **'Additional Notes'**
  String get additionalNotes;

  /// No description provided for @quotationSaved.
  ///
  /// In en, this message translates to:
  /// **'Quotation saved'**
  String get quotationSaved;

  /// No description provided for @quotationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Quotation updated'**
  String get quotationUpdated;

  /// No description provided for @quotationDeleted.
  ///
  /// In en, this message translates to:
  /// **'Quotation deleted'**
  String get quotationDeleted;

  /// No description provided for @convertToOrder.
  ///
  /// In en, this message translates to:
  /// **'Convert to Order'**
  String get convertToOrder;

  /// No description provided for @quotationConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Quotation confirmed'**
  String get quotationConfirmed;

  /// No description provided for @quotationConvertedToOrder.
  ///
  /// In en, this message translates to:
  /// **'Quotation converted to order'**
  String get quotationConvertedToOrder;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @egyptianPound.
  ///
  /// In en, this message translates to:
  /// **'Egyptian Pound (EGP)'**
  String get egyptianPound;

  /// No description provided for @usDollar.
  ///
  /// In en, this message translates to:
  /// **'US Dollar (USD)'**
  String get usDollar;

  /// No description provided for @euro.
  ///
  /// In en, this message translates to:
  /// **'Euro (EUR)'**
  String get euro;

  /// No description provided for @deliverySearch.
  ///
  /// In en, this message translates to:
  /// **'Delivery Search'**
  String get deliverySearch;

  /// No description provided for @returnSearch.
  ///
  /// In en, this message translates to:
  /// **'Return Search'**
  String get returnSearch;

  /// No description provided for @addNewDelivery.
  ///
  /// In en, this message translates to:
  /// **'Add New Delivery'**
  String get addNewDelivery;

  /// No description provided for @addNewReturn.
  ///
  /// In en, this message translates to:
  /// **'Add New Return'**
  String get addNewReturn;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @deliveryOrder.
  ///
  /// In en, this message translates to:
  /// **'Delivery Order'**
  String get deliveryOrder;

  /// No description provided for @chooseDeliveryOrder.
  ///
  /// In en, this message translates to:
  /// **'Please choose delivery order'**
  String get chooseDeliveryOrder;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @saveDelivery.
  ///
  /// In en, this message translates to:
  /// **'Save Delivery'**
  String get saveDelivery;

  /// No description provided for @saveReturn.
  ///
  /// In en, this message translates to:
  /// **'Save Return'**
  String get saveReturn;

  /// No description provided for @deliveryCreated.
  ///
  /// In en, this message translates to:
  /// **'Delivery created'**
  String get deliveryCreated;

  /// No description provided for @returnCreated.
  ///
  /// In en, this message translates to:
  /// **'Return created'**
  String get returnCreated;

  /// No description provided for @selectDelivery.
  ///
  /// In en, this message translates to:
  /// **'Select a delivery'**
  String get selectDelivery;

  /// No description provided for @maxReturnable.
  ///
  /// In en, this message translates to:
  /// **'Max {quantity}'**
  String maxReturnable(String quantity);

  /// No description provided for @returnItemRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one item'**
  String get returnItemRequired;

  /// No description provided for @quantityTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Quantity is above the returnable amount'**
  String get quantityTooHigh;

  /// No description provided for @confirmRemoveReturnItem.
  ///
  /// In en, this message translates to:
  /// **'Remove this item from the return?'**
  String get confirmRemoveReturnItem;

  /// No description provided for @removeItem.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get removeItem;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @deliveryDate.
  ///
  /// In en, this message translates to:
  /// **'Delivery Date'**
  String get deliveryDate;

  /// No description provided for @returnDate.
  ///
  /// In en, this message translates to:
  /// **'Return Date'**
  String get returnDate;

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order Number'**
  String get orderNumber;

  /// No description provided for @orderNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Order number is required'**
  String get orderNumberRequired;

  /// No description provided for @amountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get amountRequired;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @reasonHint.
  ///
  /// In en, this message translates to:
  /// **'Reason for return...'**
  String get reasonHint;

  /// No description provided for @deliveryDetails.
  ///
  /// In en, this message translates to:
  /// **'Delivery Details'**
  String get deliveryDetails;

  /// No description provided for @returnDetails.
  ///
  /// In en, this message translates to:
  /// **'Return Details'**
  String get returnDetails;

  /// No description provided for @deleteReturn.
  ///
  /// In en, this message translates to:
  /// **'Delete Return'**
  String get deleteReturn;

  /// No description provided for @confirmDeleteReturn.
  ///
  /// In en, this message translates to:
  /// **'Delete this return? This cannot be undone.'**
  String get confirmDeleteReturn;

  /// No description provided for @deliverySaved.
  ///
  /// In en, this message translates to:
  /// **'Delivery saved'**
  String get deliverySaved;

  /// No description provided for @returnSaved.
  ///
  /// In en, this message translates to:
  /// **'Return saved'**
  String get returnSaved;

  /// No description provided for @trackingNumber.
  ///
  /// In en, this message translates to:
  /// **'Tracking Number'**
  String get trackingNumber;

  /// No description provided for @driverName.
  ///
  /// In en, this message translates to:
  /// **'Driver Name'**
  String get driverName;

  /// No description provided for @carrier.
  ///
  /// In en, this message translates to:
  /// **'Carrier'**
  String get carrier;

  /// No description provided for @packagesCount.
  ///
  /// In en, this message translates to:
  /// **'Packages'**
  String get packagesCount;

  /// No description provided for @createdOn.
  ///
  /// In en, this message translates to:
  /// **'Created On'**
  String get createdOn;

  /// No description provided for @refundMethod.
  ///
  /// In en, this message translates to:
  /// **'Refund Method'**
  String get refundMethod;

  /// No description provided for @warehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get warehouse;

  /// No description provided for @approvedBy.
  ///
  /// In en, this message translates to:
  /// **'Approved By'**
  String get approvedBy;

  /// No description provided for @pickupAddress.
  ///
  /// In en, this message translates to:
  /// **'Pickup Address'**
  String get pickupAddress;

  /// No description provided for @allTasks.
  ///
  /// In en, this message translates to:
  /// **'All Tasks'**
  String get allTasks;

  /// No description provided for @allProjects.
  ///
  /// In en, this message translates to:
  /// **'All projects'**
  String get allProjects;

  /// No description provided for @subprojects.
  ///
  /// In en, this message translates to:
  /// **'Subprojects'**
  String get subprojects;

  /// No description provided for @projectDetails.
  ///
  /// In en, this message translates to:
  /// **'Project details'**
  String get projectDetails;

  /// No description provided for @createProject.
  ///
  /// In en, this message translates to:
  /// **'Create project'**
  String get createProject;

  /// No description provided for @editProject.
  ///
  /// In en, this message translates to:
  /// **'Edit project'**
  String get editProject;

  /// No description provided for @parentProject.
  ///
  /// In en, this message translates to:
  /// **'Parent project'**
  String get parentProject;

  /// No description provided for @noParentProject.
  ///
  /// In en, this message translates to:
  /// **'No parent'**
  String get noParentProject;

  /// No description provided for @noneSelected.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneSelected;

  /// No description provided for @departments.
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get departments;

  /// No description provided for @projectCreated.
  ///
  /// In en, this message translates to:
  /// **'Project created'**
  String get projectCreated;

  /// No description provided for @projectUpdated.
  ///
  /// In en, this message translates to:
  /// **'Project updated'**
  String get projectUpdated;

  /// No description provided for @projectDeleted.
  ///
  /// In en, this message translates to:
  /// **'Project deleted'**
  String get projectDeleted;

  /// No description provided for @confirmDeleteProject.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"? This cannot be undone.'**
  String confirmDeleteProject(String title);

  /// No description provided for @startStatus.
  ///
  /// In en, this message translates to:
  /// **'Start status'**
  String get startStatus;

  /// No description provided for @endStatus.
  ///
  /// In en, this message translates to:
  /// **'End status'**
  String get endStatus;

  /// No description provided for @projectMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get projectMembers;

  /// No description provided for @noSubprojects.
  ///
  /// In en, this message translates to:
  /// **'No subprojects'**
  String get noSubprojects;

  /// No description provided for @recentTasks.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recentTasks;

  /// No description provided for @openedTasks.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get openedTasks;

  /// No description provided for @overdueTasks.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdueTasks;

  /// No description provided for @kanban.
  ///
  /// In en, this message translates to:
  /// **'Kanban'**
  String get kanban;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @filterByStatus.
  ///
  /// In en, this message translates to:
  /// **'FILTER BY STATUS'**
  String get filterByStatus;

  /// No description provided for @noTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks'**
  String get noTasks;

  /// No description provided for @noTasksFound.
  ///
  /// In en, this message translates to:
  /// **'No tasks found'**
  String get noTasksFound;

  /// No description provided for @tasksCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tasks'**
  String tasksCount(int count);

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit Task'**
  String get editTask;

  /// No description provided for @changeStatus.
  ///
  /// In en, this message translates to:
  /// **'Change Status'**
  String get changeStatus;

  /// No description provided for @assignUsers.
  ///
  /// In en, this message translates to:
  /// **'Assign Users'**
  String get assignUsers;

  /// No description provided for @deleteTask.
  ///
  /// In en, this message translates to:
  /// **'Delete Task'**
  String get deleteTask;

  /// No description provided for @deleteTaskConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"? This cannot be undone.'**
  String deleteTaskConfirm(String title);

  /// No description provided for @taskUpdated.
  ///
  /// In en, this message translates to:
  /// **'Task updated'**
  String get taskUpdated;

  /// No description provided for @assigneesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Assignees updated'**
  String get assigneesUpdated;

  /// No description provided for @taskDeleted.
  ///
  /// In en, this message translates to:
  /// **'Task deleted'**
  String get taskDeleted;

  /// No description provided for @searchTasks.
  ///
  /// In en, this message translates to:
  /// **'Search tasks…'**
  String get searchTasks;

  /// No description provided for @tasksSearch.
  ///
  /// In en, this message translates to:
  /// **'Tasks Search'**
  String get tasksSearch;

  /// No description provided for @searchDots.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get searchDots;

  /// No description provided for @selectStatus.
  ///
  /// In en, this message translates to:
  /// **'Select Status'**
  String get selectStatus;

  /// No description provided for @selectPriority.
  ///
  /// In en, this message translates to:
  /// **'Select Priority'**
  String get selectPriority;

  /// No description provided for @dateTimeHint.
  ///
  /// In en, this message translates to:
  /// **'mm/dd/yyyy --:-- --'**
  String get dateTimeHint;

  /// No description provided for @quickActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActionsTooltip;

  /// No description provided for @urgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get urgent;

  /// No description provided for @taskManagement.
  ///
  /// In en, this message translates to:
  /// **'Task Management'**
  String get taskManagement;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @searchCleared.
  ///
  /// In en, this message translates to:
  /// **'Cleared'**
  String get searchCleared;

  /// No description provided for @searchQuery.
  ///
  /// In en, this message translates to:
  /// **'Search: {query}'**
  String searchQuery(String query);

  /// No description provided for @movedToStatus.
  ///
  /// In en, this message translates to:
  /// **'Moved to {status}'**
  String movedToStatus(String status);

  /// No description provided for @statusTodo.
  ///
  /// In en, this message translates to:
  /// **'To Do'**
  String get statusTodo;

  /// No description provided for @statusComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get statusComplete;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @subtasksLabel.
  ///
  /// In en, this message translates to:
  /// **'Sub-tasks: {count}'**
  String subtasksLabel(int count);

  /// No description provided for @projectPulse.
  ///
  /// In en, this message translates to:
  /// **'PROJECT PULSE'**
  String get projectPulse;

  /// No description provided for @totalTasks.
  ///
  /// In en, this message translates to:
  /// **'TOTAL TASKS'**
  String get totalTasks;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get completed;

  /// No description provided for @activeLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeLabel;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @taskStatuses.
  ///
  /// In en, this message translates to:
  /// **'TASK STATUSES'**
  String get taskStatuses;

  /// No description provided for @statusByUsers.
  ///
  /// In en, this message translates to:
  /// **'Tasks per User by Status'**
  String get statusByUsers;

  /// No description provided for @tasksByStatus.
  ///
  /// In en, this message translates to:
  /// **'Tasks By Status'**
  String get tasksByStatus;

  /// No description provided for @taskBreakdownFor.
  ///
  /// In en, this message translates to:
  /// **'Task Breakdown for {name}'**
  String taskBreakdownFor(String name);

  /// No description provided for @taskBreakdown.
  ///
  /// In en, this message translates to:
  /// **'TASK BREAKDOWN'**
  String get taskBreakdown;

  /// No description provided for @priorityFocus.
  ///
  /// In en, this message translates to:
  /// **'PRIORITY FOCUS'**
  String get priorityFocus;

  /// No description provided for @urgentPriority.
  ///
  /// In en, this message translates to:
  /// **'Urgent Priority'**
  String get urgentPriority;

  /// No description provided for @noUrgentTasks.
  ///
  /// In en, this message translates to:
  /// **'No urgent tasks'**
  String get noUrgentTasks;

  /// No description provided for @duePrefix.
  ///
  /// In en, this message translates to:
  /// **'Due: {date}'**
  String duePrefix(String date);

  /// No description provided for @tasksCompletedOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} tasks completed'**
  String tasksCompletedOf(int done, int total);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @actionNeeded.
  ///
  /// In en, this message translates to:
  /// **'{count} Action Needed'**
  String actionNeeded(int count);

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @searchEmployeeName.
  ///
  /// In en, this message translates to:
  /// **'Search employee name...'**
  String get searchEmployeeName;

  /// No description provided for @selectEmployeeName.
  ///
  /// In en, this message translates to:
  /// **'Select employee name'**
  String get selectEmployeeName;

  /// No description provided for @department.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get department;

  /// No description provided for @position.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get position;

  /// No description provided for @contractType.
  ///
  /// In en, this message translates to:
  /// **'Contract Type'**
  String get contractType;

  /// No description provided for @showTerminatedEmployees.
  ///
  /// In en, this message translates to:
  /// **'Show terminated employees'**
  String get showTerminatedEmployees;

  /// No description provided for @newEmployee.
  ///
  /// In en, this message translates to:
  /// **'New Employee'**
  String get newEmployee;

  /// No description provided for @addEmployee.
  ///
  /// In en, this message translates to:
  /// **'Add Employee'**
  String get addEmployee;

  /// No description provided for @chooseDepartment.
  ///
  /// In en, this message translates to:
  /// **'Choose Department'**
  String get chooseDepartment;

  /// No description provided for @choosePosition.
  ///
  /// In en, this message translates to:
  /// **'Choose Position'**
  String get choosePosition;

  /// No description provided for @roleDesignation.
  ///
  /// In en, this message translates to:
  /// **'Role/Designation'**
  String get roleDesignation;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @filterLogs.
  ///
  /// In en, this message translates to:
  /// **'Filter Logs'**
  String get filterLogs;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @allDepartments.
  ///
  /// In en, this message translates to:
  /// **'All Departments'**
  String get allDepartments;

  /// No description provided for @fromDate.
  ///
  /// In en, this message translates to:
  /// **'From Date'**
  String get fromDate;

  /// No description provided for @toDate.
  ///
  /// In en, this message translates to:
  /// **'To Date'**
  String get toDate;

  /// No description provided for @employee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employee;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @editPersonalDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit Personal Details'**
  String get editPersonalDetails;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @personalDetailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Personal details saved'**
  String get personalDetailsSaved;

  /// No description provided for @remainingBalance.
  ///
  /// In en, this message translates to:
  /// **'Remaining Balance'**
  String get remainingBalance;

  /// No description provided for @totalLeaveTaken.
  ///
  /// In en, this message translates to:
  /// **'Total Leave Taken'**
  String get totalLeaveTaken;

  /// No description provided for @employmentInfo.
  ///
  /// In en, this message translates to:
  /// **'Employment Info'**
  String get employmentInfo;

  /// No description provided for @employmentType.
  ///
  /// In en, this message translates to:
  /// **'Employment Type'**
  String get employmentType;

  /// No description provided for @probationStatus.
  ///
  /// In en, this message translates to:
  /// **'Probation Status'**
  String get probationStatus;

  /// No description provided for @reportingManager.
  ///
  /// In en, this message translates to:
  /// **'Reporting Manager'**
  String get reportingManager;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @uploadNew.
  ///
  /// In en, this message translates to:
  /// **'Upload New'**
  String get uploadNew;

  /// No description provided for @exportCv.
  ///
  /// In en, this message translates to:
  /// **'Export CV'**
  String get exportCv;

  /// No description provided for @joinDate.
  ///
  /// In en, this message translates to:
  /// **'Join Date'**
  String get joinDate;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @roleHistory.
  ///
  /// In en, this message translates to:
  /// **'Role History'**
  String get roleHistory;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @reviewDetails.
  ///
  /// In en, this message translates to:
  /// **'REVIEW DETAILS'**
  String get reviewDetails;

  /// No description provided for @viewReceipt.
  ///
  /// In en, this message translates to:
  /// **'VIEW RECEIPT'**
  String get viewReceipt;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'ARCHIVE'**
  String get archive;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @hrRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'HR Requests'**
  String get hrRequestsTitle;

  /// No description provided for @hrRequestCategoryLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get hrRequestCategoryLeave;

  /// No description provided for @hrRequestCategoryGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get hrRequestCategoryGeneral;

  /// No description provided for @searchRequests.
  ///
  /// In en, this message translates to:
  /// **'Search Requests'**
  String get searchRequests;

  /// No description provided for @searchRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'Name, type, or code…'**
  String get searchRequestsHint;

  /// No description provided for @newRequest.
  ///
  /// In en, this message translates to:
  /// **'New Request'**
  String get newRequest;

  /// No description provided for @employeeName.
  ///
  /// In en, this message translates to:
  /// **'Employee name'**
  String get employeeName;

  /// No description provided for @requestType.
  ///
  /// In en, this message translates to:
  /// **'Request type'**
  String get requestType;

  /// No description provided for @submitRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit Request'**
  String get submitRequest;

  /// No description provided for @requestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Request submitted'**
  String get requestSubmitted;

  /// No description provided for @noRequestsFound.
  ///
  /// In en, this message translates to:
  /// **'No requests found'**
  String get noRequestsFound;

  /// No description provided for @openMail.
  ///
  /// In en, this message translates to:
  /// **'Open mail'**
  String get openMail;

  /// No description provided for @openCall.
  ///
  /// In en, this message translates to:
  /// **'Open call'**
  String get openCall;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @kpiDetails.
  ///
  /// In en, this message translates to:
  /// **'KPI Details'**
  String get kpiDetails;

  /// No description provided for @metricBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Metric Breakdown'**
  String get metricBreakdown;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @noKpisFound.
  ///
  /// In en, this message translates to:
  /// **'No KPIs found'**
  String get noKpisFound;

  /// No description provided for @searchAndFilter.
  ///
  /// In en, this message translates to:
  /// **'Search & Filter'**
  String get searchAndFilter;

  /// No description provided for @searchByDateOrStatus.
  ///
  /// In en, this message translates to:
  /// **'Search by date or status...'**
  String get searchByDateOrStatus;

  /// No description provided for @allStatuses.
  ///
  /// In en, this message translates to:
  /// **'All Statuses'**
  String get allStatuses;

  /// No description provided for @pendingManager.
  ///
  /// In en, this message translates to:
  /// **'Pending Manager'**
  String get pendingManager;

  /// No description provided for @pendingEmployee.
  ///
  /// In en, this message translates to:
  /// **'Pending Employee'**
  String get pendingEmployee;

  /// No description provided for @confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmed;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @minLabel.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get minLabel;

  /// No description provided for @readOnly.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get readOnly;

  /// No description provided for @employeeScore.
  ///
  /// In en, this message translates to:
  /// **'Employee score'**
  String get employeeScore;

  /// No description provided for @employeeScorePercent.
  ///
  /// In en, this message translates to:
  /// **'Employee score %'**
  String get employeeScorePercent;

  /// No description provided for @employeeComment.
  ///
  /// In en, this message translates to:
  /// **'Employee comment'**
  String get employeeComment;

  /// No description provided for @managerScore.
  ///
  /// In en, this message translates to:
  /// **'Manager score'**
  String get managerScore;

  /// No description provided for @managerScorePercent.
  ///
  /// In en, this message translates to:
  /// **'Manager score %'**
  String get managerScorePercent;

  /// No description provided for @managerComment.
  ///
  /// In en, this message translates to:
  /// **'Manager comment'**
  String get managerComment;

  /// No description provided for @viewAction.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewAction;

  /// No description provided for @latestKpiEditableHint.
  ///
  /// In en, this message translates to:
  /// **'Only the latest KPI can be edited and confirmed.'**
  String get latestKpiEditableHint;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @newestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest First'**
  String get newestFirst;

  /// No description provided for @oldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest First'**
  String get oldestFirst;

  /// No description provided for @addNewKpi.
  ///
  /// In en, this message translates to:
  /// **'Add New KPI'**
  String get addNewKpi;

  /// No description provided for @targetType.
  ///
  /// In en, this message translates to:
  /// **'Target Type'**
  String get targetType;

  /// No description provided for @targetValue.
  ///
  /// In en, this message translates to:
  /// **'Target Value'**
  String get targetValue;

  /// No description provided for @enterValue.
  ///
  /// In en, this message translates to:
  /// **'Enter value'**
  String get enterValue;

  /// No description provided for @enterKpiDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter KPI description...'**
  String get enterKpiDescription;

  /// No description provided for @saveKpi.
  ///
  /// In en, this message translates to:
  /// **'Save KPI'**
  String get saveKpi;

  /// No description provided for @overallGoal.
  ///
  /// In en, this message translates to:
  /// **'OVERALL GOAL'**
  String get overallGoal;

  /// No description provided for @targetScore.
  ///
  /// In en, this message translates to:
  /// **'TARGET SCORE'**
  String get targetScore;

  /// No description provided for @currentScore.
  ///
  /// In en, this message translates to:
  /// **'CURRENT SCORE'**
  String get currentScore;

  /// No description provided for @totalVolume.
  ///
  /// In en, this message translates to:
  /// **'Total Volume'**
  String get totalVolume;

  /// No description provided for @reviewer.
  ///
  /// In en, this message translates to:
  /// **'Reviewer'**
  String get reviewer;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'YESTERDAY'**
  String get yesterday;

  /// No description provided for @pendingReview.
  ///
  /// In en, this message translates to:
  /// **'Pending Review'**
  String get pendingReview;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort By'**
  String get sortBy;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFilters;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @taskDetails.
  ///
  /// In en, this message translates to:
  /// **'Task Details'**
  String get taskDetails;

  /// No description provided for @chooseTaskPriority.
  ///
  /// In en, this message translates to:
  /// **'Choose Task Priority'**
  String get chooseTaskPriority;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get changesSaved;

  /// No description provided for @editRequest.
  ///
  /// In en, this message translates to:
  /// **'Edit request'**
  String get editRequest;

  /// No description provided for @cancelRequestConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel this pending request?'**
  String get cancelRequestConfirm;

  /// No description provided for @requestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled'**
  String get requestCancelled;

  /// No description provided for @approveRequest.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approveRequest;

  /// No description provided for @rejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectRequest;

  /// No description provided for @selectRejectReason.
  ///
  /// In en, this message translates to:
  /// **'Select reject reason'**
  String get selectRejectReason;

  /// No description provided for @requestApproved.
  ///
  /// In en, this message translates to:
  /// **'Request approved'**
  String get requestApproved;

  /// No description provided for @requestRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get requestRejected;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @commentSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Comment submitted'**
  String get commentSubmitted;

  /// No description provided for @taskCreatedLogSuffix.
  ///
  /// In en, this message translates to:
  /// **'created this task'**
  String get taskCreatedLogSuffix;

  /// No description provided for @taskStatusUpdatedTo.
  ///
  /// In en, this message translates to:
  /// **'updated status to'**
  String get taskStatusUpdatedTo;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get dueDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachments;

  /// No description provided for @downloadAttachment.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadAttachment;

  /// No description provided for @attachmentDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Attachment downloaded'**
  String get attachmentDownloaded;

  /// No description provided for @viewImage.
  ///
  /// In en, this message translates to:
  /// **'View image'**
  String get viewImage;

  /// No description provided for @imageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load image'**
  String get imageLoadFailed;

  /// No description provided for @manager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get manager;

  /// No description provided for @kpi.
  ///
  /// In en, this message translates to:
  /// **'KPI'**
  String get kpi;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @annual.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get annual;

  /// No description provided for @sick.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get sick;

  /// No description provided for @unpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get unpaid;

  /// No description provided for @trackTime.
  ///
  /// In en, this message translates to:
  /// **'Track Time'**
  String get trackTime;

  /// No description provided for @trackingPrefix.
  ///
  /// In en, this message translates to:
  /// **'Tracking'**
  String get trackingPrefix;

  /// No description provided for @timeEstimate.
  ///
  /// In en, this message translates to:
  /// **'Time Estimate'**
  String get timeEstimate;

  /// No description provided for @assignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned To'**
  String get assignedTo;

  /// No description provided for @usersAssigned.
  ///
  /// In en, this message translates to:
  /// **'{count} Users assigned'**
  String usersAssigned(int count);

  /// No description provided for @image.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get image;

  /// No description provided for @noFileChosen.
  ///
  /// In en, this message translates to:
  /// **'No file chosen'**
  String get noFileChosen;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose File'**
  String get chooseFile;

  /// No description provided for @taskStatus.
  ///
  /// In en, this message translates to:
  /// **'Task Statuses'**
  String get taskStatus;

  /// No description provided for @taskPriority.
  ///
  /// In en, this message translates to:
  /// **'Task Priority'**
  String get taskPriority;

  /// No description provided for @mainTasksOnly.
  ///
  /// In en, this message translates to:
  /// **'Main tasks only'**
  String get mainTasksOnly;

  /// No description provided for @addDescription.
  ///
  /// In en, this message translates to:
  /// **'Add a description...'**
  String get addDescription;

  /// No description provided for @noSubtasks.
  ///
  /// In en, this message translates to:
  /// **'No subtasks'**
  String get noSubtasks;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @noComments.
  ///
  /// In en, this message translates to:
  /// **'No comments'**
  String get noComments;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @addReply.
  ///
  /// In en, this message translates to:
  /// **'Add Reply'**
  String get addReply;

  /// No description provided for @editReply.
  ///
  /// In en, this message translates to:
  /// **'Edit Reply'**
  String get editReply;

  /// No description provided for @replyHint.
  ///
  /// In en, this message translates to:
  /// **'Write your reply...'**
  String get replyHint;

  /// No description provided for @postReply.
  ///
  /// In en, this message translates to:
  /// **'Post Reply'**
  String get postReply;

  /// No description provided for @viewReplies.
  ///
  /// In en, this message translates to:
  /// **'View replies ({count})'**
  String viewReplies(int count);

  /// No description provided for @historyAndActivity.
  ///
  /// In en, this message translates to:
  /// **'History & Activity'**
  String get historyAndActivity;

  /// No description provided for @kpiUpdatedWeight.
  ///
  /// In en, this message translates to:
  /// **'updated weight'**
  String get kpiUpdatedWeight;

  /// No description provided for @kpiUpdatedTarget.
  ///
  /// In en, this message translates to:
  /// **'updated target'**
  String get kpiUpdatedTarget;

  /// No description provided for @kpiLoggedScore.
  ///
  /// In en, this message translates to:
  /// **'logged a score update'**
  String get kpiLoggedScore;

  /// No description provided for @kpiActivityCount.
  ///
  /// In en, this message translates to:
  /// **'{count} activities'**
  String kpiActivityCount(int count);

  /// No description provided for @addedAComment.
  ///
  /// In en, this message translates to:
  /// **' added a comment'**
  String get addedAComment;

  /// No description provided for @kpiStatusChangedTo.
  ///
  /// In en, this message translates to:
  /// **'KPI status changed to '**
  String get kpiStatusChangedTo;

  /// No description provided for @updatedStatusTo.
  ///
  /// In en, this message translates to:
  /// **' updated status to '**
  String get updatedStatusTo;

  /// No description provided for @openRequests.
  ///
  /// In en, this message translates to:
  /// **'open requests'**
  String get openRequests;

  /// No description provided for @atRiskCount.
  ///
  /// In en, this message translates to:
  /// **'{count} at risk'**
  String atRiskCount(int count);

  /// No description provided for @projectOverviewDetail.
  ///
  /// In en, this message translates to:
  /// **'Active: {active}  ·  On hold: {hold}  ·  Done: {done}'**
  String projectOverviewDetail(int active, int hold, int done);

  /// No description provided for @payrollSummaryDetail.
  ///
  /// In en, this message translates to:
  /// **'Paid: {paid}  ·  Pending: {pending}'**
  String payrollSummaryDetail(String paid, String pending);

  /// No description provided for @leaveRequestsDetail.
  ///
  /// In en, this message translates to:
  /// **'Pending: {pending}  ·  Approved this month: {approved}'**
  String leaveRequestsDetail(int pending, int approved);

  /// No description provided for @messageTo.
  ///
  /// In en, this message translates to:
  /// **'Message to {email}'**
  String messageTo(String email);

  /// No description provided for @messageSentTo.
  ///
  /// In en, this message translates to:
  /// **'Message sent to {email}'**
  String messageSentTo(String email);

  /// No description provided for @couldNotReadImage.
  ///
  /// In en, this message translates to:
  /// **'Could not read image'**
  String get couldNotReadImage;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated'**
  String get profilePhotoUpdated;

  /// No description provided for @daysRemainingAnnual.
  ///
  /// In en, this message translates to:
  /// **'{days} days remaining of annual leave entitlement.'**
  String daysRemainingAnnual(int days);

  /// No description provided for @daysTakenThisYear.
  ///
  /// In en, this message translates to:
  /// **'{days} days taken this year across approved requests.'**
  String daysTakenThisYear(int days);

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Days'**
  String daysCount(int count);

  /// No description provided for @filePicker.
  ///
  /// In en, this message translates to:
  /// **'File picker'**
  String get filePicker;

  /// No description provided for @selfRating.
  ///
  /// In en, this message translates to:
  /// **'Self-Rating'**
  String get selfRating;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @emptyHint.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get emptyHint;

  /// No description provided for @cvExported.
  ///
  /// In en, this message translates to:
  /// **'CV exported'**
  String get cvExported;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(String error);

  /// No description provided for @joinedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Joined: {date}'**
  String joinedPrefix(String date);

  /// No description provided for @addressPrefix.
  ///
  /// In en, this message translates to:
  /// **'Address: {value}'**
  String addressPrefix(String value);

  /// No description provided for @departmentPrefix.
  ///
  /// In en, this message translates to:
  /// **'Department: {value}'**
  String departmentPrefix(String value);

  /// No description provided for @locationPrefix.
  ///
  /// In en, this message translates to:
  /// **'Location: {value}'**
  String locationPrefix(String value);

  /// No description provided for @statusPrefix.
  ///
  /// In en, this message translates to:
  /// **'Status: {value}'**
  String statusPrefix(String value);

  /// No description provided for @newOpportunity.
  ///
  /// In en, this message translates to:
  /// **'New Opportunity'**
  String get newOpportunity;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @subtasks.
  ///
  /// In en, this message translates to:
  /// **'Subtasks'**
  String get subtasks;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @blocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blocked;

  /// No description provided for @activityLogs.
  ///
  /// In en, this message translates to:
  /// **'ACTIVITY LOGS'**
  String get activityLogs;

  /// No description provided for @copiedItem.
  ///
  /// In en, this message translates to:
  /// **'Copied {name}'**
  String copiedItem(String name);

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String downloadFailed(String error);

  /// No description provided for @createNewTask.
  ///
  /// In en, this message translates to:
  /// **'Create New Task'**
  String get createNewTask;

  /// No description provided for @createTask.
  ///
  /// In en, this message translates to:
  /// **'Create Task'**
  String get createTask;

  /// No description provided for @categoryPath.
  ///
  /// In en, this message translates to:
  /// **'Category / Path'**
  String get categoryPath;

  /// No description provided for @titleExampleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., UI Implementation'**
  String get titleExampleHint;

  /// No description provided for @categoryPathHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., test sub 1 > task s 1'**
  String get categoryPathHint;

  /// No description provided for @selectAssignees.
  ///
  /// In en, this message translates to:
  /// **'Select assignees'**
  String get selectAssignees;

  /// No description provided for @taskDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Task duplicated'**
  String get taskDuplicated;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @nationalId.
  ///
  /// In en, this message translates to:
  /// **'National ID'**
  String get nationalId;

  /// No description provided for @jobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job Title'**
  String get jobTitle;

  /// No description provided for @hiringDate.
  ///
  /// In en, this message translates to:
  /// **'Hiring Date'**
  String get hiringDate;

  /// No description provided for @startingDate.
  ///
  /// In en, this message translates to:
  /// **'Starting Date'**
  String get startingDate;

  /// No description provided for @contractExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Contract Expiry Date'**
  String get contractExpiryDate;

  /// No description provided for @annualVacationDays.
  ///
  /// In en, this message translates to:
  /// **'Annual Vacation Days'**
  String get annualVacationDays;

  /// No description provided for @remainingVacationDays.
  ///
  /// In en, this message translates to:
  /// **'Remaining Vacation Days'**
  String get remainingVacationDays;

  /// No description provided for @sickLeaveDaysTaken.
  ///
  /// In en, this message translates to:
  /// **'Sick Leave Days Taken'**
  String get sickLeaveDaysTaken;

  /// No description provided for @accountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account Number'**
  String get accountNumber;

  /// No description provided for @bankName.
  ///
  /// In en, this message translates to:
  /// **'Bank Name'**
  String get bankName;

  /// No description provided for @sociallyInsured.
  ///
  /// In en, this message translates to:
  /// **'Socially Insured'**
  String get sociallyInsured;

  /// No description provided for @applyTaxes.
  ///
  /// In en, this message translates to:
  /// **'Apply Taxes'**
  String get applyTaxes;

  /// No description provided for @terminated.
  ///
  /// In en, this message translates to:
  /// **'Terminated'**
  String get terminated;

  /// No description provided for @employmentDetails.
  ///
  /// In en, this message translates to:
  /// **'Employment'**
  String get employmentDetails;

  /// No description provided for @salaryDetails.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get salaryDetails;

  /// No description provided for @leaveDetails.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveDetails;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChanged;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdated;

  /// No description provided for @archiveTaskConfirm.
  ///
  /// In en, this message translates to:
  /// **'Archive \"{title}\"?'**
  String archiveTaskConfirm(String title);

  /// No description provided for @totalPending.
  ///
  /// In en, this message translates to:
  /// **'Total Pending'**
  String get totalPending;

  /// No description provided for @totalPendingDetail.
  ///
  /// In en, this message translates to:
  /// **'All requests waiting for any approval'**
  String get totalPendingDetail;

  /// No description provided for @waitingManagerApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for manager approval'**
  String get waitingManagerApproval;

  /// No description provided for @waitingHrApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for HR approval'**
  String get waitingHrApproval;

  /// No description provided for @annualLeave.
  ///
  /// In en, this message translates to:
  /// **'Annual Leave'**
  String get annualLeave;

  /// No description provided for @generalDepartment.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get generalDepartment;

  /// No description provided for @daysRequested.
  ///
  /// In en, this message translates to:
  /// **'Days requested'**
  String get daysRequested;

  /// No description provided for @daysRequestedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} days requested'**
  String daysRequestedCount(int count);

  /// No description provided for @hrDashboardTotalEmployees.
  ///
  /// In en, this message translates to:
  /// **'TOTAL EMPLOYEES'**
  String get hrDashboardTotalEmployees;

  /// No description provided for @hrDashboardTotalPayroll.
  ///
  /// In en, this message translates to:
  /// **'TOTAL PAYROLL'**
  String get hrDashboardTotalPayroll;

  /// No description provided for @hrDashboardPayrolledByDept.
  ///
  /// In en, this message translates to:
  /// **'Payrolled by Department'**
  String get hrDashboardPayrolledByDept;

  /// No description provided for @hrDashboardAnnualizedSalary.
  ///
  /// In en, this message translates to:
  /// **'Annualized Salary Breakdown'**
  String get hrDashboardAnnualizedSalary;

  /// No description provided for @hrDashboardAttendancePerDept.
  ///
  /// In en, this message translates to:
  /// **'Employees Attendance Per Department'**
  String get hrDashboardAttendancePerDept;

  /// No description provided for @hrDashboardMonthlyTracking.
  ///
  /// In en, this message translates to:
  /// **'Monthly Tracking Analysis'**
  String get hrDashboardMonthlyTracking;

  /// No description provided for @hrDashboardListView.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get hrDashboardListView;

  /// No description provided for @hrDashboardPieChart.
  ///
  /// In en, this message translates to:
  /// **'Pie chart'**
  String get hrDashboardPieChart;

  /// No description provided for @hrDashboardLeaveRequests.
  ///
  /// In en, this message translates to:
  /// **'Leave Requests'**
  String get hrDashboardLeaveRequests;

  /// No description provided for @hrDashboardLeavePendingRecent.
  ///
  /// In en, this message translates to:
  /// **'Pending & recent leave activity'**
  String get hrDashboardLeavePendingRecent;

  /// No description provided for @hrDashboardPayslipsAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Employee PaySlips Analysis'**
  String get hrDashboardPayslipsAnalysis;

  /// No description provided for @hrDashboardSelectPayroll.
  ///
  /// In en, this message translates to:
  /// **'Select PayRoll'**
  String get hrDashboardSelectPayroll;

  /// No description provided for @hrDashboardSelectDepartment.
  ///
  /// In en, this message translates to:
  /// **'Select Department'**
  String get hrDashboardSelectDepartment;

  /// No description provided for @hrDashboardLegendAttendance.
  ///
  /// In en, this message translates to:
  /// **'(Attendance)'**
  String get hrDashboardLegendAttendance;

  /// No description provided for @hrDashboardLegendAbsence.
  ///
  /// In en, this message translates to:
  /// **'(Absence)'**
  String get hrDashboardLegendAbsence;

  /// No description provided for @hrDashboardLegendRequired.
  ///
  /// In en, this message translates to:
  /// **'(Required)'**
  String get hrDashboardLegendRequired;

  /// No description provided for @hrDashboardNoPayrollData.
  ///
  /// In en, this message translates to:
  /// **'No payroll data'**
  String get hrDashboardNoPayrollData;

  /// No description provided for @hrDashboardNoLeaveRequests.
  ///
  /// In en, this message translates to:
  /// **'No leave requests'**
  String get hrDashboardNoLeaveRequests;

  /// No description provided for @hrDashboardNoPayslipData.
  ///
  /// In en, this message translates to:
  /// **'No payslip data'**
  String get hrDashboardNoPayslipData;

  /// No description provided for @hrDashboardNoDistributionData.
  ///
  /// In en, this message translates to:
  /// **'No distribution data'**
  String get hrDashboardNoDistributionData;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
