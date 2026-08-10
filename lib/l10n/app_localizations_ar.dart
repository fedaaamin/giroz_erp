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
  String get leaveRequests => 'طلبات الإجازة';

  @override
  String get payroll => 'الرواتب';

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
  String get rejected => 'مرفوض';

  @override
  String get completed => 'مكتمل';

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
  String get companyId => 'معرّف الشركة';

  @override
  String get companyIdHint => 'أدخل معرّف الشركة';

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
  String get showMore => 'عرض المزيد';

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
  String get crmKpiRate => 'المعدل';

  @override
  String get crmTrendStable => 'مستقر';

  @override
  String get crmSalesStages => 'مراحل المبيعات';

  @override
  String get crmSuccessRate => 'معدل النجاح';

  @override
  String get crmStageClosedWin => 'إغلاق رابح';

  @override
  String get crmStageNegotiation => 'تفاوض';

  @override
  String get crmStageLead => 'عميل محتمل';

  @override
  String get crmStageQualify => 'تأهيل';

  @override
  String get crmCampaignPerformance => 'أداء الحملات';

  @override
  String get crmCampaignBreakdown => 'تفصيل وصول القنوات';

  @override
  String get crmCampaignInstagram => 'إعلانات إنستغرام';

  @override
  String get crmCampaignFacebook => 'وصول فيسبوك';

  @override
  String get crmCampaignOutbound => 'مكالمات صادرة';

  @override
  String get crmRevenueWinRatio => 'نسبة ربح الإيرادات';

  @override
  String get crmDealsWon => 'صفقات رابحة';

  @override
  String get crmDealsLost => 'صفقات خاسرة';

  @override
  String get crmNavReasons => 'الأسباب';

  @override
  String get crmNavStages => 'المراحل';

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
  String get crmQuotationNumber => 'رقم عرض السعر';

  @override
  String get crmEstimatedValue => 'القيمة التقديرية';

  @override
  String get crmQuotationFreezeTitle => 'فحص إنهاء عرض السعر';

  @override
  String get crmQuotationFreezeBody =>
      'الانتقال بعد مرحلة عرض السعر سيجمد مبلغ العرض. هل تريد المتابعة؟';

  @override
  String get crmConfirmProceed => 'تأكيد ومتابعة';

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
  String get crmSearchHint => 'بحث...';

  @override
  String get crmSalesPersons => 'مسؤولو المبيعات';

  @override
  String get crmSelectSalesPerson => 'اختر مسؤول المبيعات';

  @override
  String get crmCustomer => 'العميل';

  @override
  String get crmSelectCustomer => 'اختر العميل';

  @override
  String get crmSource => 'المصدر';

  @override
  String get crmSelectSource => 'اختر المصدر';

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
  String get crmStatusNew => 'جديد';

  @override
  String get crmStatusContacted => 'تم التواصل';

  @override
  String get crmStatusQualified => 'مؤهل';

  @override
  String get crmStatusProposal => 'عرض';

  @override
  String get crmLeadCreated => 'تم حفظ العميل المحتمل';

  @override
  String get crmClientLabel => 'العميل';

  @override
  String get crmLeadIdLabel => 'معرف العميل';

  @override
  String get crmAmount => 'المبلغ';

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
  String get crmDefaultAddress => '128 القرية الذكية، الجيزة، مصر';

  @override
  String get crmProductInterest => 'اهتمام المنتج';

  @override
  String get crmPrimaryCategory => 'الفئة الرئيسية';

  @override
  String get crmEnterpriseErp => 'ERP للمؤسسات';

  @override
  String get crmEstimatedUsers => 'المستخدمون التقديري';

  @override
  String get crmDefaultSeats => '150 - 200 مقعد';

  @override
  String get crmDecisionStage => 'مرحلة القرار';

  @override
  String get crmDecisionReady => 'جاهز';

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
  String get crmLeadUpdated => 'تم تحديث العميل المحتمل';

  @override
  String get crmStageMovedTitle => 'تغيير المرحلة';

  @override
  String crmStageMovedBody(String actor, String from, String to) {
    return '$actor نقل هذا العميل من $from إلى $to';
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
  String get crmTimelineFollowUp => 'تم إجراء مكالمة متابعة';

  @override
  String get crmTimelineFollowUpBody =>
      'تمت مناقشة خارطة طريق التنفيذ وتعديل عدد المقاعد في العرض.';

  @override
  String get crmTimelineTwoHoursAgo => 'منذ ساعتين';

  @override
  String get crmTimelineQuotationRevised => 'تم تعديل عرض السعر';

  @override
  String get crmTimelineQuotationRevisedBody =>
      'تم إنشاء الإصدار 2.0 بأسعار محدثة لطبقة التخزين السحابي.';

  @override
  String get crmTimelineYesterday => 'أمس';

  @override
  String get crmFileSampleDate => 'OCT 25';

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
  String get crmPendingFilesHint =>
      'ملفات جديدة — اضغط حفظ لإبقائها على هذا العميل المحتمل';

  @override
  String get crmSearchReasonsHint => 'ابحث عن الأسباب...';

  @override
  String get crmAddReason => 'إضافة سبب';

  @override
  String get crmEditReason => 'تعديل السبب';

  @override
  String get crmReasonTitle => 'عنوان السبب';

  @override
  String get crmReasonDescription => 'الوصف';

  @override
  String get crmReasonIcon => 'الأيقونة';

  @override
  String get crmReasonErrorAccent => 'تمييز كسبب خطأ';

  @override
  String get crmReasonAdded => 'تمت إضافة السبب';

  @override
  String get crmReasonUpdated => 'تم تحديث السبب';

  @override
  String get crmReasonDeleted => 'تم حذف السبب';

  @override
  String get crmDeleteReasonTitle => 'حذف السبب؟';

  @override
  String crmDeleteReasonBody(String title) {
    return 'إزالة \"$title\" من قائمة أسباب الحذف؟';
  }

  @override
  String get crmNoReasonsFound => 'لا توجد أسباب مطابقة لبحثك';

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
  String get viewAll => 'عرض الكل';

  @override
  String get performanceRankings => 'ترتيب الأداء';

  @override
  String get salesTeams => 'فرق المبيعات';

  @override
  String get quotes => 'عروض';

  @override
  String get logistics => 'اللوجستيات';

  @override
  String get yearly => 'سنوي';

  @override
  String get confirmed => 'مؤكد';

  @override
  String get partially => 'جزئي';

  @override
  String get fully => 'كامل';

  @override
  String get showLess => 'عرض أقل';
}
