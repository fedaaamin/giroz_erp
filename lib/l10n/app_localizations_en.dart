// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Giroz ERP';

  @override
  String get home => 'Home';

  @override
  String get sales => 'Sales';

  @override
  String get hr => 'HR';

  @override
  String get taskManager => 'Task Manager';

  @override
  String get crm => 'CRM';

  @override
  String get tracker => 'Tracker';

  @override
  String get trackerMap => 'Team Map';

  @override
  String get trackerKpis => 'KPIs';

  @override
  String get trackerTasks => 'Tasks';

  @override
  String get trackerApprovals => 'Approvals';

  @override
  String get trackerHome => 'Home';

  @override
  String get trackerRoute => 'Route';

  @override
  String get trackerStock => 'Stock';

  @override
  String get trackerInvoices => 'Invoices';

  @override
  String get trackerMore => 'More';

  @override
  String get trackerProfile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get lightMode => 'Light';

  @override
  String get darkMode => 'Dark';

  @override
  String get systemMode => 'System';

  @override
  String get english => 'English';

  @override
  String get arabic => 'Arabic';

  @override
  String get search => 'Search';

  @override
  String get filter => 'Filter';

  @override
  String get all => 'All';

  @override
  String get add => 'Add';

  @override
  String get update => 'Update';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get receive => 'Receive';

  @override
  String get returnedQuantity => 'Returned Quantity';

  @override
  String get deliveredQuantity => 'Delivered Quantity';

  @override
  String get issueNote => 'Issue Note';

  @override
  String get noResults => 'No results found';

  @override
  String get loading => 'Loading...';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get retry => 'Retry';

  @override
  String get placeholderReady => 'Placeholder screen — ready for design';

  @override
  String get quotations => 'Quotations';

  @override
  String get orders => 'Orders';

  @override
  String get deliveries => 'Deliveries';

  @override
  String get returns => 'Returns';

  @override
  String get employees => 'Employees';

  @override
  String get attendance => 'Attendance';

  @override
  String attendanceMonthHistory(int count) {
    return '$count records this month';
  }

  @override
  String get noAttendanceThisMonth => 'No attendance records for this month';

  @override
  String get attendanceMonthTitle => 'Monthly Attendance';

  @override
  String attendanceMonthSummary(int completed, int total) {
    return '$completed of $total days completed checkout';
  }

  @override
  String get presentLabel => 'Present';

  @override
  String get lateLabel => 'Late';

  @override
  String get entryTime => 'Entry';

  @override
  String get exitTime => 'Exit';

  @override
  String get durationLabel => 'Duration';

  @override
  String get daysShort => 'Days';

  @override
  String get leaveRequests => 'Requests';

  @override
  String get payroll => 'Payroll';

  @override
  String get latest => 'Latest';

  @override
  String get confirmSelected => 'Confirm Selected';

  @override
  String get editable => 'Editable';

  @override
  String get cycleType => 'Cycle Type';

  @override
  String get totalGrossSalary => 'Total Gross Salary';

  @override
  String get totalTaxes => 'Total Taxes';

  @override
  String get totalBonuses => 'Total Bonuses';

  @override
  String get totalDeduction => 'Total Deduction';

  @override
  String get totalNetSalary => 'Total Net Salary';

  @override
  String get benefit => 'Benefit';

  @override
  String get totalLoans => 'Total Loans';

  @override
  String get paidLoans => 'Paid loans';

  @override
  String get unpaidLoans => 'Unpaid loans';

  @override
  String get paymentStatus => 'Payment Status';

  @override
  String get selectAll => 'Select all';

  @override
  String get latestEditableHint =>
      'Only the latest payroll can be edited and confirmed.';

  @override
  String get searchPayroll => 'Search payroll by name or date';

  @override
  String get noPayrollFound => 'No payroll periods found';

  @override
  String get noSearchResults => 'No results match your search';

  @override
  String get tasks => 'Tasks';

  @override
  String get projects => 'Projects';

  @override
  String get assignments => 'Assignments';

  @override
  String get leads => 'Leads';

  @override
  String get customers => 'Customers';

  @override
  String get opportunities => 'Opportunities';

  @override
  String get status => 'Status';

  @override
  String get draft => 'Draft';

  @override
  String get pending => 'Pending';

  @override
  String get approved => 'Approved';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get open => 'Open';

  @override
  String get inProgress => 'In Progress';

  @override
  String get closed => 'Closed';

  @override
  String get won => 'Won';

  @override
  String get lost => 'Lost';

  @override
  String get dashboardWelcome => 'Welcome to Giroz ERP';

  @override
  String get dashboardSubtitle =>
      'Select a module to get started. Screens are stubs awaiting your designs.';

  @override
  String itemsCount(int count) {
    return '$count items';
  }

  @override
  String get erpBrand => 'ERP';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get loginSubtitle => 'Sign in to manage your organization efficiently';

  @override
  String get emailOrUsername => 'Email or Username';

  @override
  String get emailOrUsernameHint => 'Nexus@enterprise.com';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => '••••••••';

  @override
  String get companyId => 'Company Name';

  @override
  String get companyIdHint => 'Enter Company Name';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get forgotPasswordComingSoon => 'Password recovery coming soon';

  @override
  String get signIn => 'Sign In';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get authFieldsRequired => 'All fields are required';

  @override
  String get authInvalidCredentials => 'Invalid email, password, or company ID';

  @override
  String get authNetworkError =>
      'Cannot reach HR server. Check internet and try again.';

  @override
  String get loginDemoAccountsHint =>
      'API login uses real HR users.\nDemo manager: manager@giroz.com / 123456\nDemo employee: employee@giroz.com / 123456';

  @override
  String get profile => 'Profile';

  @override
  String get employeePortal => 'Employee portal';

  @override
  String get employeeRequests => 'Requests';

  @override
  String get employeeHomeTasksHint => 'View and update your assigned tasks';

  @override
  String get employeeHomeAttendanceHint => 'Check your attendance record';

  @override
  String get employeeHomeRequestsHint => 'Submit and track HR requests';

  @override
  String get employeeHomeProfileHint => 'Account and security settings';

  @override
  String get hrCheckIn => 'Check In';

  @override
  String get hrCheckOut => 'Check Out';

  @override
  String get hrForceCheckOut => 'Force check out (reset)';

  @override
  String get hrCheckedIn => 'Checked In';

  @override
  String get hrCheckedOut => 'Checked Out';

  @override
  String get hrCheckInHint =>
      'Fingerprint, face ID, and location are required for check-in/out';

  @override
  String get hrSummary => 'Summary';

  @override
  String get hrWorkHours => 'Work Hours';

  @override
  String get hrVacationBalance => 'Vacation Balance';

  @override
  String get hrPendingRequests => 'Pending Requests';

  @override
  String get hrApproved => 'Approved';

  @override
  String get hrUnitDays => 'days';

  @override
  String get hrUnitHours => 'hrs';

  @override
  String get hrUnitDaysLeft => 'days left';

  @override
  String get hrEnableLocation => 'Enable location';

  @override
  String get hrBiometricReasonCheckIn =>
      'Verify fingerprint or Face ID to check in';

  @override
  String get hrBiometricReasonCheckOut =>
      'Verify fingerprint or Face ID to check out';

  @override
  String get hrBiometricRequired =>
      'Fingerprint or Face ID required for check-in/out';

  @override
  String get hrBiometricUnavailable =>
      'Set up fingerprint or Face ID on this device';

  @override
  String get hrBiometricCanceled => 'Biometric verification canceled';

  @override
  String get hrKpi => 'KPI';

  @override
  String get myKpis => 'My KPIs';

  @override
  String get teamKpis => 'Team KPIs';

  @override
  String get cycles => 'cycles';

  @override
  String kpiCycleCount(int count) {
    return '$count cycles';
  }

  @override
  String get notAvailable => '—';

  @override
  String get hrMore => 'More';

  @override
  String get payslips => 'Payslips';

  @override
  String get payslipDetails => 'Payslip Details';

  @override
  String get payslipHistory => 'Payslip history';

  @override
  String get noPayslipsFound => 'No payslips found';

  @override
  String get yearlySummary => 'Yearly summary';

  @override
  String get netSalary => 'Net salary';

  @override
  String get grossSalary => 'Gross salary';

  @override
  String get basicSalary => 'Basic salary';

  @override
  String get taxes => 'Taxes';

  @override
  String get insurance => 'Insurance';

  @override
  String get loanRepayments => 'Loan repayments';

  @override
  String get loanDeduction => 'Loan deduction';

  @override
  String get remainingLoan => 'Remaining loan';

  @override
  String get totalDeductions => 'Total deductions';

  @override
  String get bonus => 'Bonus';

  @override
  String get bonuses => 'Bonuses';

  @override
  String get totalBonus => 'Total bonus';

  @override
  String get otherEarnings => 'Other earnings';

  @override
  String get overtimePay => 'Overtime pay';

  @override
  String get currency => 'Currency';

  @override
  String get notes => 'Notes';

  @override
  String get earnings => 'Earnings';

  @override
  String get deductions => 'Deductions';

  @override
  String get attendanceSummary => 'Attendance summary';

  @override
  String get salaryBreakdown => 'Salary breakdown';

  @override
  String get workingDays => 'Working days';

  @override
  String get presentDays => 'Present days';

  @override
  String get absentDays => 'Absent days';

  @override
  String get overtimeHours => 'Overtime hours';

  @override
  String get myAttendance => 'My Attendance';

  @override
  String get requestDetails => 'Request Details';

  @override
  String get loanAmount => 'Loan amount';

  @override
  String get monthlyRepayment => 'Monthly repayment';

  @override
  String get requestedTime => 'Requested time';

  @override
  String get minutes => 'Minutes';

  @override
  String get updated => 'Updated';

  @override
  String get approvingManager => 'Approving manager';

  @override
  String get approvingHr => 'Approving HR';

  @override
  String get rejectionReason => 'Rejection reason';

  @override
  String get rejectedBy => 'Rejected by';

  @override
  String get request => 'Request';

  @override
  String get activity => 'Activity';

  @override
  String get myRequestsTitle => 'My Requests';

  @override
  String get details => 'Details';

  @override
  String get showAll => 'Show all';

  @override
  String get searchByRequestTypeOrId => 'Search by request type or ID';

  @override
  String showingRequestsCount(int count) {
    return 'Showing $count requests';
  }

  @override
  String get dashboard => 'Dashboard';

  @override
  String hiUser(String name) {
    return 'Hi, $name';
  }

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get mainModules => 'Main Modules';

  @override
  String get modulesEmpty => 'No modules here';

  @override
  String get favoriteDashboard => 'Favorite Dashboard';

  @override
  String get newLead => 'New Lead';

  @override
  String get newLeadSubtitle => 'Add prospect to CRM.';

  @override
  String get newTask => 'New Task';

  @override
  String get newTaskSubtitle => 'Schedule a follow-up.';

  @override
  String get taskAction => 'Task';

  @override
  String get attendanceAction => 'Attendance';

  @override
  String get payrollAction => 'Payroll';

  @override
  String get payrollSubtitle => 'Manage disbursements.';

  @override
  String get generateReport => 'Generate Report';

  @override
  String get generateReportSubtitle => 'Create PDF analytic.';

  @override
  String get more => 'More';

  @override
  String get totalSales => 'Total Sales';

  @override
  String get revenueWinRatio => 'Revenue Win Ratio';

  @override
  String get efficiencyOptimized => 'Efficiency Optimized';

  @override
  String get firstWeek => '1st Week';

  @override
  String get current => 'Current';

  @override
  String get salesAnalytics => 'Sales Analytics';

  @override
  String get hrOverview => 'HR Overview';

  @override
  String get crmManagement => 'CRM Management';

  @override
  String get inventoryFlow => 'Inventory Flow';

  @override
  String get appMode => 'App Mode';

  @override
  String get profileAndSecurity => 'Profile & Security';

  @override
  String get personalDetails => 'Personal Details';

  @override
  String get security => 'Security';

  @override
  String get fullName => 'Full Name';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get phone => 'Phone';

  @override
  String get residentialAddress => 'Residential Address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get change => 'Change';

  @override
  String get twoFactorAuth => 'Two-Factor Auth';

  @override
  String get twoFactorEnabled => 'Enabled via Authenticator';

  @override
  String get twoFactorDisabled => 'Disabled';

  @override
  String get logout => 'Logout';

  @override
  String get logoutConfirmTitle => 'Logout?';

  @override
  String get logoutConfirmMessage => 'Are you sure you want to logout?';

  @override
  String get edit => 'Edit';

  @override
  String get administrator => 'Administrator';

  @override
  String get notifications => 'Notifications';

  @override
  String get activeEmployees => 'Active Employees';

  @override
  String get attendanceOverview => 'Attendance Overview';

  @override
  String get leaveRequestsCount => 'Leave Requests';

  @override
  String get leadsPipeline => 'Leads Pipeline';

  @override
  String get conversionRate => 'Conversion Rate';

  @override
  String get stockFlow => 'Stock Flow';

  @override
  String get lowStockAlerts => 'Low Stock Alerts';

  @override
  String get presentRate => 'Present Rate';

  @override
  String get exitConfirmTitle => 'Exit';

  @override
  String get exitConfirmMessage => 'Are you sure to exit?';

  @override
  String get crmKpiTargeted => 'Targeted';

  @override
  String get crmKpiClosed => 'Closed';

  @override
  String get crmKpiPipeline => 'Pipeline';

  @override
  String get crmKpiRate => 'Close Rate';

  @override
  String get crmTrendStable => 'stable';

  @override
  String get crmSalesStages => 'Sales Stages';

  @override
  String get crmSuccessRate => 'Success Rate';

  @override
  String get crmCampaignPerformance => 'Campaign Performance';

  @override
  String get crmCampaignBreakdown => 'Channel reach breakdown';

  @override
  String get crmRevenueWinRatio => 'Revenue Win Ratio';

  @override
  String get crmDealsWon => 'Deals Won';

  @override
  String get crmDealsLost => 'Deals Lost';

  @override
  String get crmNavDeletedLeads => 'Deleted Leads';

  @override
  String get crmNavTickets => 'Tickets';

  @override
  String get crmNavFeedback => 'Feedback';

  @override
  String get crmKpiOverview => 'KPI Overview';

  @override
  String get crmAllLeads => 'All Leads';

  @override
  String get crmShowingAllStages => 'Showing: All Stages';

  @override
  String crmShowingStage(String stage) {
    return 'Showing: $stage';
  }

  @override
  String get crmMoveBlockedTitle => 'Action Restricted';

  @override
  String get crmMoveBlockedBody =>
      'Leads can only move forward in the pipeline. Backward moves are not allowed.';

  @override
  String get crmAcknowledge => 'Acknowledge';

  @override
  String get crmQuotationDetailsTitle => 'Quotation Details';

  @override
  String crmCreateQuotationTitle(String leadName) {
    return 'Create New Quotation for $leadName?';
  }

  @override
  String get crmCreateQuotationBody =>
      'The lead will move to Quotation stage and open the quotation form.';

  @override
  String get crmMustCreateQuotationTitle => 'Quotation required';

  @override
  String get crmMustCreateQuotationBody =>
      'You have not created a quotation for this lead yet. Create the quotation first and move the lead to the Quotation stage before skipping ahead.';

  @override
  String get crmCreateQuotation => 'Create Quotation';

  @override
  String get crmQuotationLinked => 'Quotation saved and linked to lead';

  @override
  String get crmQuotationNumber => 'Quotation Number';

  @override
  String get crmQuotationFreezeTitle => 'Quotation Finalization Check';

  @override
  String get crmQuotationFreezeBody =>
      'Moving past the Quotation stage will freeze the quotation amount. Do you want to proceed?';

  @override
  String get crmConfirmProceed => 'Confirm & Proceed';

  @override
  String get crmMoveToNegotiateTitle => 'Move to Negotiation?';

  @override
  String crmMoveToNegotiateBody(String leadName) {
    return 'Are you sure you want to move $leadName to the Negotiate stage?';
  }

  @override
  String get crmMovedToNegotiate => 'Lead moved to Negotiate stage';

  @override
  String get crmCreateSalesOrderTitle => 'Create Sales Order?';

  @override
  String crmCreateSalesOrderBody(String customerName) {
    return 'Moving this lead to Closed Win will automatically generate a new Sales Order for $customerName. Do you want to proceed?';
  }

  @override
  String get crmCreateAndConfirm => 'Create & Confirm';

  @override
  String crmClosedWonSalesOrderCreated(String orderNumber) {
    return 'Lead updated to Closed Win & Sales Order $orderNumber created successfully!';
  }

  @override
  String get crmSkipStagesTitle => 'Skip Stages?';

  @override
  String get crmSkipStagesBody =>
      'You are skipping intermediate stages (Quotation / Action phases). Are you sure you want to fast-track this opportunity?';

  @override
  String get crmClosedWonTitle => 'Close as Won';

  @override
  String get crmFinalDealValue => 'Final Deal Value';

  @override
  String get crmCloseDate => 'Close Date';

  @override
  String get crmFeedbackNotes => 'Feedback notes (optional)';

  @override
  String get crmMarkWon => 'Mark as Won';

  @override
  String get crmClosedLostTitle => 'Reason for Loss';

  @override
  String get crmClosedLostBody =>
      'Select a mandatory reason before closing this opportunity as lost.';

  @override
  String get crmMarkLost => 'Mark as Lost';

  @override
  String get crmAdvancedSearch => 'Advanced Search';

  @override
  String get crmSearchLabel => 'Search';

  @override
  String get crmSearchHint => 'Search';

  @override
  String get crmSalesPersons => 'Sales Persons';

  @override
  String get crmSelectSalesPerson => 'Please select...';

  @override
  String get crmCustomer => 'Customer';

  @override
  String get crmSelectCustomer => 'Please select...';

  @override
  String get crmSource => 'Source';

  @override
  String get crmSelectSource => 'Please select...';

  @override
  String get crmSourceCampaign => 'Campaign';

  @override
  String get crmSourceOutside => 'outside';

  @override
  String get crmSourceOther => 'Other';

  @override
  String get crmCampaignChannel => 'Campaign Channel';

  @override
  String get crmFromDate => 'From';

  @override
  String get crmFromDateHint => 'From Date';

  @override
  String get crmToDate => 'To';

  @override
  String get crmToDateHint => 'To Date';

  @override
  String get crmFromText => 'From Text';

  @override
  String get crmFromTextHint => 'From Text';

  @override
  String get crmChannelsOutCampaign => 'Channels Out Campaign';

  @override
  String get crmSelectChannel => 'Select Channel';

  @override
  String get crmApplyFilters => 'Apply Filters';

  @override
  String get crmResetFilters => 'Reset';

  @override
  String get crmAddNewLead => 'Add New Lead';

  @override
  String get crmNewLeadBreadcrumb => 'CRM / New Lead Entry';

  @override
  String get crmPrimaryDetails => 'Primary Details';

  @override
  String get crmContactChannels => 'Contact Channels';

  @override
  String get crmSalesData => 'Sales Data';

  @override
  String get crmAdditionalNotes => 'Additional Notes';

  @override
  String get crmLeadName => 'Lead Name';

  @override
  String get crmLeadNameHint => 'e.g. Ahmed Mansour';

  @override
  String get crmCompanyName => 'Company Name';

  @override
  String get crmCompanyNameHint => 'e.g. Nexus Solutions';

  @override
  String get crmEmailAddress => 'Email Address';

  @override
  String get crmEmailHint => 'ahmed.m@company.com';

  @override
  String get crmPhoneNumber => 'Phone Number';

  @override
  String get crmPhoneHint => '+20 1XX XXX XXXX';

  @override
  String get crmLeadStatus => 'Lead Status';

  @override
  String get crmTargetedAmount => 'Targeted Amount';

  @override
  String get crmEstimatedValue => 'Estimated Value';

  @override
  String get crmAssignedSalesperson => 'Assigned Salesperson';

  @override
  String get crmNotesHint =>
      'Enter important details about the lead\'s requirements, meeting summaries, or special instructions...';

  @override
  String get crmSaveLead => 'Save Lead';

  @override
  String get crmFieldRequired => 'This field is required';

  @override
  String get crmInvalidEmail => 'Enter a valid email';

  @override
  String get crmLeadCreated => 'Lead saved';

  @override
  String get crmClientLabel => 'Client';

  @override
  String get crmLeadIdLabel => 'Lead ID';

  @override
  String get crmAmount => 'Amount';

  @override
  String get crmAmountClosed => 'Amount Closed';

  @override
  String get crmAmountLost => 'Amount Lost';

  @override
  String get crmVendor => 'Vendor';

  @override
  String get crmVendorPhone => 'Vendor Phone';

  @override
  String get crmSalesOrders => 'Sales Orders';

  @override
  String get crmAssignedAdmin => 'Assigned Admin';

  @override
  String get crmQuotationNo => 'Quotation No.';

  @override
  String get crmTabOverview => 'Overview';

  @override
  String get crmTabTimeline => 'Timeline';

  @override
  String get crmTabNotes => 'Notes';

  @override
  String get crmTabFiles => 'Files';

  @override
  String get crmContactInformation => 'Contact Information';

  @override
  String get crmPrimaryMobile => 'Primary Mobile';

  @override
  String get crmBusinessAddress => 'Business Address';

  @override
  String get crmProductInterest => 'Product Interest';

  @override
  String get crmPrimaryCategory => 'Primary Category';

  @override
  String get crmEstimatedUsers => 'Estimated Users';

  @override
  String get crmDecisionStage => 'Decision Stage';

  @override
  String get crmPrivateNotes => 'Private Notes';

  @override
  String get crmAddNote => 'Add Note';

  @override
  String get crmNoNotesYet => 'No internal notes for this lead yet.';

  @override
  String get crmNoPhone => 'No phone number on this lead';

  @override
  String get crmCalling => 'Calling';

  @override
  String get crmEditLead => 'Edit Lead';

  @override
  String get crmAddComment => 'Add Comment';

  @override
  String get crmCommentHint => 'Write your comment...';

  @override
  String get crmPostComment => 'Post Comment';

  @override
  String get crmCommentAdded => 'Comment added';

  @override
  String get crmDeleteNoteTitle => 'Delete note?';

  @override
  String crmDeleteNoteBody(String preview) {
    return 'Remove this note from the lead?\n\n\"$preview\"';
  }

  @override
  String get crmNoteRemoved => 'Note removed';

  @override
  String get crmLeadUpdated => 'Lead updated';

  @override
  String get crmStageMovedTitle => 'Stage changed';

  @override
  String crmStageMovedBody(String actor, String from, String to) {
    return '$actor moved this lead from $from to $to';
  }

  @override
  String crmStageMovedToBody(String actor, String to) {
    return '$actor moved this lead to $to';
  }

  @override
  String crmStageMovedFromBody(String actor, String from) {
    return '$actor moved this lead from $from';
  }

  @override
  String get crmStageCreatedTitle => 'Created';

  @override
  String crmStageCreatedBody(String actor) {
    return '$actor created this lead';
  }

  @override
  String get crmNoStageHistory => 'No stage move history yet.';

  @override
  String crmSameCustomerLeads(int count) {
    return 'Customer leads ($count)';
  }

  @override
  String get crmNoSameCustomerLeads => 'No other leads for this customer.';

  @override
  String get crmCurrentLead => 'Current';

  @override
  String get crmCustomerDetails => 'Customer Details';

  @override
  String get crmThisLeadDetails => 'This Lead Details';

  @override
  String get crmCustomerLeadsCount => 'Leads count';

  @override
  String get crmCustomerPipelineValue => 'Pipeline value';

  @override
  String get crmAllCustomerLeadsDetails => 'All leads for this customer';

  @override
  String get crmAllCustomerLeadsDetailsHint =>
      'Shown because this lead is Closed Won or Closed Lost.';

  @override
  String get crmSameCustomerLeadsClosedHint =>
      'Full lead details for every customer lead appear when this lead is Closed Won or Closed Lost.';

  @override
  String get crmMergedCustomerCards => 'Customers';

  @override
  String crmMergedLeadsCount(int count) {
    return '$count merged leads';
  }

  @override
  String crmLeadsTotalCount(int count) {
    return '$count leads total';
  }

  @override
  String get crmAddFile => 'Add file';

  @override
  String get crmSaveFiles => 'Save';

  @override
  String get crmNoFiles => 'No files yet';

  @override
  String get crmFilesSaved => 'Files saved';

  @override
  String crmFileDownloaded(String path) {
    return 'Saved to $path';
  }

  @override
  String get crmFileMissing => 'File not found';

  @override
  String get crmFilePickFailed => 'Could not add file';

  @override
  String get crmDeleteFileTitle => 'Remove file?';

  @override
  String crmDeleteFileBody(String name) {
    return 'Remove \"$name\" from this lead?';
  }

  @override
  String get crmFileRemoved => 'File removed';

  @override
  String get crmFileRemoveFailed => 'Could not remove file';

  @override
  String get crmPendingFilesHint =>
      'New files — tap Save to keep them on this lead';

  @override
  String get crmSearchDeletedLeadsHint => 'Search deleted leads...';

  @override
  String get crmNoDeletedLeadsFound => 'No Deleted Leads Found';

  @override
  String get crmRestoreLead => 'Restore';

  @override
  String get crmPermanentDelete => 'Permanent Delete';

  @override
  String get crmPermanentDeleteTitle => 'Permanently delete lead?';

  @override
  String crmPermanentDeleteBody(String title) {
    return 'Remove \"$title\" forever? This cannot be undone.';
  }

  @override
  String get crmLeadRestored => 'Lead restored to CRM';

  @override
  String get crmLeadPermanentlyDeleted => 'Lead permanently deleted';

  @override
  String get crmReasonForDeletion => 'Reason for Deletion';

  @override
  String get crmDeletionReasonHint => 'Choose a reason from the list below';

  @override
  String get crmAddNewDeletionReason => '+ Add New Reason';

  @override
  String get crmCustomDeletionReasonHint => 'Enter custom reason';

  @override
  String get crmSaveReason => 'Save Reason';

  @override
  String get crmDeleteLead => 'Delete Lead';

  @override
  String get crmLeadDeleted => 'Lead moved to Deleted Leads';

  @override
  String get crmDeletedLeadTitle => 'Lead title';

  @override
  String get crmDeletedLeadDescription => 'Description';

  @override
  String get crmDeletedLeadIcon => 'Icon';

  @override
  String get crmDeletedLeadErrorAccent => 'Highlight as critical';

  @override
  String get crmReasonErrorAccent => 'Highlight as error reason';

  @override
  String get crmDeletedLeadAdded => 'Deleted lead added';

  @override
  String get crmDeletedLeadUpdated => 'Deleted lead updated';

  @override
  String get crmDeletedLeadRemoved => 'Deleted lead removed';

  @override
  String get crmDeleteDeletedLeadTitle => 'Remove deleted lead?';

  @override
  String crmDeleteDeletedLeadBody(String title) {
    return 'Remove \"$title\" from the deleted leads list?';
  }

  @override
  String crmStageOrderHint(int step) {
    return 'Pipeline step $step';
  }

  @override
  String get crmStagesTitle => 'CRM Stages';

  @override
  String get crmSearchStagesHint => 'Search stages...';

  @override
  String get crmNoStagesFound => 'No stages match your search';

  @override
  String crmStageHours(int hours) {
    return '$hours Hours';
  }

  @override
  String get crmStageActionQuotation => 'Quotation';

  @override
  String get crmStageActionConfirm => 'Confirm';

  @override
  String get crmStageActionOrder => 'Order';

  @override
  String get crmStageActionSalesOrder => 'Sales Order';

  @override
  String get crmStageActionClosedLose => 'Closed Lose';

  @override
  String get crmAddStage => 'Add Stage';

  @override
  String get crmEditStage => 'Edit Stage';

  @override
  String get crmStageTitleEn => 'Title (English)';

  @override
  String get crmStageTitleAr => 'Title (Arabic)';

  @override
  String get crmStageHoursLabel => 'Hours';

  @override
  String get crmStageNumberLabel => 'Stage no.';

  @override
  String get crmStageUseSalesOrder => 'Use Sales Order action';

  @override
  String get crmStageAdded => 'Stage added';

  @override
  String get crmStageUpdated => 'Stage updated';

  @override
  String get crmStageDeleted => 'Stage deleted';

  @override
  String get crmDeleteStageTitle => 'Delete stage?';

  @override
  String crmDeleteStageBody(String title) {
    return 'Remove \"$title\" from CRM stages?';
  }

  @override
  String get crmStageMapHint => 'Map status (unique across stages)';

  @override
  String get crmStageSelectStatus => 'Select status';

  @override
  String get crmSaveStageConfig => 'Save Stage Mapping';

  @override
  String get crmStageConfigSaved => 'Stage mapping saved';

  @override
  String get crmStageConfigInvalid => 'Fix stage mapping before saving';

  @override
  String crmStageDuplicateWarning(String status) {
    return '$status is already mapped to another stage.';
  }

  @override
  String get crmStageEmptyMappings =>
      'Map a status for every stage before saving.';

  @override
  String get crmAddTicket => 'Add Ticket';

  @override
  String get crmEditTicket => 'Edit Ticket';

  @override
  String get crmTicketTitleHint => 'Ticket title';

  @override
  String get crmTicketDescription => 'Description';

  @override
  String get crmTicketStatus => 'Status';

  @override
  String get crmSearchTicketsHint => 'Search tickets...';

  @override
  String get crmNoTicketsFound => 'No tickets found';

  @override
  String get crmTicketAdded => 'Ticket added';

  @override
  String get crmTicketUpdated => 'Ticket updated';

  @override
  String get crmTicketDeleted => 'Ticket deleted';

  @override
  String get crmDeleteTicketTitle => 'Delete ticket?';

  @override
  String crmDeleteTicketBody(String title) {
    return 'Remove \"$title\" from tickets?';
  }

  @override
  String get crmAddFeedback => 'Add Feedback';

  @override
  String get crmEditFeedback => 'Edit Feedback';

  @override
  String get crmFeedbackTitle => 'Title';

  @override
  String get crmFeedbackBody => 'Feedback details';

  @override
  String get crmFeedbackRating => 'Rating';

  @override
  String get crmSearchFeedbackHint => 'Search feedback...';

  @override
  String get crmNoFeedbackFound => 'No feedback found';

  @override
  String get crmFeedbackAdded => 'Feedback added';

  @override
  String get crmFeedbackUpdated => 'Feedback updated';

  @override
  String get crmFeedbackDeleted => 'Feedback deleted';

  @override
  String get crmDeleteFeedbackTitle => 'Delete feedback?';

  @override
  String crmDeleteFeedbackBody(String title) {
    return 'Remove \"$title\" from feedback?';
  }

  @override
  String get delete => 'Delete';

  @override
  String get requiredField => 'This field is required';

  @override
  String get widgetMenu => 'Widget Menu';

  @override
  String get widgetCategorySalesDashboard => 'Sales';

  @override
  String get widgetCategoryCrmDashboard => 'Customer Lead (CRM)';

  @override
  String get widgetCategoryTasksDashboard => 'Task Management';

  @override
  String get widgetCategoryHrDashboard => 'Human Resources (HR)';

  @override
  String get widgetSalesCards => 'Sales Cards';

  @override
  String get widgetSalesOrders => 'Sales Orders';

  @override
  String get widgetSalesNetPerformance => 'Net Performance Overview';

  @override
  String get widgetSalesQuotationsByStatus => 'Quotations by Status';

  @override
  String get widgetSalesOrdersByStatus => 'Sales Orders by Status';

  @override
  String get widgetSalesTopCustomers => 'Top Customers';

  @override
  String get widgetSalesPerformanceRankings => 'Performance Rankings';

  @override
  String get widgetTargetedKpi => 'Targeted KPI';

  @override
  String get widgetClosedKpi => 'Closed KPI';

  @override
  String get widgetPipelineKpi => 'Pipeline KPI';

  @override
  String get widgetRateKpi => 'Rate KPI';

  @override
  String get widgetSalesStagesRadial => 'Sales Stages Radial';

  @override
  String get chartAddedToHome => 'Added to Favorite Dashboard';

  @override
  String get chartRemovedFromHome => 'Removed from Favorite Dashboard';

  @override
  String get widgetTaskStatus => 'Task Status';

  @override
  String get widgetPriorityMatrix => 'Priority Matrix';

  @override
  String get widgetProjectOverview => 'Project Overview';

  @override
  String get widgetAttendanceGauge => 'Attendance Gauge';

  @override
  String get widgetPayrollSummary => 'Payroll Summary';

  @override
  String get widgetTotalEmployees => 'Total Employees';

  @override
  String get widgetPayrollByDepartment => 'Payroll by Department';

  @override
  String get widgetEmployeeDistribution => 'Employee Distribution';

  @override
  String get widgetPayslipAnalysis => 'Payslip Analysis';

  @override
  String get widgetPriorityHigh => 'High';

  @override
  String get widgetPriorityMed => 'Medium';

  @override
  String get widgetPriorityLow => 'Low';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get customize => 'Customize';

  @override
  String get showMore => 'Show More';

  @override
  String get openWidgetMenu => 'Open Widget Menu';

  @override
  String get favoriteWidgetsHint =>
      'Pick module charts & widgets for your Favorite Dashboard';

  @override
  String get favoriteWidgetsEmpty =>
      'No widgets selected. Tap Customize to add some.';

  @override
  String favoriteWidgetsMax(int count) {
    return 'You can choose up to $count favorites';
  }

  @override
  String get salesDashboard => 'Sales Dashboard';

  @override
  String get netPerformanceOverview => 'Net Performance Overview';

  @override
  String get totalSalesSold => 'Total Sales Sold';

  @override
  String get returnsLabel => 'Returns';

  @override
  String get netRevenue => 'Net Revenue';

  @override
  String get quotationsByStatus => 'Quotations by Status';

  @override
  String get salesOrdersByStatus => 'Sales Orders by Status';

  @override
  String get topCustomers => 'Top Customers';

  @override
  String get salesCustomerDetails => 'Customer Details';

  @override
  String get salesPersonDetails => 'Sales Person Details';

  @override
  String get salesTeamDetails => 'Sales Team Details';

  @override
  String get overview => 'Overview';

  @override
  String get rank => 'Rank';

  @override
  String get tier => 'Tier';

  @override
  String get category => 'Category';

  @override
  String get profileName => 'Name';

  @override
  String get performanceRankings => 'Performance Rankings';

  @override
  String get salesTeams => 'Sales Teams';

  @override
  String get quotes => 'Quotes';

  @override
  String get logistics => 'Delivery';

  @override
  String get yearly => 'Yearly';

  @override
  String get partially => 'Partially';

  @override
  String get fully => 'Fully';

  @override
  String get showLess => 'Show Less';

  @override
  String get filterOptions => 'Filter Options';

  @override
  String get dateRangeType => 'Date Range Type';

  @override
  String get selectUsers => 'Select Users';

  @override
  String get selectCustomers => 'Select Customers';

  @override
  String get pleaseSelect => 'Please select...';

  @override
  String get apply => 'Apply';

  @override
  String get close => 'Close';

  @override
  String get reset => 'Reset';

  @override
  String get dateRangeThisMonth => 'This Month';

  @override
  String get dateRangeLastMonth => 'Last Month';

  @override
  String get dateRangeThisQuarter => 'This Quarter';

  @override
  String get dateRangeThisYear => 'This Year';

  @override
  String get dateRangeLastYear => 'Last Year';

  @override
  String get dateRangeAllTime => 'All Time';

  @override
  String get salesOrdersTitle => 'Sales Orders';

  @override
  String get advancedSearch => 'Advanced Search';

  @override
  String get allSalesRepresentatives => 'All Sales Representatives';

  @override
  String get searchCustomerOrId => 'Search customer or ID...';

  @override
  String get quotation => 'Quotation';

  @override
  String get customerName => 'Customer Name';

  @override
  String get orderDate => 'Order Date';

  @override
  String get totalAmount => 'Total Amount';

  @override
  String get addNewSalesOrder => 'Add New Sales Order';

  @override
  String get selectCustomer => 'Select Customer';

  @override
  String get createNewCustomer => 'Create new customer';

  @override
  String get createCustomerUnavailable =>
      'Create customer is not available yet';

  @override
  String get createCustomer => 'Create Customer';

  @override
  String get representativeName => 'Representative Name';

  @override
  String get pleaseChoosePaymentTerm => 'Please Choose Payment Term';

  @override
  String get customerPaymentMethod => 'Customer Payment Method';

  @override
  String get pleaseChooseCustomerPaymentMethod =>
      'Please Choose Customer Payment Method';

  @override
  String get customerAddress => 'Address';

  @override
  String get country => 'Country';

  @override
  String get pleaseChooseCountry => 'Please choose country';

  @override
  String get government => 'Government';

  @override
  String get pleaseChooseGovernment => 'Please choose government';

  @override
  String get communication => 'Communication';

  @override
  String get selectCustomerHint => 'Select a customer...';

  @override
  String get chooseCustomerBeforeAddItem =>
      'Choose a customer first before adding items';

  @override
  String get quotationNumberOptional => 'Quotation Number (Optional)';

  @override
  String get quotationNumber => 'Quotation Number';

  @override
  String get selectQuotation => 'Select quotation';

  @override
  String get quotationRequired => 'Select a quotation';

  @override
  String get expectedDelivery => 'Expected Delivery';

  @override
  String get salesOrderCurrency => 'Sales Order Currency';

  @override
  String get paymentTerms => 'Payment Terms';

  @override
  String get associatedBy => 'Associated By';

  @override
  String get selectRepresentative => 'Select representative...';

  @override
  String get lineItems => 'Line Items';

  @override
  String get addItem => 'Add Item';

  @override
  String get noItemsAddedYet => 'No items added yet';

  @override
  String get internalNotes => 'Internal Notes';

  @override
  String get specialInstructionsHint => 'Special instructions or notes...';

  @override
  String get createOrder => 'Create Order';

  @override
  String get quickActionMenu => 'Quick Action Menu';

  @override
  String get openQuickActionMenu => 'Open Quick Action Menu';

  @override
  String get quickActionsHint =>
      'Pick actions from every module for your home Quick Actions';

  @override
  String get quickActionsEmpty =>
      'No actions selected. Tap Open Quick Action Menu to add some.';

  @override
  String quickActionsMax(int count) {
    return 'You can choose up to $count quick actions';
  }

  @override
  String get addLineItem => 'Add Line Item';

  @override
  String get editLineItem => 'Edit Line Item';

  @override
  String get itemName => 'Item Name';

  @override
  String get itemNameHint => 'Product or service name';

  @override
  String get itemNameRequired => 'Item name is required';

  @override
  String get itemSku => 'SKU / Code';

  @override
  String get itemSkuHint => 'e.g. SKU-1001';

  @override
  String get itemDescription => 'Description';

  @override
  String get itemDescriptionHint => 'Optional details...';

  @override
  String get quantity => 'Quantity';

  @override
  String quantityChangedFromTo(String from, String to) {
    return 'Quantity changed from $from to $to';
  }

  @override
  String quantitySalesLimitRange(String min, String max) {
    return 'Choose between $min and $max';
  }

  @override
  String quantitySalesLimitMin(String min) {
    return 'Minimum is $min';
  }

  @override
  String quantitySalesLimitMax(String max) {
    return 'Maximum is $max';
  }

  @override
  String categoryUnitEquivalent(String quantity, String unit) {
    return 'Equals $quantity $unit';
  }

  @override
  String get itemQuantityRequired => 'Quantity must be greater than 0';

  @override
  String get unit => 'Unit';

  @override
  String get unitPrice => 'Unit Price';

  @override
  String get itemPriceRequired => 'Enter a valid unit price';

  @override
  String get discountPercent => 'Discount %';

  @override
  String get discountValue => 'Discount Value';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get discount => 'Discount';

  @override
  String get lineTotal => 'Line Total';

  @override
  String get totalBeforeDiscount => 'Total Before Discount';

  @override
  String get totalAfterDiscount => 'Total After Discount';

  @override
  String get subtotalAfterDiscount => 'Sub Total After Discount';

  @override
  String get uom => 'UOM';

  @override
  String get tax => 'Tax';

  @override
  String get taxAmount => 'Tax Amount';

  @override
  String get deductionAmount => 'Deduction Amount';

  @override
  String get afterTax => 'After Tax';

  @override
  String get orderDetails => 'Order Details';

  @override
  String get orderReference => 'Order Reference';

  @override
  String get purchasedItems => 'Purchased Items';

  @override
  String unitsCount(int count) {
    return '$count Units';
  }

  @override
  String get salesPerson => 'Sales Person';

  @override
  String get customerInformation => 'Customer Information';

  @override
  String get primaryContact => 'Primary Contact';

  @override
  String get billingAddress => 'Billing Address';

  @override
  String get shippingAddress => 'Shipping Address';

  @override
  String get originalPrice => 'Original Price';

  @override
  String get dimensions => 'Dimensions';

  @override
  String get additionalInfo => 'Additional Info';

  @override
  String get salesOrderNumber => 'Sales Order Number';

  @override
  String get leadId => 'Lead ID';

  @override
  String get itemId => 'Item ID';

  @override
  String taxWithPercent(String percent) {
    return 'Tax ($percent%)';
  }

  @override
  String get shipping => 'Shipping';

  @override
  String get downloadPdf => 'Download PDF';

  @override
  String get editOrder => 'Edit Order';

  @override
  String get deleteOrder => 'Delete Order';

  @override
  String get confirmDeleteOrder =>
      'Delete this sales order? This cannot be undone.';

  @override
  String get approveAndConfirm => 'Approve & Confirm';

  @override
  String get orderApproved => 'Order approved and confirmed';

  @override
  String get orderAlreadyConfirmed => 'Order already confirmed';

  @override
  String get pdfDownloadStarted => 'Preparing PDF download…';

  @override
  String pdfSavedTo(String path) {
    return 'PDF saved to $path';
  }

  @override
  String get pdfDownloadFailed => 'Could not download PDF';

  @override
  String get orderUpdated => 'Order updated';

  @override
  String get sendToDelivery => 'Send to Delivery';

  @override
  String get configureItemQuantity => 'Configure Item Quantity';

  @override
  String orderedQuantityValue(String quantity, String unit) {
    return 'Ordered quantity: $quantity $unit';
  }

  @override
  String get shipmentStatus => 'Shipment Status';

  @override
  String get partiallyShipped => 'Partially Shipped';

  @override
  String get fullyShipped => 'Fully Shipped';

  @override
  String get createDelivery => 'Create Delivery';

  @override
  String get deliveryNumber => 'Delivery Number';

  @override
  String get markDelivered => 'Mark delivered';

  @override
  String get noDeliverableItems => 'No items left to deliver';

  @override
  String get orderMovedToDelivery => 'Order moved to Deliveries';

  @override
  String get orderAlreadyInDelivery => 'Delivery already exists for this order';

  @override
  String get quotationSearch => 'Quotation Search';

  @override
  String get addNewQuotation => 'Add New Quotation';

  @override
  String get selectAllUsers => 'Select All Users';

  @override
  String get searchByStatus => 'Search By Status';

  @override
  String get searchByCustomer => 'Search By Customer';

  @override
  String get startDate => 'Start Date';

  @override
  String get expiredDate => 'Expired Date';

  @override
  String get expiry => 'Expiry';

  @override
  String get date => 'Date';

  @override
  String get quotationCurrency => 'Quotation Currency';

  @override
  String get quotationStatus => 'Quotation Status';

  @override
  String get selectLead => 'Select Lead';

  @override
  String get selectUser => 'Select User';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get userLacksPaymentMethod => 'User Lacks Payment Method';

  @override
  String get saveQuotation => 'Save Quotation';

  @override
  String get editQuotation => 'Edit Quotation';

  @override
  String get deleteQuotation => 'Delete Quotation';

  @override
  String get confirmDeleteQuotation =>
      'Delete this quotation? This cannot be undone.';

  @override
  String get discard => 'Discard';

  @override
  String get quotationCreated => 'Quotation created';

  @override
  String get lead => 'Lead';

  @override
  String get quotationDetails => 'Quotation Details';

  @override
  String get reference => 'Reference';

  @override
  String get expiryDateLabel => 'Expiry Date';

  @override
  String get additionalNotes => 'Additional Notes';

  @override
  String get quotationSaved => 'Quotation saved';

  @override
  String get quotationUpdated => 'Quotation updated';

  @override
  String get quotationDeleted => 'Quotation deleted';

  @override
  String get convertToOrder => 'Convert to Order';

  @override
  String get quotationConfirmed => 'Quotation confirmed';

  @override
  String get quotationConvertedToOrder => 'Quotation converted to order';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get egyptianPound => 'Egyptian Pound (EGP)';

  @override
  String get usDollar => 'US Dollar (USD)';

  @override
  String get euro => 'Euro (EUR)';

  @override
  String get deliverySearch => 'Delivery Search';

  @override
  String get returnSearch => 'Return Search';

  @override
  String get addNewDelivery => 'Add New Delivery';

  @override
  String get addNewReturn => 'Add New Return';

  @override
  String get customer => 'Customer';

  @override
  String get deliveryOrder => 'Delivery Order';

  @override
  String get chooseDeliveryOrder => 'Please choose delivery order';

  @override
  String get description => 'Description';

  @override
  String get saveDelivery => 'Save Delivery';

  @override
  String get saveReturn => 'Save Return';

  @override
  String get deliveryCreated => 'Delivery created';

  @override
  String get returnCreated => 'Return created';

  @override
  String get selectDelivery => 'Select a delivery';

  @override
  String maxReturnable(String quantity) {
    return 'Max $quantity';
  }

  @override
  String get returnItemRequired => 'Add at least one item';

  @override
  String get quantityTooHigh => 'Quantity is above the returnable amount';

  @override
  String get confirmRemoveReturnItem => 'Remove this item from the return?';

  @override
  String get removeItem => 'Remove item';

  @override
  String get loadMore => 'Load more';

  @override
  String get deliveryDate => 'Delivery Date';

  @override
  String get returnDate => 'Return Date';

  @override
  String get orderNumber => 'Order Number';

  @override
  String get orderNumberRequired => 'Order number is required';

  @override
  String get amountRequired => 'Enter a valid amount';

  @override
  String get reason => 'Reason';

  @override
  String get reasonHint => 'Reason for return...';

  @override
  String get deliveryDetails => 'Delivery Details';

  @override
  String get returnDetails => 'Return Details';

  @override
  String get deleteReturn => 'Delete Return';

  @override
  String get confirmDeleteReturn =>
      'Delete this return? This cannot be undone.';

  @override
  String get deliverySaved => 'Delivery saved';

  @override
  String get returnSaved => 'Return saved';

  @override
  String get trackingNumber => 'Tracking Number';

  @override
  String get driverName => 'Driver Name';

  @override
  String get carrier => 'Carrier';

  @override
  String get packagesCount => 'Packages';

  @override
  String get createdOn => 'Created On';

  @override
  String get refundMethod => 'Refund Method';

  @override
  String get warehouse => 'Warehouse';

  @override
  String get approvedBy => 'Approved By';

  @override
  String get pickupAddress => 'Pickup Address';

  @override
  String get allTasks => 'All Tasks';

  @override
  String get allProjects => 'All projects';

  @override
  String get subprojects => 'Subprojects';

  @override
  String get projectDetails => 'Project details';

  @override
  String get createProject => 'Create project';

  @override
  String get editProject => 'Edit project';

  @override
  String get parentProject => 'Parent project';

  @override
  String get noParentProject => 'No parent';

  @override
  String get noneSelected => 'None';

  @override
  String get departments => 'Departments';

  @override
  String get projectCreated => 'Project created';

  @override
  String get projectUpdated => 'Project updated';

  @override
  String get projectDeleted => 'Project deleted';

  @override
  String confirmDeleteProject(String title) {
    return 'Delete \"$title\"? This cannot be undone.';
  }

  @override
  String get startStatus => 'Start status';

  @override
  String get endStatus => 'End status';

  @override
  String get projectMembers => 'Members';

  @override
  String get noSubprojects => 'No subprojects';

  @override
  String get recentTasks => 'Recent';

  @override
  String get openedTasks => 'Opened';

  @override
  String get overdueTasks => 'Overdue';

  @override
  String get kanban => 'Kanban';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get filterByStatus => 'FILTER BY STATUS';

  @override
  String get noTasks => 'No tasks';

  @override
  String get noTasksFound => 'No tasks found';

  @override
  String tasksCount(int count) {
    return '$count tasks';
  }

  @override
  String get editTask => 'Edit Task';

  @override
  String get changeStatus => 'Change Status';

  @override
  String get assignUsers => 'Assign Users';

  @override
  String get deleteTask => 'Delete Task';

  @override
  String deleteTaskConfirm(String title) {
    return 'Delete \"$title\"? This cannot be undone.';
  }

  @override
  String get taskUpdated => 'Task updated';

  @override
  String get assigneesUpdated => 'Assignees updated';

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String get searchTasks => 'Search tasks…';

  @override
  String get tasksSearch => 'Tasks Search';

  @override
  String get searchDots => 'Search...';

  @override
  String get selectStatus => 'Select Status';

  @override
  String get selectPriority => 'Select Priority';

  @override
  String get dateTimeHint => 'mm/dd/yyyy --:-- --';

  @override
  String get quickActionsTooltip => 'Quick actions';

  @override
  String get urgent => 'Urgent';

  @override
  String get taskManagement => 'Task Management';

  @override
  String get titleLabel => 'Title';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get searchCleared => 'Cleared';

  @override
  String searchQuery(String query) {
    return 'Search: $query';
  }

  @override
  String movedToStatus(String status) {
    return 'Moved to $status';
  }

  @override
  String get statusTodo => 'To Do';

  @override
  String get statusComplete => 'Complete';

  @override
  String get statusDone => 'Done';

  @override
  String subtasksLabel(int count) {
    return 'Sub-tasks: $count';
  }

  @override
  String get projectPulse => 'PROJECT PULSE';

  @override
  String get totalTasks => 'TOTAL TASKS';

  @override
  String get completed => 'COMPLETED';

  @override
  String get activeLabel => 'Active';

  @override
  String get priority => 'Priority';

  @override
  String get taskStatuses => 'TASK STATUSES';

  @override
  String get statusByUsers => 'Tasks per User by Status';

  @override
  String get tasksByStatus => 'Tasks By Status';

  @override
  String taskBreakdownFor(String name) {
    return 'Task Breakdown for $name';
  }

  @override
  String get taskBreakdown => 'TASK BREAKDOWN';

  @override
  String get priorityFocus => 'PRIORITY FOCUS';

  @override
  String get urgentPriority => 'Urgent Priority';

  @override
  String get noUrgentTasks => 'No urgent tasks';

  @override
  String duePrefix(String date) {
    return 'Due: $date';
  }

  @override
  String tasksCompletedOf(int done, int total) {
    return '$done of $total tasks completed';
  }

  @override
  String get today => 'Today';

  @override
  String actionNeeded(int count) {
    return '$count Action Needed';
  }

  @override
  String get filters => 'Filters';

  @override
  String get searchEmployeeName => 'Search employee name...';

  @override
  String get selectEmployeeName => 'Select employee name';

  @override
  String get department => 'Department';

  @override
  String get position => 'Position';

  @override
  String get contractType => 'Contract Type';

  @override
  String get showTerminatedEmployees => 'Show terminated employees';

  @override
  String get newEmployee => 'New Employee';

  @override
  String get addEmployee => 'Add Employee';

  @override
  String get chooseDepartment => 'Choose Department';

  @override
  String get choosePosition => 'Choose Position';

  @override
  String get roleDesignation => 'Role/Designation';

  @override
  String get inactive => 'Inactive';

  @override
  String get filterLogs => 'Filter Logs';

  @override
  String get selectDate => 'Select date';

  @override
  String get allDepartments => 'All Departments';

  @override
  String get fromDate => 'From Date';

  @override
  String get toDate => 'To Date';

  @override
  String get employee => 'Employee';

  @override
  String get message => 'Message';

  @override
  String get send => 'Send';

  @override
  String get subject => 'Subject';

  @override
  String get editPersonalDetails => 'Edit Personal Details';

  @override
  String get dateOfBirth => 'Date of Birth';

  @override
  String get personalDetailsSaved => 'Personal details saved';

  @override
  String get remainingBalance => 'Remaining Balance';

  @override
  String get totalLeaveTaken => 'Total Leave Taken';

  @override
  String get employmentInfo => 'Employment Info';

  @override
  String get employmentType => 'Employment Type';

  @override
  String get probationStatus => 'Probation Status';

  @override
  String get reportingManager => 'Reporting Manager';

  @override
  String get documents => 'Documents';

  @override
  String get uploadNew => 'Upload New';

  @override
  String get exportCv => 'Export CV';

  @override
  String get joinDate => 'Join Date';

  @override
  String get location => 'Location';

  @override
  String get roleHistory => 'Role History';

  @override
  String get period => 'Period';

  @override
  String get type => 'Type';

  @override
  String get reviewDetails => 'REVIEW DETAILS';

  @override
  String get viewReceipt => 'VIEW RECEIPT';

  @override
  String get archive => 'ARCHIVE';

  @override
  String get rejected => 'Rejected';

  @override
  String get hrRequestsTitle => 'HR Requests';

  @override
  String get hrRequestCategoryLeave => 'Leave';

  @override
  String get hrRequestCategoryGeneral => 'General';

  @override
  String get searchRequests => 'Search Requests';

  @override
  String get searchRequestsHint => 'Name, type, or code…';

  @override
  String get newRequest => 'New Request';

  @override
  String get employeeName => 'Employee name';

  @override
  String get requestType => 'Request type';

  @override
  String get submitRequest => 'Submit Request';

  @override
  String get requestSubmitted => 'Request submitted';

  @override
  String get noRequestsFound => 'No requests found';

  @override
  String get openMail => 'Open mail';

  @override
  String get openCall => 'Open call';

  @override
  String get archived => 'Archived';

  @override
  String get kpiDetails => 'KPI Details';

  @override
  String get metricBreakdown => 'Metric Breakdown';

  @override
  String get viewAll => 'View All';

  @override
  String get noKpisFound => 'No KPIs found';

  @override
  String get searchAndFilter => 'Search & Filter';

  @override
  String get searchByDateOrStatus => 'Search by date or status...';

  @override
  String get allStatuses => 'All Statuses';

  @override
  String get pendingManager => 'Pending Manager';

  @override
  String get pendingEmployee => 'Pending Employee';

  @override
  String get confirmed => 'Confirmed';

  @override
  String get weight => 'Weight';

  @override
  String get minLabel => 'Min';

  @override
  String get readOnly => 'Read only';

  @override
  String get employeeScore => 'Employee score';

  @override
  String get employeeScorePercent => 'Employee score %';

  @override
  String get employeeComment => 'Employee comment';

  @override
  String get managerScore => 'Manager score';

  @override
  String get managerScorePercent => 'Manager score %';

  @override
  String get managerComment => 'Manager comment';

  @override
  String get viewAction => 'View';

  @override
  String get latestKpiEditableHint =>
      'Only the latest KPI can be edited and confirmed.';

  @override
  String get summary => 'Summary';

  @override
  String get newestFirst => 'Newest First';

  @override
  String get oldestFirst => 'Oldest First';

  @override
  String get addNewKpi => 'Add New KPI';

  @override
  String get targetType => 'Target Type';

  @override
  String get targetValue => 'Target Value';

  @override
  String get enterValue => 'Enter value';

  @override
  String get enterKpiDescription => 'Enter KPI description...';

  @override
  String get saveKpi => 'Save KPI';

  @override
  String get overallGoal => 'OVERALL GOAL';

  @override
  String get targetScore => 'TARGET SCORE';

  @override
  String get currentScore => 'CURRENT SCORE';

  @override
  String get totalVolume => 'Total Volume';

  @override
  String get reviewer => 'Reviewer';

  @override
  String get yesterday => 'YESTERDAY';

  @override
  String get pendingReview => 'Pending Review';

  @override
  String get sortBy => 'Sort By';

  @override
  String get applyFilters => 'Apply Filters';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get taskDetails => 'Task Details';

  @override
  String get chooseTaskPriority => 'Choose Task Priority';

  @override
  String get changesSaved => 'Changes saved';

  @override
  String get editRequest => 'Edit request';

  @override
  String get cancelRequestConfirm => 'Cancel this pending request?';

  @override
  String get requestCancelled => 'Request cancelled';

  @override
  String get approveRequest => 'Approve';

  @override
  String get rejectRequest => 'Reject';

  @override
  String get selectRejectReason => 'Select reject reason';

  @override
  String get requestApproved => 'Request approved';

  @override
  String get requestRejected => 'Request rejected';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get commentSubmitted => 'Comment submitted';

  @override
  String get taskCreatedLogSuffix => 'created this task';

  @override
  String get taskStatusUpdatedTo => 'updated status to';

  @override
  String get low => 'Low';

  @override
  String get medium => 'Medium';

  @override
  String get high => 'High';

  @override
  String get required => 'Required';

  @override
  String get dueDate => 'Due Date';

  @override
  String get endDate => 'End Date';

  @override
  String get submit => 'Submit';

  @override
  String get attachments => 'Attachments';

  @override
  String get downloadAttachment => 'Download';

  @override
  String get attachmentDownloaded => 'Attachment downloaded';

  @override
  String get viewImage => 'View image';

  @override
  String get imageLoadFailed => 'Could not load image';

  @override
  String get manager => 'Manager';

  @override
  String get kpi => 'KPI';

  @override
  String get days => 'Days';

  @override
  String get annual => 'Annual';

  @override
  String get sick => 'Sick';

  @override
  String get unpaid => 'Unpaid';

  @override
  String get trackTime => 'Track Time';

  @override
  String get trackingPrefix => 'Tracking';

  @override
  String get timeEstimate => 'Time Estimate';

  @override
  String get assignedTo => 'Assigned To';

  @override
  String usersAssigned(int count) {
    return '$count Users assigned';
  }

  @override
  String get image => 'Image';

  @override
  String get noFileChosen => 'No file chosen';

  @override
  String get chooseFile => 'Choose File';

  @override
  String get taskStatus => 'Task Statuses';

  @override
  String get taskPriority => 'Task Priority';

  @override
  String get mainTasksOnly => 'Main tasks only';

  @override
  String get addDescription => 'Add a description...';

  @override
  String get noSubtasks => 'No subtasks';

  @override
  String get comments => 'Comments';

  @override
  String get noComments => 'No comments';

  @override
  String get reply => 'Reply';

  @override
  String get addReply => 'Add Reply';

  @override
  String get editReply => 'Edit Reply';

  @override
  String get replyHint => 'Write your reply...';

  @override
  String get postReply => 'Post Reply';

  @override
  String viewReplies(int count) {
    return 'View replies ($count)';
  }

  @override
  String get historyAndActivity => 'History & Activity';

  @override
  String get kpiUpdatedWeight => 'updated weight';

  @override
  String get kpiUpdatedTarget => 'updated target';

  @override
  String get kpiLoggedScore => 'logged a score update';

  @override
  String kpiActivityCount(int count) {
    return '$count activities';
  }

  @override
  String get addedAComment => ' added a comment';

  @override
  String get kpiStatusChangedTo => 'KPI status changed to ';

  @override
  String get updatedStatusTo => ' updated status to ';

  @override
  String get openRequests => 'open requests';

  @override
  String atRiskCount(int count) {
    return '$count at risk';
  }

  @override
  String projectOverviewDetail(int active, int hold, int done) {
    return 'Active: $active  ·  On hold: $hold  ·  Done: $done';
  }

  @override
  String payrollSummaryDetail(String paid, String pending) {
    return 'Paid: $paid  ·  Pending: $pending';
  }

  @override
  String leaveRequestsDetail(int pending, int approved) {
    return 'Pending: $pending  ·  Approved this month: $approved';
  }

  @override
  String messageTo(String email) {
    return 'Message to $email';
  }

  @override
  String messageSentTo(String email) {
    return 'Message sent to $email';
  }

  @override
  String get couldNotReadImage => 'Could not read image';

  @override
  String get profilePhotoUpdated => 'Profile photo updated';

  @override
  String daysRemainingAnnual(int days) {
    return '$days days remaining of annual leave entitlement.';
  }

  @override
  String daysTakenThisYear(int days) {
    return '$days days taken this year across approved requests.';
  }

  @override
  String daysCount(int count) {
    return '$count Days';
  }

  @override
  String get filePicker => 'File picker';

  @override
  String get selfRating => 'Self-Rating';

  @override
  String get select => 'Select';

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stop';

  @override
  String get emptyHint => 'Empty';

  @override
  String get cvExported => 'CV exported';

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String joinedPrefix(String date) {
    return 'Joined: $date';
  }

  @override
  String addressPrefix(String value) {
    return 'Address: $value';
  }

  @override
  String departmentPrefix(String value) {
    return 'Department: $value';
  }

  @override
  String locationPrefix(String value) {
    return 'Location: $value';
  }

  @override
  String statusPrefix(String value) {
    return 'Status: $value';
  }

  @override
  String get newOpportunity => 'New Opportunity';

  @override
  String get total => 'Total';

  @override
  String get subtasks => 'Subtasks';

  @override
  String get review => 'Review';

  @override
  String get blocked => 'Blocked';

  @override
  String get activityLogs => 'ACTIVITY LOGS';

  @override
  String copiedItem(String name) {
    return 'Copied $name';
  }

  @override
  String downloadFailed(String error) {
    return 'Download failed: $error';
  }

  @override
  String get createNewTask => 'Create New Task';

  @override
  String get createTask => 'Create Task';

  @override
  String get categoryPath => 'Category / Path';

  @override
  String get titleExampleHint => 'e.g., UI Implementation';

  @override
  String get categoryPathHint => 'e.g., test sub 1 > task s 1';

  @override
  String get selectAssignees => 'Select assignees';

  @override
  String get taskDuplicated => 'Task duplicated';

  @override
  String get active => 'Active';

  @override
  String get nationalId => 'National ID';

  @override
  String get jobTitle => 'Job Title';

  @override
  String get hiringDate => 'Hiring Date';

  @override
  String get startingDate => 'Starting Date';

  @override
  String get contractExpiryDate => 'Contract Expiry Date';

  @override
  String get annualVacationDays => 'Annual Vacation Days';

  @override
  String get remainingVacationDays => 'Remaining Vacation Days';

  @override
  String get sickLeaveDaysTaken => 'Sick Leave Days Taken';

  @override
  String get accountNumber => 'Account Number';

  @override
  String get bankName => 'Bank Name';

  @override
  String get sociallyInsured => 'Socially Insured';

  @override
  String get applyTaxes => 'Apply Taxes';

  @override
  String get terminated => 'Terminated';

  @override
  String get employmentDetails => 'Employment';

  @override
  String get salaryDetails => 'Salary';

  @override
  String get leaveDetails => 'Leave';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get changePassword => 'Change Password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get profileUpdated => 'Profile updated';

  @override
  String archiveTaskConfirm(String title) {
    return 'Archive \"$title\"?';
  }

  @override
  String get totalPending => 'Total Pending';

  @override
  String get totalPendingDetail => 'All requests waiting for any approval';

  @override
  String get waitingManagerApproval => 'Waiting for manager approval';

  @override
  String get waitingHrApproval => 'Waiting for HR approval';

  @override
  String get annualLeave => 'Annual Leave';

  @override
  String get generalDepartment => 'General';

  @override
  String get daysRequested => 'Days requested';

  @override
  String daysRequestedCount(int count) {
    return '$count days requested';
  }

  @override
  String get hrDashboardTotalEmployees => 'TOTAL EMPLOYEES';

  @override
  String get hrDashboardTotalPayroll => 'TOTAL PAYROLL';

  @override
  String get hrDashboardPayrolledByDept => 'Payrolled by Department';

  @override
  String get hrDashboardAnnualizedSalary => 'Annualized Salary Breakdown';

  @override
  String get hrDashboardAttendancePerDept =>
      'Employees Attendance Per Department';

  @override
  String get hrDashboardMonthlyTracking => 'Monthly Tracking Analysis';

  @override
  String get hrDashboardListView => 'List view';

  @override
  String get hrDashboardPieChart => 'Pie chart';

  @override
  String get hrDashboardLeaveRequests => 'Leave Requests';

  @override
  String get hrDashboardLeavePendingRecent => 'Pending & recent leave activity';

  @override
  String get hrDashboardPayslipsAnalysis => 'Employee PaySlips Analysis';

  @override
  String get hrDashboardSelectPayroll => 'Select PayRoll';

  @override
  String get hrDashboardSelectDepartment => 'Select Department';

  @override
  String get hrDashboardLegendAttendance => '(Attendance)';

  @override
  String get hrDashboardLegendAbsence => '(Absence)';

  @override
  String get hrDashboardLegendRequired => '(Required)';

  @override
  String get hrDashboardNoPayrollData => 'No payroll data';

  @override
  String get hrDashboardNoLeaveRequests => 'No leave requests';

  @override
  String get hrDashboardNoPayslipData => 'No payslip data';

  @override
  String get hrDashboardNoDistributionData => 'No distribution data';
}
