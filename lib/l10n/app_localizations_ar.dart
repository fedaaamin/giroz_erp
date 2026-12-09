// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'جيروز ERP';

  @override
  String get home => 'الرئيسية';

  @override
  String get sales => 'المبيعات';

  @override
  String get hr => 'الموارد البشرية';

  @override
  String get taskManager => 'إدارة المهام';

  @override
  String get crm => 'إدارة العملاء';

  @override
  String get tracker => 'المتتبع';

  @override
  String get trackerMap => 'خريطة الفريق';

  @override
  String get trackerKpis => 'مؤشرات الأداء';

  @override
  String get trackerTasks => 'المهام';

  @override
  String get trackerApprovals => 'الموافقات';

  @override
  String get trackerHome => 'الرئيسية';

  @override
  String get trackerRoute => 'المسار';

  @override
  String get trackerStock => 'المخزون';

  @override
  String get trackerInvoices => 'الفواتير';

  @override
  String get trackerMore => 'المزيد';

  @override
  String get trackerProfile => 'الملف';

  @override
  String get settings => 'الإعدادات';

  @override
  String get theme => 'المظهر';

  @override
  String get language => 'اللغة';

  @override
  String get lightMode => 'فاتح';

  @override
  String get darkMode => 'داكن';

  @override
  String get systemMode => 'النظام';

  @override
  String get english => 'الإنجليزية';

  @override
  String get arabic => 'العربية';

  @override
  String get search => 'بحث';

  @override
  String get filter => 'تصفية';

  @override
  String get all => 'الكل';

  @override
  String get add => 'إضافة';

  @override
  String get update => 'تحديث';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get receive => 'استلام';

  @override
  String get returnedQuantity => 'الكمية المرتجعة';

  @override
  String get deliveredQuantity => 'الكمية المسلمة';

  @override
  String get issueNote => 'ملاحظة المشكلة';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get errorGeneric => 'حدث خطأ ما';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get placeholderReady => 'شاشة مؤقتة — جاهزة للتصميم';

  @override
  String get quotations => 'عروض الأسعار';

  @override
  String get orders => 'الطلبات';

  @override
  String get deliveries => 'التسليمات';

  @override
  String get returns => 'المرتجعات';

  @override
  String get employees => 'الموظفون';

  @override
  String get attendance => 'الحضور';

  @override
  String attendanceMonthHistory(int count) {
    return '$count سجلات هذا الشهر';
  }

  @override
  String get noAttendanceThisMonth => 'لا توجد سجلات حضور لهذا الشهر';

  @override
  String get attendanceMonthTitle => 'حضور الشهر';

  @override
  String attendanceMonthSummary(int completed, int total) {
    return '$completed من $total أيام مكتملة الخروج';
  }

  @override
  String get presentLabel => 'حاضر';

  @override
  String get lateLabel => 'متأخر';

  @override
  String get entryTime => 'دخول';

  @override
  String get exitTime => 'خروج';

  @override
  String get durationLabel => 'المدة';

  @override
  String get daysShort => 'أيام';

  @override
  String get leaveRequests => 'الطلبات ';

  @override
  String get payroll => 'الرواتب';

  @override
  String get latest => 'الأحدث';

  @override
  String get confirmSelected => 'تأكيد المحدد';

  @override
  String get editable => 'قابل للتعديل';

  @override
  String get cycleType => 'نوع الدورة';

  @override
  String get totalGrossSalary => 'إجمالي الراتب الإجمالي';

  @override
  String get totalTaxes => 'إجمالي الضرائب';

  @override
  String get totalBonuses => 'إجمالي المكافآت';

  @override
  String get totalDeduction => 'إجمالي الخصومات';

  @override
  String get totalNetSalary => 'إجمالي صافي الراتب';

  @override
  String get benefit => 'بدل';

  @override
  String get totalLoans => 'إجمالي القروض';

  @override
  String get paidLoans => 'القروض المدفوعة';

  @override
  String get unpaidLoans => 'القروض غير المدفوعة';

  @override
  String get paymentStatus => 'حالة الدفع';

  @override
  String get selectAll => 'تحديد الكل';

  @override
  String get latestEditableHint => 'يمكن تعديل وتأكيد أحدث راتب فقط.';

  @override
  String get searchPayroll => 'بحث في الرواتب بالاسم أو التاريخ';

  @override
  String get noPayrollFound => 'لا توجد فترات رواتب';

  @override
  String get noSearchResults => 'لا توجد نتائج مطابقة للبحث';

  @override
  String get tasks => 'المهام';

  @override
  String get projects => 'المشاريع';

  @override
  String get assignments => 'التعيينات';

  @override
  String get leads => 'العملاء المحتملون';

  @override
  String get customers => 'العملاء';

  @override
  String get opportunities => 'الفرص';

  @override
  String get status => 'الحالة';

  @override
  String get draft => 'مسودة';

  @override
  String get pending => 'قيد الانتظار';

  @override
  String get approved => 'موافق عليه';

  @override
  String get cancelled => 'ملغى';

  @override
  String get open => 'مفتوح';

  @override
  String get inProgress => 'قيد التنفيذ';

  @override
  String get closed => 'مغلق';

  @override
  String get won => 'مربوح';

  @override
  String get lost => 'خاسر';

  @override
  String get dashboardWelcome => 'مرحباً بك في جيروز ERP';

  @override
  String get dashboardSubtitle =>
      'اختر وحدة للبدء. الشاشات مؤقتة بانتظار تصاميمك.';

  @override
  String itemsCount(int count) {
    return '$count عنصر';
  }

  @override
  String get erpBrand => 'ERP';

  @override
  String get welcomeBack => 'مرحباً بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول لإدارة مؤسستك بكفاءة';

  @override
  String get emailOrUsername => 'البريد الإلكتروني أو اسم المستخدم';

  @override
  String get emailOrUsernameHint => 'Nexus@enterprise.com';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordHint => '••••••••';

  @override
  String get companyId => 'أسم الشركة';

  @override
  String get companyIdHint => 'أدخل أسم الشركة';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get forgotPasswordComingSoon => 'استعادة كلمة المرور قريباً';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get rememberMe => 'تذكرني';

  @override
  String get authFieldsRequired => 'جميع الحقول مطلوبة';

  @override
  String get authInvalidCredentials =>
      'البريد أو كلمة المرور أو رقم الشركة غير صحيح';

  @override
  String get authNetworkError =>
      'تعذر الاتصال بخادم الموارد البشرية. تحقق من الإنترنت وحاول مرة أخرى.';

  @override
  String get loginDemoAccountsHint =>
      'دخول الـ API بحساب HR الحقيقي.\nتجريبي مدير: manager@giroz.com / 123456\nتجريبي موظف: employee@giroz.com / 123456';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get employeePortal => 'بوابة الموظف';

  @override
  String get employeeRequests => 'الطلبات';

  @override
  String get employeeHomeTasksHint => 'عرض وتحديث مهامك';

  @override
  String get employeeHomeAttendanceHint => 'سجل الحضور الخاص بك';

  @override
  String get employeeHomeRequestsHint => 'تقديم ومتابعة طلبات الموارد البشرية';

  @override
  String get employeeHomeProfileHint => 'إعدادات الحساب والأمان';

  @override
  String get hrCheckIn => 'تسجيل حضور';

  @override
  String get hrCheckOut => 'تسجيل انصراف';

  @override
  String get hrForceCheckOut => 'إجبار الانصراف (إعادة تعيين)';

  @override
  String get hrCheckedIn => 'تم الحضور';

  @override
  String get hrCheckedOut => 'تم الانصراف';

  @override
  String get hrCheckInHint =>
      'البصمة أو Face ID والموقع مطلوبة لتسجيل الحضور/الانصراف';

  @override
  String get hrSummary => 'الملخص';

  @override
  String get hrWorkHours => 'ساعات العمل';

  @override
  String get hrVacationBalance => 'رصيد الإجازات';

  @override
  String get hrPendingRequests => 'طلبات معلقة';

  @override
  String get hrApproved => 'معتمد';

  @override
  String get hrUnitDays => 'أيام';

  @override
  String get hrUnitHours => 'ساعات';

  @override
  String get hrUnitDaysLeft => 'أيام متبقية';

  @override
  String get hrEnableLocation => 'فعّل الموقع';

  @override
  String get hrBiometricReasonCheckIn =>
      'تحقق بالبصمة أو Face ID لتسجيل الحضور';

  @override
  String get hrBiometricReasonCheckOut =>
      'تحقق بالبصمة أو Face ID لتسجيل الانصراف';

  @override
  String get hrBiometricRequired =>
      'البصمة أو Face ID مطلوبة لتسجيل الحضور/الانصراف';

  @override
  String get hrBiometricUnavailable => 'فعّل البصمة أو Face ID على هذا الجهاز';

  @override
  String get hrBiometricCanceled => 'تم إلغاء التحقق البيومتري';

  @override
  String get hrKpi => 'مؤشرات الأداء';

  @override
  String get myKpis => 'مؤشراتي';

  @override
  String get teamKpis => 'مؤشرات الفريق';

  @override
  String get cycles => 'دورات';

  @override
  String kpiCycleCount(int count) {
    return '$count دورات';
  }

  @override
  String get notAvailable => '—';

  @override
  String get hrMore => 'المزيد';

  @override
  String get payslips => 'قسائم الرواتب';

  @override
  String get payslipDetails => 'تفاصيل القسيمة';

  @override
  String get payslipHistory => 'سجل القسائم';

  @override
  String get noPayslipsFound => 'لا توجد قسائم رواتب';

  @override
  String get yearlySummary => 'ملخص سنوي';

  @override
  String get netSalary => 'صافي الراتب';

  @override
  String get grossSalary => 'الراتب الإجمالي';

  @override
  String get basicSalary => 'الراتب الأساسي';

  @override
  String get taxes => 'الضرائب';

  @override
  String get insurance => 'التأمين';

  @override
  String get loanRepayments => 'سداد القروض';

  @override
  String get loanDeduction => 'خصم القرض';

  @override
  String get remainingLoan => 'القرض المتبقي';

  @override
  String get totalDeductions => 'إجمالي الخصومات';

  @override
  String get bonus => 'مكافأة';

  @override
  String get bonuses => 'المكافآت';

  @override
  String get totalBonus => 'إجمالي المكافآت';

  @override
  String get otherEarnings => 'مستحقات أخرى';

  @override
  String get overtimePay => 'أجر الإضافي';

  @override
  String get currency => 'العملة';

  @override
  String get notes => 'ملاحظات';

  @override
  String get earnings => 'المستحقات';

  @override
  String get deductions => 'الخصومات';

  @override
  String get attendanceSummary => 'ملخص الحضور';

  @override
  String get salaryBreakdown => 'تفصيل الراتب';

  @override
  String get workingDays => 'أيام العمل';

  @override
  String get presentDays => 'أيام الحضور';

  @override
  String get absentDays => 'أيام الغياب';

  @override
  String get overtimeHours => 'ساعات إضافية';

  @override
  String get myAttendance => 'حضوري';

  @override
  String get requestDetails => 'تفاصيل الطلب';

  @override
  String get loanAmount => 'مبلغ القرض';

  @override
  String get monthlyRepayment => 'القسط الشهري';

  @override
  String get requestedTime => 'الوقت المطلوب';

  @override
  String get minutes => 'دقائق';

  @override
  String get updated => 'آخر تحديث';

  @override
  String get approvingManager => 'المدير المعتمد';

  @override
  String get approvingHr => 'الموارد البشرية المعتمدة';

  @override
  String get rejectionReason => 'سبب الرفض';

  @override
  String get rejectedBy => 'رفض بواسطة';

  @override
  String get request => 'طلب';

  @override
  String get activity => 'النشاط';

  @override
  String get myRequestsTitle => 'طلباتي';

  @override
  String get details => 'التفاصيل';

  @override
  String get showAll => 'عرض الكل';

  @override
  String get searchByRequestTypeOrId => 'بحث بنوع الطلب أو الرقم';

  @override
  String showingRequestsCount(int count) {
    return 'عرض $count طلبات';
  }

  @override
  String get dashboard => 'لوحة التحكم';

  @override
  String hiUser(String name) {
    return 'مرحباً، $name';
  }

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get mainModules => 'الوحدات الرئيسية';

  @override
  String get modulesEmpty => 'لا توجد وحدات هنا';

  @override
  String get favoriteDashboard => 'لوحة التحكم المفضلة';

  @override
  String get newLead => 'عميل محتمل جديد';

  @override
  String get newLeadSubtitle => 'إضافة عميل محتمل لإدارة العملاء.';

  @override
  String get newTask => 'مهمة جديدة';

  @override
  String get newTaskSubtitle => 'جدولة متابعة.';

  @override
  String get taskAction => 'مهمة';

  @override
  String get attendanceAction => 'الحضور';

  @override
  String get payrollAction => 'الرواتب';

  @override
  String get payrollSubtitle => 'إدارة المدفوعات.';

  @override
  String get generateReport => 'إنشاء تقرير';

  @override
  String get generateReportSubtitle => 'إنشاء تحليل PDF.';

  @override
  String get more => 'المزيد';

  @override
  String get totalSales => 'إجمالي المبيعات';

  @override
  String get revenueWinRatio => 'نسبة نجاح الإيرادات';

  @override
  String get efficiencyOptimized => 'كفاءة محسّنة';

  @override
  String get firstWeek => 'الأسبوع الأول';

  @override
  String get current => 'الحالي';

  @override
  String get salesAnalytics => 'تحليلات المبيعات';

  @override
  String get hrOverview => 'نظرة عامة على الموارد البشرية';

  @override
  String get crmManagement => 'إدارة العملاء';

  @override
  String get inventoryFlow => 'تدفق المخزون';

  @override
  String get appMode => 'وضع التطبيق';

  @override
  String get profileAndSecurity => 'الملف والأمان';

  @override
  String get personalDetails => 'البيانات الشخصية';

  @override
  String get security => 'الأمان';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get phone => 'الهاتف';

  @override
  String get residentialAddress => 'عنوان السكن';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get change => 'تغيير';

  @override
  String get twoFactorAuth => 'المصادقة الثنائية';

  @override
  String get twoFactorEnabled => 'مفعّلة عبر Authenticator';

  @override
  String get twoFactorDisabled => 'غير مفعّلة';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get logoutConfirmMessage => 'هل أنت متأكد أنك تريد تسجيل الخروج؟';

  @override
  String get edit => 'تعديل';

  @override
  String get administrator => 'مسؤول';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get activeEmployees => 'الموظفون النشطون';

  @override
  String get attendanceOverview => 'نظرة عامة على الحضور';

  @override
  String get leaveRequestsCount => 'طلبات الإجازة';

  @override
  String get leadsPipeline => 'مسار العملاء المحتملين';

  @override
  String get conversionRate => 'معدل التحويل';

  @override
  String get stockFlow => 'تدفق المخزون';

  @override
  String get lowStockAlerts => 'تنبيهات انخفاض المخزون';

  @override
  String get presentRate => 'نسبة الحضور';

  @override
  String get exitConfirmTitle => 'خروج';

  @override
  String get exitConfirmMessage => 'هل أنت متأكد من الخروج؟';

  @override
  String get crmKpiTargeted => 'مستهدف';

  @override
  String get crmKpiClosed => 'مغلق';

  @override
  String get crmKpiPipeline => 'خط الأنابيب';

  @override
  String get crmKpiRate => 'معدل الإغلاق';

  @override
  String get crmTrendStable => 'مستقر';

  @override
  String get crmSalesStages => 'مراحل المبيعات';

  @override
  String get crmSuccessRate => 'معدل النجاح';

  @override
  String get crmCampaignPerformance => 'أداء الحملات';

  @override
  String get crmCampaignBreakdown => 'تفصيل وصول القنوات';

  @override
  String get crmRevenueWinRatio => 'نسبة ربح الإيرادات';

  @override
  String get crmDealsWon => 'صفقات رابحة';

  @override
  String get crmDealsLost => 'صفقات خاسرة';

  @override
  String get crmNavDeletedLeads => 'العملاء المحذوفون';

  @override
  String get crmNavTickets => 'التذاكر';

  @override
  String get crmNavFeedback => 'الملاحظات';

  @override
  String get crmKpiOverview => 'نظرة عامة على المؤشرات';

  @override
  String get crmAllLeads => 'كل العملاء المحتملين';

  @override
  String get crmShowingAllStages => 'العرض: كل المراحل';

  @override
  String crmShowingStage(String stage) {
    return 'العرض: $stage';
  }

  @override
  String get crmMoveBlockedTitle => 'إجراء مقيد';

  @override
  String get crmMoveBlockedBody =>
      'يمكن نقل العملاء المحتملين للأمام فقط في المسار. الرجوع غير مسموح.';

  @override
  String get crmAcknowledge => 'موافق';

  @override
  String get crmQuotationDetailsTitle => 'تفاصيل عرض السعر';

  @override
  String crmCreateQuotationTitle(String leadName) {
    return 'إنشاء عرض سعر جديد لـ $leadName؟';
  }

  @override
  String get crmCreateQuotationBody =>
      'سيتم نقل العميل المحتمل إلى مرحلة عرض السعر وفتح نموذج عرض السعر.';

  @override
  String get crmMustCreateQuotationTitle => 'عرض السعر مطلوب';

  @override
  String get crmMustCreateQuotationBody =>
      'لم يتم إنشاء عرض سعر لهذا العميل المحتمل بعد. أنشئ عرض السعر أولاً وانقل الليد إلى مرحلة عرض السعر قبل تخطيها إلى مرحلة لاحقة.';

  @override
  String get crmCreateQuotation => 'إنشاء عرض سعر';

  @override
  String get crmQuotationLinked => 'تم حفظ عرض السعر وربطه بالعميل المحتمل';

  @override
  String get crmQuotationNumber => 'رقم عرض السعر';

  @override
  String get crmQuotationFreezeTitle => 'فحص إنهاء عرض السعر';

  @override
  String get crmQuotationFreezeBody =>
      'الانتقال بعد مرحلة عرض السعر سيجمد مبلغ العرض. هل تريد المتابعة؟';

  @override
  String get crmConfirmProceed => 'تأكيد ومتابعة';

  @override
  String get crmMoveToNegotiateTitle => 'الانتقال إلى التفاوض؟';

  @override
  String crmMoveToNegotiateBody(String leadName) {
    return 'هل أنت متأكد أنك تريد نقل $leadName إلى مرحلة التفاوض؟';
  }

  @override
  String get crmMovedToNegotiate => 'تم نقل العميل المحتمل إلى مرحلة التفاوض';

  @override
  String get crmCreateSalesOrderTitle => 'إنشاء أمر بيع؟';

  @override
  String crmCreateSalesOrderBody(String customerName) {
    return 'نقل هذا العميل المحتمل إلى إغلاق رابح سينشئ أمر بيع جديدًا تلقائيًا للعميل $customerName. هل تريد المتابعة؟';
  }

  @override
  String get crmCreateAndConfirm => 'إنشاء وتأكيد';

  @override
  String crmClosedWonSalesOrderCreated(String orderNumber) {
    return 'تم تحديث العميل المحتمل إلى إغلاق رابح وتم إنشاء أمر البيع $orderNumber بنجاح!';
  }

  @override
  String get crmSkipStagesTitle => 'تخطي مراحل؟';

  @override
  String get crmSkipStagesBody =>
      'أنت تتخطى مراحل وسيطة (عرض السعر / مراحل الإجراء). هل أنت متأكد من التسريع؟';

  @override
  String get crmClosedWonTitle => 'إغلاق كفوز';

  @override
  String get crmFinalDealValue => 'قيمة الصفقة النهائية';

  @override
  String get crmCloseDate => 'تاريخ الإغلاق';

  @override
  String get crmFeedbackNotes => 'ملاحظات (اختياري)';

  @override
  String get crmMarkWon => 'تعيين كفوز';

  @override
  String get crmClosedLostTitle => 'سبب الخسارة';

  @override
  String get crmClosedLostBody =>
      'اختر سبباً إلزامياً قبل إغلاق هذه الفرصة كخسارة.';

  @override
  String get crmMarkLost => 'تعيين كخسارة';

  @override
  String get crmAdvancedSearch => 'بحث متقدم';

  @override
  String get crmSearchLabel => 'بحث';

  @override
  String get crmSearchHint => 'بحث';

  @override
  String get crmSalesPersons => 'مسؤولو المبيعات';

  @override
  String get crmSelectSalesPerson => 'يرجى الاختيار...';

  @override
  String get crmCustomer => 'العميل';

  @override
  String get crmSelectCustomer => 'يرجى الاختيار...';

  @override
  String get crmSource => 'المصدر';

  @override
  String get crmSelectSource => 'يرجى الاختيار...';

  @override
  String get crmSourceCampaign => 'حملة';

  @override
  String get crmSourceOutside => 'خارجي';

  @override
  String get crmSourceOther => 'أخرى';

  @override
  String get crmCampaignChannel => 'قناة الحملة';

  @override
  String get crmFromDate => 'من';

  @override
  String get crmFromDateHint => 'من تاريخ';

  @override
  String get crmToDate => 'إلى';

  @override
  String get crmToDateHint => 'إلى تاريخ';

  @override
  String get crmFromText => 'من نص';

  @override
  String get crmFromTextHint => 'من نص';

  @override
  String get crmChannelsOutCampaign => 'قنوات الحملة';

  @override
  String get crmSelectChannel => 'اختر القناة';

  @override
  String get crmApplyFilters => 'تطبيق الفلاتر';

  @override
  String get crmResetFilters => 'إعادة تعيين';

  @override
  String get crmAddNewLead => 'إضافة عميل محتمل';

  @override
  String get crmNewLeadBreadcrumb => 'CRM / إدخال عميل جديد';

  @override
  String get crmPrimaryDetails => 'البيانات الأساسية';

  @override
  String get crmContactChannels => 'قنوات التواصل';

  @override
  String get crmSalesData => 'بيانات المبيعات';

  @override
  String get crmAdditionalNotes => 'ملاحظات إضافية';

  @override
  String get crmLeadName => 'اسم العميل المحتمل';

  @override
  String get crmLeadNameHint => 'مثال: أحمد منصور';

  @override
  String get crmCompanyName => 'اسم الشركة';

  @override
  String get crmCompanyNameHint => 'مثال: Nexus Solutions';

  @override
  String get crmEmailAddress => 'البريد الإلكتروني';

  @override
  String get crmEmailHint => 'ahmed.m@company.com';

  @override
  String get crmPhoneNumber => 'رقم الهاتف';

  @override
  String get crmPhoneHint => '+20 1XX XXX XXXX';

  @override
  String get crmLeadStatus => 'حالة العميل';

  @override
  String get crmTargetedAmount => 'المبلغ المستهدف';

  @override
  String get crmEstimatedValue => 'القيمة التقديرية';

  @override
  String get crmAssignedSalesperson => 'مسؤول المبيعات';

  @override
  String get crmNotesHint =>
      'أدخل تفاصيل مهمة عن متطلبات العميل أو ملخص الاجتماعات أو تعليمات خاصة...';

  @override
  String get crmSaveLead => 'حفظ العميل';

  @override
  String get crmFieldRequired => 'هذا الحقل مطلوب';

  @override
  String get crmInvalidEmail => 'أدخل بريداً إلكترونياً صالحاً';

  @override
  String get crmLeadCreated => 'تم حفظ العميل المحتمل';

  @override
  String get crmClientLabel => 'العميل';

  @override
  String get crmLeadIdLabel => 'معرف العميل';

  @override
  String get crmAmount => 'المبلغ';

  @override
  String get crmAmountClosed => 'المبلغ المغلق';

  @override
  String get crmAmountLost => 'مبلغ الخسارة';

  @override
  String get crmVendor => 'المورد';

  @override
  String get crmVendorPhone => 'هاتف المورد';

  @override
  String get crmSalesOrders => 'أوامر البيع';

  @override
  String get crmAssignedAdmin => 'المسؤول المعين';

  @override
  String get crmQuotationNo => 'رقم عرض السعر';

  @override
  String get crmTabOverview => 'نظرة عامة';

  @override
  String get crmTabTimeline => 'الجدول الزمني';

  @override
  String get crmTabNotes => 'ملاحظات';

  @override
  String get crmTabFiles => 'ملفات';

  @override
  String get crmContactInformation => 'معلومات الاتصال';

  @override
  String get crmPrimaryMobile => 'الجوال الرئيسي';

  @override
  String get crmBusinessAddress => 'عنوان العمل';

  @override
  String get crmProductInterest => 'اهتمام المنتج';

  @override
  String get crmPrimaryCategory => 'الفئة الرئيسية';

  @override
  String get crmEstimatedUsers => 'المستخدمون التقديري';

  @override
  String get crmDecisionStage => 'مرحلة القرار';

  @override
  String get crmPrivateNotes => 'ملاحظات خاصة';

  @override
  String get crmAddNote => 'إضافة ملاحظة';

  @override
  String get crmNoNotesYet => 'لا توجد ملاحظات داخلية لهذا العميل بعد.';

  @override
  String get crmNoPhone => 'لا يوجد رقم هاتف لهذا العميل';

  @override
  String get crmCalling => 'جارٍ الاتصال';

  @override
  String get crmEditLead => 'تعديل العميل المحتمل';

  @override
  String get crmAddComment => 'إضافة تعليق';

  @override
  String get crmCommentHint => 'اكتب تعليقك...';

  @override
  String get crmPostComment => 'نشر التعليق';

  @override
  String get crmCommentAdded => 'تمت إضافة التعليق';

  @override
  String get crmDeleteNoteTitle => 'حذف الملاحظة؟';

  @override
  String crmDeleteNoteBody(String preview) {
    return 'إزالة هذه الملاحظة من العميل المحتمل؟\n\n\"$preview\"';
  }

  @override
  String get crmNoteRemoved => 'تمت إزالة الملاحظة';

  @override
  String get crmLeadUpdated => 'تم تحديث العميل المحتمل';

  @override
  String get crmStageMovedTitle => 'تغيير المرحلة';

  @override
  String crmStageMovedBody(String actor, String from, String to) {
    return '$actor نقل هذا العميل من $from إلى $to';
  }

  @override
  String crmStageMovedToBody(String actor, String to) {
    return '$actor حرّك هذا العميل إلى $to';
  }

  @override
  String crmStageMovedFromBody(String actor, String from) {
    return '$actor نقل هذا العميل من $from';
  }

  @override
  String get crmStageCreatedTitle => 'إنشاء';

  @override
  String crmStageCreatedBody(String actor) {
    return '$actor أنشأ هذا العميل المحتمل';
  }

  @override
  String get crmNoStageHistory => 'لا يوجد سجل لنقل المراحل بعد.';

  @override
  String crmSameCustomerLeads(int count) {
    return 'عملاء محتملون لنفس العميل ($count)';
  }

  @override
  String get crmNoSameCustomerLeads =>
      'لا يوجد عملاء محتملون آخرون لهذا العميل.';

  @override
  String get crmCurrentLead => 'الحالي';

  @override
  String get crmCustomerDetails => 'تفاصيل العميل';

  @override
  String get crmThisLeadDetails => 'تفاصيل هذا العميل المحتمل';

  @override
  String get crmCustomerLeadsCount => 'عدد العملاء المحتملين';

  @override
  String get crmCustomerPipelineValue => 'قيمة خط الأنابيب';

  @override
  String get crmAllCustomerLeadsDetails => 'كل العملاء المحتملين لهذا العميل';

  @override
  String get crmAllCustomerLeadsDetailsHint =>
      'يظهر لأن هذا العميل المحتمل مغلق كفوز أو خسارة.';

  @override
  String get crmSameCustomerLeadsClosedHint =>
      'تظهر تفاصيل كل العملاء المحتملين عند إغلاق هذا العميل كفوز أو خسارة.';

  @override
  String get crmMergedCustomerCards => 'عملاء';

  @override
  String crmMergedLeadsCount(int count) {
    return '$count ليد مدمج';
  }

  @override
  String crmLeadsTotalCount(int count) {
    return '$count ليد إجمالي';
  }

  @override
  String get crmAddFile => 'إضافة ملف';

  @override
  String get crmSaveFiles => 'حفظ';

  @override
  String get crmNoFiles => 'لا توجد ملفات بعد';

  @override
  String get crmFilesSaved => 'تم حفظ الملفات';

  @override
  String crmFileDownloaded(String path) {
    return 'تم الحفظ في $path';
  }

  @override
  String get crmFileMissing => 'الملف غير موجود';

  @override
  String get crmFilePickFailed => 'تعذر إضافة الملف';

  @override
  String get crmDeleteFileTitle => 'إزالة الملف؟';

  @override
  String crmDeleteFileBody(String name) {
    return 'إزالة \"$name\" من هذا العميل المحتمل؟';
  }

  @override
  String get crmFileRemoved => 'تمت إزالة الملف';

  @override
  String get crmFileRemoveFailed => 'تعذر إزالة الملف';

  @override
  String get crmPendingFilesHint =>
      'ملفات جديدة — اضغط حفظ لإبقائها على هذا العميل المحتمل';

  @override
  String get crmSearchDeletedLeadsHint => 'ابحث في العملاء المحذوفين...';

  @override
  String get crmNoDeletedLeadsFound => 'لا يوجد عملاء محذوفون';

  @override
  String get crmRestoreLead => 'استعادة';

  @override
  String get crmPermanentDelete => 'حذف نهائي';

  @override
  String get crmPermanentDeleteTitle => 'حذف العميل نهائياً؟';

  @override
  String crmPermanentDeleteBody(String title) {
    return 'إزالة \"$title\" نهائياً؟ لا يمكن التراجع عن ذلك.';
  }

  @override
  String get crmLeadRestored => 'تمت استعادة العميل إلى CRM';

  @override
  String get crmLeadPermanentlyDeleted => 'تم حذف العميل نهائياً';

  @override
  String get crmReasonForDeletion => 'سبب الحذف';

  @override
  String get crmDeletionReasonHint => 'اختر سببًا من القائمة أدناه';

  @override
  String get crmAddNewDeletionReason => '+ إضافة سبب جديد';

  @override
  String get crmCustomDeletionReasonHint => 'أدخل سبباً مخصصاً';

  @override
  String get crmSaveReason => 'حفظ السبب';

  @override
  String get crmDeleteLead => 'حذف العميل';

  @override
  String get crmLeadDeleted => 'تم نقل العميل إلى المحذوفين';

  @override
  String get crmDeletedLeadTitle => 'عنوان العميل';

  @override
  String get crmDeletedLeadDescription => 'الوصف';

  @override
  String get crmDeletedLeadIcon => 'الأيقونة';

  @override
  String get crmDeletedLeadErrorAccent => 'تمييز كحالة حرجة';

  @override
  String get crmReasonErrorAccent => 'تمييز كسبب خطأ';

  @override
  String get crmDeletedLeadAdded => 'تمت إضافة العميل المحذوف';

  @override
  String get crmDeletedLeadUpdated => 'تم تحديث العميل المحذوف';

  @override
  String get crmDeletedLeadRemoved => 'تمت إزالة العميل المحذوف';

  @override
  String get crmDeleteDeletedLeadTitle => 'إزالة العميل المحذوف؟';

  @override
  String crmDeleteDeletedLeadBody(String title) {
    return 'إزالة \"$title\" من قائمة العملاء المحذوفين؟';
  }

  @override
  String crmStageOrderHint(int step) {
    return 'خطوة المسار $step';
  }

  @override
  String get crmStagesTitle => 'مراحل CRM';

  @override
  String get crmSearchStagesHint => 'ابحث عن المراحل...';

  @override
  String get crmNoStagesFound => 'لا توجد مراحل مطابقة';

  @override
  String crmStageHours(int hours) {
    return '$hours ساعة';
  }

  @override
  String get crmStageActionQuotation => 'عرض سعر';

  @override
  String get crmStageActionConfirm => 'تأكيد';

  @override
  String get crmStageActionOrder => 'طلب';

  @override
  String get crmStageActionSalesOrder => 'أمر بيع';

  @override
  String get crmStageActionClosedLose => 'إغلاق خسارة';

  @override
  String get crmAddStage => 'إضافة مرحلة';

  @override
  String get crmEditStage => 'تعديل المرحلة';

  @override
  String get crmStageTitleEn => 'العنوان (إنجليزي)';

  @override
  String get crmStageTitleAr => 'العنوان (عربي)';

  @override
  String get crmStageHoursLabel => 'الساعات';

  @override
  String get crmStageNumberLabel => 'رقم المرحلة';

  @override
  String get crmStageUseSalesOrder => 'استخدام إجراء أمر البيع';

  @override
  String get crmStageAdded => 'تمت إضافة المرحلة';

  @override
  String get crmStageUpdated => 'تم تحديث المرحلة';

  @override
  String get crmStageDeleted => 'تم حذف المرحلة';

  @override
  String get crmDeleteStageTitle => 'حذف المرحلة؟';

  @override
  String crmDeleteStageBody(String title) {
    return 'إزالة \"$title\" من مراحل CRM؟';
  }

  @override
  String get crmStageMapHint => 'ربط الحالة (فريدة لكل مرحلة)';

  @override
  String get crmStageSelectStatus => 'اختر الحالة';

  @override
  String get crmSaveStageConfig => 'حفظ ربط المراحل';

  @override
  String get crmStageConfigSaved => 'تم حفظ ربط المراحل';

  @override
  String get crmStageConfigInvalid => 'أصلح ربط المراحل قبل الحفظ';

  @override
  String crmStageDuplicateWarning(String status) {
    return '$status مربوط بمرحلة أخرى بالفعل.';
  }

  @override
  String get crmStageEmptyMappings => 'اربط حالة لكل مرحلة قبل الحفظ.';

  @override
  String get crmAddTicket => 'إضافة تذكرة';

  @override
  String get crmEditTicket => 'تعديل التذكرة';

  @override
  String get crmTicketTitleHint => 'عنوان التذكرة';

  @override
  String get crmTicketDescription => 'الوصف';

  @override
  String get crmTicketStatus => 'الحالة';

  @override
  String get crmSearchTicketsHint => 'ابحث عن التذاكر...';

  @override
  String get crmNoTicketsFound => 'لا توجد تذاكر';

  @override
  String get crmTicketAdded => 'تمت إضافة التذكرة';

  @override
  String get crmTicketUpdated => 'تم تحديث التذكرة';

  @override
  String get crmTicketDeleted => 'تم حذف التذكرة';

  @override
  String get crmDeleteTicketTitle => 'حذف التذكرة؟';

  @override
  String crmDeleteTicketBody(String title) {
    return 'إزالة \"$title\" من التذاكر؟';
  }

  @override
  String get crmAddFeedback => 'إضافة ملاحظات';

  @override
  String get crmEditFeedback => 'تعديل الملاحظات';

  @override
  String get crmFeedbackTitle => 'العنوان';

  @override
  String get crmFeedbackBody => 'تفاصيل الملاحظات';

  @override
  String get crmFeedbackRating => 'التقييم';

  @override
  String get crmSearchFeedbackHint => 'ابحث في الملاحظات...';

  @override
  String get crmNoFeedbackFound => 'لا توجد ملاحظات';

  @override
  String get crmFeedbackAdded => 'تمت إضافة الملاحظات';

  @override
  String get crmFeedbackUpdated => 'تم تحديث الملاحظات';

  @override
  String get crmFeedbackDeleted => 'تم حذف الملاحظات';

  @override
  String get crmDeleteFeedbackTitle => 'حذف الملاحظات؟';

  @override
  String crmDeleteFeedbackBody(String title) {
    return 'إزالة \"$title\" من الملاحظات؟';
  }

  @override
  String get delete => 'حذف';

  @override
  String get requiredField => 'هذا الحقل مطلوب';

  @override
  String get widgetMenu => 'قائمة الودجات';

  @override
  String get widgetCategorySalesDashboard => 'المبيعات';

  @override
  String get widgetCategoryCrmDashboard => 'العملاء المحتملين (CRM)';

  @override
  String get widgetCategoryTasksDashboard => 'إدارة المهام';

  @override
  String get widgetCategoryHrDashboard => 'الموارد البشرية (HR)';

  @override
  String get widgetSalesCards => 'بطاقات المبيعات';

  @override
  String get widgetSalesOrders => 'أوامر المبيعات';

  @override
  String get widgetSalesNetPerformance => 'نظرة عامة على صافي الأداء';

  @override
  String get widgetSalesQuotationsByStatus => 'عروض الأسعار حسب الحالة';

  @override
  String get widgetSalesOrdersByStatus => 'أوامر المبيعات حسب الحالة';

  @override
  String get widgetSalesTopCustomers => 'أهم العملاء';

  @override
  String get widgetSalesPerformanceRankings => 'ترتيب الأداء';

  @override
  String get widgetTargetedKpi => 'مؤشر مستهدف';

  @override
  String get widgetClosedKpi => 'مؤشر المغلق';

  @override
  String get widgetPipelineKpi => 'مؤشر خط الأنابيب';

  @override
  String get widgetRateKpi => 'مؤشر المعدل';

  @override
  String get widgetSalesStagesRadial => 'مراحل المبيعات الدائرية';

  @override
  String get chartAddedToHome => 'تمت الإضافة إلى لوحة التحكم المفضلة';

  @override
  String get chartRemovedFromHome => 'تمت الإزالة من لوحة التحكم المفضلة';

  @override
  String get widgetTaskStatus => 'حالة المهام';

  @override
  String get widgetPriorityMatrix => 'مصفوفة الأولوية';

  @override
  String get widgetProjectOverview => 'نظرة عامة على المشاريع';

  @override
  String get widgetAttendanceGauge => 'مقياس الحضور';

  @override
  String get widgetPayrollSummary => 'ملخص الرواتب';

  @override
  String get widgetTotalEmployees => 'إجمالي الموظفين';

  @override
  String get widgetPayrollByDepartment => 'الرواتب حسب القسم';

  @override
  String get widgetEmployeeDistribution => 'توزيع الموظفين';

  @override
  String get widgetPayslipAnalysis => 'تحليل قسائم الرواتب';

  @override
  String get widgetPriorityHigh => 'عالية';

  @override
  String get widgetPriorityMed => 'متوسطة';

  @override
  String get widgetPriorityLow => 'منخفضة';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get customize => 'تخصيص';

  @override
  String get showMore => 'عرض المزيد';

  @override
  String get openWidgetMenu => 'فتح قائمة الودجات';

  @override
  String get favoriteWidgetsHint =>
      'اختر رسوم وودجات الوحدات للوحة التحكم المفضلة';

  @override
  String get favoriteWidgetsEmpty =>
      'لا توجد ودجات محددة. اضغط تخصيص لإضافة بعضها.';

  @override
  String favoriteWidgetsMax(int count) {
    return 'يمكنك اختيار حتى $count مفضلات';
  }

  @override
  String get salesDashboard => 'لوحة المبيعات';

  @override
  String get netPerformanceOverview => 'نظرة عامة على الأداء الصافي';

  @override
  String get totalSalesSold => 'إجمالي المبيعات';

  @override
  String get returnsLabel => 'المرتجعات';

  @override
  String get netRevenue => 'صافي الإيرادات';

  @override
  String get quotationsByStatus => 'عروض الأسعار حسب الحالة';

  @override
  String get salesOrdersByStatus => 'أوامر المبيعات حسب الحالة';

  @override
  String get topCustomers => 'أهم العملاء';

  @override
  String get salesCustomerDetails => 'تفاصيل العميل';

  @override
  String get salesPersonDetails => 'تفاصيل مندوب المبيعات';

  @override
  String get salesTeamDetails => 'تفاصيل فريق المبيعات';

  @override
  String get overview => 'نظرة عامة';

  @override
  String get rank => 'الترتيب';

  @override
  String get tier => 'الفئة';

  @override
  String get category => 'التصنيف';

  @override
  String get profileName => 'الاسم';

  @override
  String get performanceRankings => 'ترتيب الأداء';

  @override
  String get salesTeams => 'فرق المبيعات';

  @override
  String get quotes => 'عروض';

  @override
  String get logistics => 'التسليم';

  @override
  String get yearly => 'سنوي';

  @override
  String get partially => 'جزئي';

  @override
  String get fully => 'كامل';

  @override
  String get showLess => 'عرض أقل';

  @override
  String get filterOptions => 'خيارات التصفية';

  @override
  String get dateRangeType => 'نوع النطاق الزمني';

  @override
  String get selectUsers => 'اختيار المستخدمين';

  @override
  String get selectCustomers => 'اختيار العملاء';

  @override
  String get pleaseSelect => 'يرجى الاختيار...';

  @override
  String get apply => 'تطبيق';

  @override
  String get close => 'إغلاق';

  @override
  String get reset => 'إعادة تعيين';

  @override
  String get dateRangeThisMonth => 'هذا الشهر';

  @override
  String get dateRangeLastMonth => 'الشهر الماضي';

  @override
  String get dateRangeThisQuarter => 'هذا الربع';

  @override
  String get dateRangeThisYear => 'هذه السنة';

  @override
  String get dateRangeLastYear => 'السنة الماضية';

  @override
  String get dateRangeAllTime => 'كل الأوقات';

  @override
  String get salesOrdersTitle => 'أوامر المبيعات';

  @override
  String get advancedSearch => 'بحث متقدم';

  @override
  String get allSalesRepresentatives => 'كل مندوبي المبيعات';

  @override
  String get searchCustomerOrId => 'ابحث عن عميل أو رقم...';

  @override
  String get quotation => 'عرض السعر';

  @override
  String get customerName => 'اسم العميل';

  @override
  String get orderDate => 'تاريخ الطلب';

  @override
  String get totalAmount => 'المبلغ الإجمالي';

  @override
  String get addNewSalesOrder => 'إضافة أمر مبيعات جديد';

  @override
  String get selectCustomer => 'اختيار العميل';

  @override
  String get createNewCustomer => 'إنشاء عميل جديد';

  @override
  String get createCustomerUnavailable => 'إنشاء العميل غير متاح حالياً';

  @override
  String get createCustomer => 'إنشاء عميل';

  @override
  String get representativeName => 'اسم المندوب';

  @override
  String get pleaseChoosePaymentTerm => 'يرجى اختيار شرط الدفع';

  @override
  String get customerPaymentMethod => 'طريقة دفع العميل';

  @override
  String get pleaseChooseCustomerPaymentMethod =>
      'يرجى اختيار طريقة دفع العميل';

  @override
  String get customerAddress => 'العنوان';

  @override
  String get country => 'الدولة';

  @override
  String get pleaseChooseCountry => 'يرجى اختيار الدولة';

  @override
  String get government => 'المحافظة';

  @override
  String get pleaseChooseGovernment => 'يرجى اختيار المحافظة';

  @override
  String get communication => 'التواصل';

  @override
  String get selectCustomerHint => 'اختر عميلاً...';

  @override
  String get chooseCustomerBeforeAddItem =>
      'اختر العميل أولاً قبل إضافة الأصناف';

  @override
  String get quotationNumberOptional => 'رقم عرض السعر (اختياري)';

  @override
  String get quotationNumber => 'Quotation Number';

  @override
  String get selectQuotation => 'Select quotation';

  @override
  String get quotationRequired => 'Select a quotation';

  @override
  String get expectedDelivery => 'التسليم المتوقع';

  @override
  String get salesOrderCurrency => 'عملة أمر المبيعات';

  @override
  String get paymentTerms => 'شروط الدفع';

  @override
  String get associatedBy => 'مرتبط بواسطة';

  @override
  String get selectRepresentative => 'اختر المندوب...';

  @override
  String get lineItems => 'بنود الطلب';

  @override
  String get addItem => 'إضافة بند';

  @override
  String get noItemsAddedYet => 'لا توجد بنود بعد';

  @override
  String get internalNotes => 'ملاحظات داخلية';

  @override
  String get specialInstructionsHint => 'تعليمات أو ملاحظات خاصة...';

  @override
  String get createOrder => 'إنشاء الأمر';

  @override
  String get quickActionMenu => 'قائمة الإجراءات السريعة';

  @override
  String get openQuickActionMenu => 'فتح قائمة الإجراءات السريعة';

  @override
  String get quickActionsHint =>
      'اختر إجراءات من كل الوحدات لشريط الإجراءات السريعة في الرئيسية';

  @override
  String get quickActionsEmpty =>
      'لا توجد إجراءات محددة. اضغط فتح قائمة الإجراءات السريعة للإضافة.';

  @override
  String quickActionsMax(int count) {
    return 'يمكنك اختيار حتى $count إجراءات سريعة';
  }

  @override
  String get addLineItem => 'إضافة بند';

  @override
  String get editLineItem => 'تعديل البند';

  @override
  String get itemName => 'اسم الصنف';

  @override
  String get itemNameHint => 'اسم المنتج أو الخدمة';

  @override
  String get itemNameRequired => 'اسم الصنف مطلوب';

  @override
  String get itemSku => 'رمز الصنف';

  @override
  String get itemSkuHint => 'مثال: SKU-1001';

  @override
  String get itemDescription => 'الوصف';

  @override
  String get itemDescriptionHint => 'تفاصيل اختيارية...';

  @override
  String get quantity => 'الكمية';

  @override
  String quantityChangedFromTo(String from, String to) {
    return 'أدخلت $from، تم التغيير إلى $to';
  }

  @override
  String quantitySalesLimitRange(String min, String max) {
    return 'اختر بين $min و $max';
  }

  @override
  String quantitySalesLimitMin(String min) {
    return 'الحد الأدنى هو $min';
  }

  @override
  String quantitySalesLimitMax(String max) {
    return 'الحد الأقصى هو $max';
  }

  @override
  String categoryUnitEquivalent(String quantity, String unit) {
    return 'يعادل $quantity $unit';
  }

  @override
  String get itemQuantityRequired => 'يجب أن تكون الكمية أكبر من 0';

  @override
  String get unit => 'الوحدة';

  @override
  String get unitPrice => 'سعر الوحدة';

  @override
  String get itemPriceRequired => 'أدخل سعر وحدة صالح';

  @override
  String get discountPercent => 'الخصم %';

  @override
  String get discountValue => 'قيمة الخصم';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get discount => 'الخصم';

  @override
  String get lineTotal => 'إجمالي البند';

  @override
  String get totalBeforeDiscount => 'الإجمالي قبل الخصم';

  @override
  String get totalAfterDiscount => 'الإجمالي بعد الخصم';

  @override
  String get subtotalAfterDiscount => 'المجموع بعد الخصم';

  @override
  String get uom => 'وحدة القياس';

  @override
  String get tax => 'الضريبة';

  @override
  String get taxAmount => 'قيمة الضريبة';

  @override
  String get deductionAmount => 'قيمة الاستقطاع';

  @override
  String get afterTax => 'بعد الضريبة';

  @override
  String get orderDetails => 'تفاصيل الأمر';

  @override
  String get orderReference => 'مرجع الأمر';

  @override
  String get purchasedItems => 'الأصناف المشتراة';

  @override
  String unitsCount(int count) {
    return '$count وحدة';
  }

  @override
  String get salesPerson => 'مندوب المبيعات';

  @override
  String get customerInformation => 'معلومات العميل';

  @override
  String get primaryContact => 'جهة الاتصال الأساسية';

  @override
  String get billingAddress => 'عنوان الفواتير';

  @override
  String get shippingAddress => 'عنوان الشحن';

  @override
  String get originalPrice => 'السعر الأصلي';

  @override
  String get dimensions => 'الأبعاد';

  @override
  String get additionalInfo => 'معلومات إضافية';

  @override
  String get salesOrderNumber => 'رقم أمر المبيعات';

  @override
  String get leadId => 'معرف العميل المحتمل';

  @override
  String get itemId => 'معرف الصنف';

  @override
  String taxWithPercent(String percent) {
    return 'الضريبة ($percent%)';
  }

  @override
  String get shipping => 'الشحن';

  @override
  String get downloadPdf => 'تحميل PDF';

  @override
  String get editOrder => 'تعديل الأمر';

  @override
  String get deleteOrder => 'حذف الأمر';

  @override
  String get confirmDeleteOrder => 'حذف أمر البيع؟ لا يمكن التراجع عن هذا.';

  @override
  String get approveAndConfirm => 'اعتماد وتأكيد';

  @override
  String get orderApproved => 'تم اعتماد الأمر وتأكيده';

  @override
  String get orderAlreadyConfirmed => 'الأمر مؤكد بالفعل';

  @override
  String get pdfDownloadStarted => 'جاري تجهيز تحميل PDF…';

  @override
  String pdfSavedTo(String path) {
    return 'تم حفظ PDF في $path';
  }

  @override
  String get pdfDownloadFailed => 'تعذر تحميل PDF';

  @override
  String get orderUpdated => 'تم تحديث الأمر';

  @override
  String get sendToDelivery => 'إرسال للتسليم';

  @override
  String get configureItemQuantity => 'ضبط كمية الصنف';

  @override
  String orderedQuantityValue(String quantity, String unit) {
    return 'الكمية المطلوبة: $quantity $unit';
  }

  @override
  String get shipmentStatus => 'حالة الشحن';

  @override
  String get partiallyShipped => 'شحن جزئي';

  @override
  String get fullyShipped => 'شحن كامل';

  @override
  String get createDelivery => 'إنشاء التسليم';

  @override
  String get deliveryNumber => 'رقم التسليم';

  @override
  String get markDelivered => 'تأكيد التسليم';

  @override
  String get noDeliverableItems => 'لا توجد أصناف متبقية للتسليم';

  @override
  String get orderMovedToDelivery => 'تم نقل الأمر إلى التسليمات';

  @override
  String get orderAlreadyInDelivery => 'يوجد تسليم لهذا الأمر بالفعل';

  @override
  String get quotationSearch => 'بحث عروض الأسعار';

  @override
  String get addNewQuotation => 'إضافة عرض سعر جديد';

  @override
  String get selectAllUsers => 'كل المستخدمين';

  @override
  String get searchByStatus => 'بحث بالحالة';

  @override
  String get searchByCustomer => 'بحث بالعميل';

  @override
  String get startDate => 'تاريخ البدء';

  @override
  String get expiredDate => 'تاريخ الانتهاء';

  @override
  String get expiry => 'الانتهاء';

  @override
  String get date => 'التاريخ';

  @override
  String get quotationCurrency => 'عملة عرض السعر';

  @override
  String get quotationStatus => 'حالة عرض السعر';

  @override
  String get selectLead => 'اختر العميل المحتمل';

  @override
  String get selectUser => 'اختر المستخدم';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get userLacksPaymentMethod => 'المستخدم بلا طريقة دفع';

  @override
  String get saveQuotation => 'حفظ عرض السعر';

  @override
  String get editQuotation => 'تعديل عرض السعر';

  @override
  String get deleteQuotation => 'حذف عرض السعر';

  @override
  String get confirmDeleteQuotation => 'حذف عرض السعر؟ لا يمكن التراجع عن هذا.';

  @override
  String get discard => 'تجاهل';

  @override
  String get quotationCreated => 'تم إنشاء عرض السعر';

  @override
  String get lead => 'عميل محتمل';

  @override
  String get quotationDetails => 'تفاصيل عرض السعر';

  @override
  String get reference => 'المرجع';

  @override
  String get expiryDateLabel => 'تاريخ الانتهاء';

  @override
  String get additionalNotes => 'ملاحظات إضافية';

  @override
  String get quotationSaved => 'تم حفظ عرض السعر';

  @override
  String get quotationUpdated => 'تم تحديث عرض السعر';

  @override
  String get quotationDeleted => 'تم حذف عرض السعر';

  @override
  String get convertToOrder => 'تحويل لأمر بيع';

  @override
  String get quotationConfirmed => 'تم تأكيد عرض السعر';

  @override
  String get quotationConvertedToOrder => 'تم تحويل عرض السعر لأمر بيع';

  @override
  String get currencyLabel => 'العملة';

  @override
  String get egyptianPound => 'جنيه مصري (EGP)';

  @override
  String get usDollar => 'دولار أمريكي (USD)';

  @override
  String get euro => 'يورو (EUR)';

  @override
  String get deliverySearch => 'بحث التسليمات';

  @override
  String get returnSearch => 'بحث المرتجعات';

  @override
  String get addNewDelivery => 'إضافة تسليم جديد';

  @override
  String get addNewReturn => 'إضافة مرتجع جديد';

  @override
  String get customer => 'العميل';

  @override
  String get deliveryOrder => 'أمر التسليم';

  @override
  String get chooseDeliveryOrder => 'اختر أمر التسليم';

  @override
  String get description => 'الوصف';

  @override
  String get saveDelivery => 'حفظ التسليم';

  @override
  String get saveReturn => 'حفظ المرتجع';

  @override
  String get deliveryCreated => 'تم إنشاء التسليم';

  @override
  String get returnCreated => 'تم إنشاء المرتجع';

  @override
  String get selectDelivery => 'اختر تسليماً';

  @override
  String maxReturnable(String quantity) {
    return 'الحد الأقصى $quantity';
  }

  @override
  String get returnItemRequired => 'أضف صنفاً واحداً على الأقل';

  @override
  String get quantityTooHigh => 'الكمية أكبر من الكمية المتاحة للإرجاع';

  @override
  String get confirmRemoveReturnItem => 'إزالة هذا الصنف من المرتجع؟';

  @override
  String get removeItem => 'إزالة الصنف';

  @override
  String get loadMore => 'تحميل المزيد';

  @override
  String get deliveryDate => 'تاريخ التسليم';

  @override
  String get returnDate => 'تاريخ المرتجع';

  @override
  String get orderNumber => 'رقم الأمر';

  @override
  String get orderNumberRequired => 'رقم الأمر مطلوب';

  @override
  String get amountRequired => 'أدخل مبلغاً صالحاً';

  @override
  String get reason => 'السبب';

  @override
  String get reasonHint => 'سبب المرتجع...';

  @override
  String get deliveryDetails => 'تفاصيل التسليم';

  @override
  String get returnDetails => 'تفاصيل المرتجع';

  @override
  String get deleteReturn => 'حذف المرتجع';

  @override
  String get confirmDeleteReturn => 'حذف هذا المرتجع؟ لا يمكن التراجع عن هذا.';

  @override
  String get deliverySaved => 'تم حفظ التسليم';

  @override
  String get returnSaved => 'تم حفظ المرتجع';

  @override
  String get trackingNumber => 'رقم التتبع';

  @override
  String get driverName => 'اسم السائق';

  @override
  String get carrier => 'شركة الشحن';

  @override
  String get packagesCount => 'الطرود';

  @override
  String get createdOn => 'تاريخ الإنشاء';

  @override
  String get refundMethod => 'طريقة الاسترداد';

  @override
  String get warehouse => 'المخزن';

  @override
  String get approvedBy => 'اعتمد بواسطة';

  @override
  String get pickupAddress => 'عنوان الاستلام';

  @override
  String get allTasks => 'كل المهام';

  @override
  String get allProjects => 'كل المشاريع';

  @override
  String get subprojects => 'المشاريع الفرعية';

  @override
  String get projectDetails => 'تفاصيل المشروع';

  @override
  String get createProject => 'إنشاء مشروع';

  @override
  String get editProject => 'تعديل المشروع';

  @override
  String get parentProject => 'المشروع الأب';

  @override
  String get noParentProject => 'بدون أب';

  @override
  String get noneSelected => 'لا شيء';

  @override
  String get departments => 'الأقسام';

  @override
  String get projectCreated => 'تم إنشاء المشروع';

  @override
  String get projectUpdated => 'تم تحديث المشروع';

  @override
  String get projectDeleted => 'تم حذف المشروع';

  @override
  String confirmDeleteProject(String title) {
    return 'حذف \"$title\"؟ لا يمكن التراجع.';
  }

  @override
  String get startStatus => 'حالة البداية';

  @override
  String get endStatus => 'حالة النهاية';

  @override
  String get projectMembers => 'الأعضاء';

  @override
  String get noSubprojects => 'لا توجد مشاريع فرعية';

  @override
  String get recentTasks => 'الأخيرة';

  @override
  String get openedTasks => 'المفتوحة';

  @override
  String get overdueTasks => 'المتأخرة';

  @override
  String get kanban => 'كانبان';

  @override
  String get calendarTitle => 'التقويم';

  @override
  String get filterByStatus => 'تصفية حسب الحالة';

  @override
  String get noTasks => 'لا توجد مهام';

  @override
  String get noTasksFound => 'لم يتم العثور على مهام';

  @override
  String tasksCount(int count) {
    return '$count مهام';
  }

  @override
  String get editTask => 'تعديل المهمة';

  @override
  String get changeStatus => 'تغيير الحالة';

  @override
  String get assignUsers => 'تعيين المستخدمين';

  @override
  String get deleteTask => 'حذف المهمة';

  @override
  String deleteTaskConfirm(String title) {
    return 'حذف \"$title\"؟ لا يمكن التراجع.';
  }

  @override
  String get taskUpdated => 'تم تحديث المهمة';

  @override
  String get assigneesUpdated => 'تم تحديث المعيّنين';

  @override
  String get taskDeleted => 'تم حذف المهمة';

  @override
  String get searchTasks => 'بحث في المهام…';

  @override
  String get tasksSearch => 'بحث المهام';

  @override
  String get searchDots => 'بحث...';

  @override
  String get selectStatus => 'اختر الحالة';

  @override
  String get selectPriority => 'اختر الأولوية';

  @override
  String get dateTimeHint => 'mm/dd/yyyy --:-- --';

  @override
  String get quickActionsTooltip => 'إجراءات سريعة';

  @override
  String get urgent => 'عاجل';

  @override
  String get taskManagement => 'إدارة المهام';

  @override
  String get titleLabel => 'العنوان';

  @override
  String get descriptionLabel => 'الوصف';

  @override
  String get searchCleared => 'تم المسح';

  @override
  String searchQuery(String query) {
    return 'بحث: $query';
  }

  @override
  String movedToStatus(String status) {
    return 'تم النقل إلى $status';
  }

  @override
  String get statusTodo => 'للقيام';

  @override
  String get statusComplete => 'مكتمل';

  @override
  String get statusDone => 'منجز';

  @override
  String subtasksLabel(int count) {
    return 'المهام الفرعية: $count';
  }

  @override
  String get projectPulse => 'نبض المشروع';

  @override
  String get totalTasks => 'إجمالي المهام';

  @override
  String get completed => 'مكتمل';

  @override
  String get activeLabel => 'نشط';

  @override
  String get priority => 'الأولوية';

  @override
  String get taskStatuses => 'حالات المهمة';

  @override
  String get statusByUsers => 'المهام لكل مستخدم حسب الحالة';

  @override
  String get tasksByStatus => 'المهام حسب الحالة';

  @override
  String taskBreakdownFor(String name) {
    return 'تفصيل المهام لـ $name';
  }

  @override
  String get taskBreakdown => 'تفصيل المهام';

  @override
  String get priorityFocus => 'التركيز على الأولوية';

  @override
  String get urgentPriority => 'أولوية عاجلة';

  @override
  String get noUrgentTasks => 'لا توجد مهام عاجلة';

  @override
  String duePrefix(String date) {
    return 'الاستحقاق: $date';
  }

  @override
  String tasksCompletedOf(int done, int total) {
    return '$done من $total مهام مكتملة';
  }

  @override
  String get today => 'اليوم';

  @override
  String actionNeeded(int count) {
    return '$count إجراء مطلوب';
  }

  @override
  String get filters => 'عوامل التصفية';

  @override
  String get searchEmployeeName => 'ابحث باسم الموظف...';

  @override
  String get selectEmployeeName => 'اختر اسم الموظف';

  @override
  String get department => 'القسم';

  @override
  String get position => 'المنصب';

  @override
  String get contractType => 'نوع العقد';

  @override
  String get showTerminatedEmployees => 'إظهار الموظفين المنتهية خدماتهم';

  @override
  String get newEmployee => 'موظف جديد';

  @override
  String get addEmployee => 'إضافة موظف';

  @override
  String get chooseDepartment => 'اختر القسم';

  @override
  String get choosePosition => 'اختر المنصب';

  @override
  String get roleDesignation => 'الدور / المسمى الوظيفي';

  @override
  String get inactive => 'غير نشط';

  @override
  String get filterLogs => 'تصفية السجلات';

  @override
  String get selectDate => 'اختر التاريخ';

  @override
  String get allDepartments => 'كل الأقسام';

  @override
  String get fromDate => 'من تاريخ';

  @override
  String get toDate => 'إلى تاريخ';

  @override
  String get employee => 'الموظف';

  @override
  String get message => 'رسالة';

  @override
  String get send => 'إرسال';

  @override
  String get subject => 'الموضوع';

  @override
  String get editPersonalDetails => 'تعديل البيانات الشخصية';

  @override
  String get dateOfBirth => 'تاريخ الميلاد';

  @override
  String get personalDetailsSaved => 'تم حفظ البيانات الشخصية';

  @override
  String get remainingBalance => 'الرصيد المتبقي';

  @override
  String get totalLeaveTaken => 'إجمالي الإجازات المستخدمة';

  @override
  String get employmentInfo => 'معلومات التوظيف';

  @override
  String get employmentType => 'نوع التوظيف';

  @override
  String get probationStatus => 'حالة فترة التجربة';

  @override
  String get reportingManager => 'المدير المسؤول';

  @override
  String get documents => 'المستندات';

  @override
  String get uploadNew => 'رفع جديد';

  @override
  String get exportCv => 'تصدير السيرة';

  @override
  String get joinDate => 'تاريخ الالتحاق';

  @override
  String get location => 'الموقع';

  @override
  String get roleHistory => 'سجل الأدوار';

  @override
  String get period => 'الفترة';

  @override
  String get type => 'النوع';

  @override
  String get reviewDetails => 'مراجعة التفاصيل';

  @override
  String get viewReceipt => 'عرض الإيصال';

  @override
  String get archive => 'أرشفة';

  @override
  String get rejected => 'مرفوض';

  @override
  String get hrRequestsTitle => 'طلبات الموارد البشرية';

  @override
  String get hrRequestCategoryLeave => 'إجازة';

  @override
  String get hrRequestCategoryGeneral => 'عام';

  @override
  String get searchRequests => 'بحث في الطلبات';

  @override
  String get searchRequestsHint => 'الاسم أو النوع أو الكود…';

  @override
  String get newRequest => 'طلب جديد';

  @override
  String get employeeName => 'اسم الموظف';

  @override
  String get requestType => 'نوع الطلب';

  @override
  String get submitRequest => 'إرسال الطلب';

  @override
  String get requestSubmitted => 'تم إرسال الطلب';

  @override
  String get noRequestsFound => 'لا توجد طلبات';

  @override
  String get openMail => 'فتح البريد';

  @override
  String get openCall => 'فتح الاتصال';

  @override
  String get archived => 'تمت الأرشفة';

  @override
  String get kpiDetails => 'تفاصيل مؤشر الأداء';

  @override
  String get metricBreakdown => 'تفصيل المؤشر';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get noKpisFound => 'لا توجد مؤشرات';

  @override
  String get searchAndFilter => 'بحث وتصفية';

  @override
  String get searchByDateOrStatus => 'ابحث بالتاريخ أو الحالة...';

  @override
  String get allStatuses => 'كل الحالات';

  @override
  String get pendingManager => 'بانتظار المدير';

  @override
  String get pendingEmployee => 'بانتظار الموظف';

  @override
  String get confirmed => 'مؤكد';

  @override
  String get weight => 'الوزن';

  @override
  String get minLabel => 'الحد الأدنى';

  @override
  String get readOnly => 'للقراءة فقط';

  @override
  String get employeeScore => 'درجة الموظف';

  @override
  String get employeeScorePercent => 'نسبة درجة الموظف';

  @override
  String get employeeComment => 'تعليق الموظف';

  @override
  String get managerScore => 'درجة المدير';

  @override
  String get managerScorePercent => 'نسبة درجة المدير';

  @override
  String get managerComment => 'تعليق المدير';

  @override
  String get viewAction => 'عرض';

  @override
  String get latestKpiEditableHint => 'يمكن تعديل وتأكيد أحدث مؤشر أداء فقط.';

  @override
  String get summary => 'الملخص';

  @override
  String get newestFirst => 'الأحدث أولاً';

  @override
  String get oldestFirst => 'الأقدم أولاً';

  @override
  String get addNewKpi => 'إضافة مؤشر جديد';

  @override
  String get targetType => 'نوع الهدف';

  @override
  String get targetValue => 'قيمة الهدف';

  @override
  String get enterValue => 'أدخل القيمة';

  @override
  String get enterKpiDescription => 'أدخل وصف مؤشر الأداء...';

  @override
  String get saveKpi => 'حفظ المؤشر';

  @override
  String get overallGoal => 'الهدف العام';

  @override
  String get targetScore => 'الدرجة المستهدفة';

  @override
  String get currentScore => 'الدرجة الحالية';

  @override
  String get totalVolume => 'الحجم الإجمالي';

  @override
  String get reviewer => 'المراجع';

  @override
  String get yesterday => 'أمس';

  @override
  String get pendingReview => 'بانتظار المراجعة';

  @override
  String get sortBy => 'ترتيب حسب';

  @override
  String get applyFilters => 'تطبيق التصفية';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get taskDetails => 'تفاصيل المهمة';

  @override
  String get chooseTaskPriority => 'اختر أولوية المهمة';

  @override
  String get changesSaved => 'تم حفظ التغييرات';

  @override
  String get editRequest => 'تعديل الطلب';

  @override
  String get cancelRequestConfirm => 'إلغاء هذا الطلب المعلّق؟';

  @override
  String get requestCancelled => 'تم إلغاء الطلب';

  @override
  String get approveRequest => 'موافقة';

  @override
  String get rejectRequest => 'رفض';

  @override
  String get selectRejectReason => 'اختر سبب الرفض';

  @override
  String get requestApproved => 'تمت الموافقة على الطلب';

  @override
  String get requestRejected => 'تم رفض الطلب';

  @override
  String get duplicate => 'نسخ';

  @override
  String get commentSubmitted => 'تم إرسال التعليق';

  @override
  String get taskCreatedLogSuffix => 'أنشأ هذه المهمة';

  @override
  String get taskStatusUpdatedTo => 'حدّث الحالة إلى';

  @override
  String get low => 'منخفض';

  @override
  String get medium => 'متوسط';

  @override
  String get high => 'مرتفع';

  @override
  String get required => 'مطلوب';

  @override
  String get dueDate => 'تاريخ الاستحقاق';

  @override
  String get endDate => 'تاريخ الانتهاء';

  @override
  String get submit => 'إرسال';

  @override
  String get attachments => 'المرفقات';

  @override
  String get downloadAttachment => 'تحميل';

  @override
  String get attachmentDownloaded => 'تم تحميل المرفق';

  @override
  String get viewImage => 'عرض الصورة';

  @override
  String get imageLoadFailed => 'تعذر تحميل الصورة';

  @override
  String get manager => 'المدير';

  @override
  String get kpi => 'مؤشر الأداء';

  @override
  String get days => 'أيام';

  @override
  String get annual => 'سنوية';

  @override
  String get sick => 'مرضية';

  @override
  String get unpaid => 'غير مدفوعة';

  @override
  String get trackTime => 'تتبع الوقت';

  @override
  String get trackingPrefix => 'تتبع';

  @override
  String get timeEstimate => 'تقدير الوقت';

  @override
  String get assignedTo => 'المسند إليه';

  @override
  String usersAssigned(int count) {
    return '$count مستخدمين مسندين';
  }

  @override
  String get image => 'صورة';

  @override
  String get noFileChosen => 'لم يتم اختيار ملف';

  @override
  String get chooseFile => 'اختر ملف';

  @override
  String get taskStatus => 'حالة المهمة';

  @override
  String get taskPriority => 'أولوية المهمة';

  @override
  String get mainTasksOnly => 'المهام الرئيسية فقط';

  @override
  String get addDescription => 'أضف وصفاً...';

  @override
  String get noSubtasks => 'لا توجد مهام فرعية';

  @override
  String get comments => 'التعليقات';

  @override
  String get noComments => 'لا توجد تعليقات';

  @override
  String get reply => 'رد';

  @override
  String get addReply => 'إضافة رد';

  @override
  String get editReply => 'تعديل الرد';

  @override
  String get replyHint => 'اكتب ردك...';

  @override
  String get postReply => 'نشر الرد';

  @override
  String viewReplies(int count) {
    return 'عرض الردود ($count)';
  }

  @override
  String get historyAndActivity => 'السجل والنشاط';

  @override
  String get kpiUpdatedWeight => 'حدّث الوزن';

  @override
  String get kpiUpdatedTarget => 'حدّث الهدف';

  @override
  String get kpiLoggedScore => 'سجّل تحديث درجة';

  @override
  String kpiActivityCount(int count) {
    return '$count أنشطة';
  }

  @override
  String get addedAComment => ' أضاف تعليقاً';

  @override
  String get kpiStatusChangedTo => 'تم تغيير حالة المؤشر إلى ';

  @override
  String get updatedStatusTo => ' حدّث الحالة إلى ';

  @override
  String get openRequests => 'طلبات مفتوحة';

  @override
  String atRiskCount(int count) {
    return '$count معرضة للخطر';
  }

  @override
  String projectOverviewDetail(int active, int hold, int done) {
    return 'نشط: $active  ·  معلق: $hold  ·  مكتمل: $done';
  }

  @override
  String payrollSummaryDetail(String paid, String pending) {
    return 'مدفوع: $paid  ·  معلق: $pending';
  }

  @override
  String leaveRequestsDetail(int pending, int approved) {
    return 'معلق: $pending  ·  معتمد هذا الشهر: $approved';
  }

  @override
  String messageTo(String email) {
    return 'رسالة إلى $email';
  }

  @override
  String messageSentTo(String email) {
    return 'تم إرسال الرسالة إلى $email';
  }

  @override
  String get couldNotReadImage => 'تعذر قراءة الصورة';

  @override
  String get profilePhotoUpdated => 'تم تحديث صورة الملف';

  @override
  String daysRemainingAnnual(int days) {
    return '$days أيام متبقية من رصيد الإجازة السنوية.';
  }

  @override
  String daysTakenThisYear(int days) {
    return '$days أيام مستخدمة هذا العام عبر الطلبات المعتمدة.';
  }

  @override
  String daysCount(int count) {
    return '$count أيام';
  }

  @override
  String get filePicker => 'اختيار ملف';

  @override
  String get selfRating => 'التقييم الذاتي';

  @override
  String get select => 'اختر';

  @override
  String get start => 'بدء';

  @override
  String get stop => 'إيقاف';

  @override
  String get emptyHint => 'فارغ';

  @override
  String get cvExported => 'تم تصدير السيرة';

  @override
  String exportFailed(String error) {
    return 'فشل التصدير: $error';
  }

  @override
  String joinedPrefix(String date) {
    return 'الالتحاق: $date';
  }

  @override
  String addressPrefix(String value) {
    return 'العنوان: $value';
  }

  @override
  String departmentPrefix(String value) {
    return 'القسم: $value';
  }

  @override
  String locationPrefix(String value) {
    return 'الموقع: $value';
  }

  @override
  String statusPrefix(String value) {
    return 'الحالة: $value';
  }

  @override
  String get newOpportunity => 'فرصة جديدة';

  @override
  String get total => 'الإجمالي';

  @override
  String get subtasks => 'مهام فرعية';

  @override
  String get review => 'مراجعة';

  @override
  String get blocked => 'محظور';

  @override
  String get activityLogs => 'سجل النشاط';

  @override
  String copiedItem(String name) {
    return 'تم نسخ $name';
  }

  @override
  String downloadFailed(String error) {
    return 'فشل التنزيل: $error';
  }

  @override
  String get createNewTask => 'إنشاء مهمة جديدة';

  @override
  String get createTask => 'إنشاء المهمة';

  @override
  String get categoryPath => 'التصنيف / المسار';

  @override
  String get titleExampleHint => 'مثال: تنفيذ واجهة المستخدم';

  @override
  String get categoryPathHint => 'مثال: test sub 1 > task s 1';

  @override
  String get selectAssignees => 'اختر المسند إليهم';

  @override
  String get taskDuplicated => 'تم نسخ المهمة';

  @override
  String get active => 'نشط';

  @override
  String get nationalId => 'الرقم القومي';

  @override
  String get jobTitle => 'المسمى الوظيفي';

  @override
  String get hiringDate => 'تاريخ التعيين';

  @override
  String get startingDate => 'تاريخ البدء';

  @override
  String get contractExpiryDate => 'تاريخ انتهاء العقد';

  @override
  String get annualVacationDays => 'أيام الإجازة السنوية';

  @override
  String get remainingVacationDays => 'أيام الإجازة المتبقية';

  @override
  String get sickLeaveDaysTaken => 'أيام الإجازة المرضية';

  @override
  String get accountNumber => 'رقم الحساب';

  @override
  String get bankName => 'اسم البنك';

  @override
  String get sociallyInsured => 'التأمين الاجتماعي';

  @override
  String get applyTaxes => 'تطبيق الضرائب';

  @override
  String get terminated => 'منتهي الخدمة';

  @override
  String get employmentDetails => 'بيانات العمل';

  @override
  String get salaryDetails => 'الراتب';

  @override
  String get leaveDetails => 'الإجازات';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get passwordChanged => 'تم تغيير كلمة المرور';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي';

  @override
  String archiveTaskConfirm(String title) {
    return 'أرشفة \"$title\"؟';
  }

  @override
  String get totalPending => 'إجمالي المعلق';

  @override
  String get totalPendingDetail => 'كل الطلبات بانتظار أي موافقة';

  @override
  String get waitingManagerApproval => 'بانتظار موافقة المدير';

  @override
  String get waitingHrApproval => 'بانتظار موافقة الموارد البشرية';

  @override
  String get annualLeave => 'إجازة سنوية';

  @override
  String get generalDepartment => 'عام';

  @override
  String get daysRequested => 'الأيام المطلوبة';

  @override
  String daysRequestedCount(int count) {
    return '$count أيام مطلوبة';
  }

  @override
  String get hrDashboardTotalEmployees => 'إجمالي الموظفين';

  @override
  String get hrDashboardTotalPayroll => 'إجمالي الرواتب';

  @override
  String get hrDashboardPayrolledByDept => 'الرواتب حسب القسم';

  @override
  String get hrDashboardAnnualizedSalary => 'تفصيل الرواتب السنوي';

  @override
  String get hrDashboardAttendancePerDept => 'حضور الموظفين حسب القسم';

  @override
  String get hrDashboardMonthlyTracking => 'تحليل المتابعة الشهرية';

  @override
  String get hrDashboardListView => 'عرض قائمة';

  @override
  String get hrDashboardPieChart => 'مخطط دائري';

  @override
  String get hrDashboardLeaveRequests => 'طلبات الإجازات';

  @override
  String get hrDashboardLeavePendingRecent =>
      'الطلبات المعلقة والأنشطة الأخيرة';

  @override
  String get hrDashboardPayslipsAnalysis => 'تحليل قسائم الرواتب';

  @override
  String get hrDashboardSelectPayroll => 'اختر فترة الرواتب';

  @override
  String get hrDashboardSelectDepartment => 'اختر القسم';

  @override
  String get hrDashboardLegendAttendance => '(حضور)';

  @override
  String get hrDashboardLegendAbsence => '(غياب)';

  @override
  String get hrDashboardLegendRequired => '(مطلوب)';

  @override
  String get hrDashboardNoPayrollData => 'لا توجد بيانات رواتب';

  @override
  String get hrDashboardNoLeaveRequests => 'لا توجد طلبات إجازة';

  @override
  String get hrDashboardNoPayslipData => 'لا توجد بيانات قسائم';

  @override
  String get hrDashboardNoDistributionData => 'لا توجد بيانات توزيع';
}
