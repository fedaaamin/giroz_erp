import 'package:flutter/widgets.dart';

/// Translates mock/seed English content when app locale is Arabic.
String mockL10n(BuildContext context, String value) {
  if (value.isEmpty) return value;
  if (Localizations.localeOf(context).languageCode != 'ar') return value;
  return mockAr(value);
}

String? mockL10nNullable(BuildContext context, String? value) {
  if (value == null) return null;
  return mockL10n(context, value);
}

List<String> mockL10nList(BuildContext context, List<String> values) =>
    values.map((v) => mockL10n(context, v)).toList(growable: false);

extension MockL10nStringX on String {
  String mock(BuildContext context) => mockL10n(context, this);
}

extension MockL10nNullableStringX on String? {
  String? mock(BuildContext context) => mockL10nNullable(context, this);
}

String mockAr(String value) {
  final exact = _exact[value];
  if (exact != null) return exact;

  final task = RegExp(r'^Task (\d+)$').firstMatch(value);
  if (task != null) return 'مهمة ${task[1]}';

  final sprint = RegExp(r'^Sprint item (\d+)$').firstMatch(value);
  if (sprint != null) return 'عنصر السبرنت ${sprint[1]}';

  final release = RegExp(r'^Release item (\d+)$').firstMatch(value);
  if (release != null) return 'عنصر الإصدار ${release[1]}';

  final sub = RegExp(r'^S(\d+)$').firstMatch(value);
  if (sub != null) return 'فرعية ${sub[1]}';

  if (value.endsWith(' - Present')) {
    final head = value.substring(0, value.length - ' - Present'.length);
    return '$head - الحالي';
  }

  return value;
}

const _exact = <String, String>{
  // People
  'Alex Thompson': 'أحمد حسن',
  'David Kim': 'داود كمال',
  'Sarah Jenkins': 'سارة إبراهيم',
  'Michael Chen': 'محمد حسن',
  'Elena Rodriguez': 'إيمان رضوان',
  'David Miller': 'داود محمود',
  'Khaled': 'خالد',
  'Admin': 'المسؤول',
  'Ahmed': 'أحمد',
  'Sarah': 'سارة',
  'Ahmed Hassan': 'أحمد حسن',
  'Yara Ali': 'يارا علي',
  'Sara Johnson': 'سارة علي',
  'Amira Rashid': 'أميرة راشد',
  'Dana Mahmoud': 'دانا محمود',
  'Alexander Vance': 'أحمد عادل',
  'Alexander Sterling Vance': 'أحمد عادل كامل',
  'Julian Thorne': 'خالد منصور',
  'Hana Mansour': 'هناء منصور',
  'Karim Adel': 'كريم عادل',
  'Maya Said': 'مايا سعيد',
  'Sara Nabil': 'سارة نبيل',
  'Omar Farid': 'عمر فريد',
  'Lina Haddad': 'لينا حداد',
  'Nour Saleh': 'نور صالح',
  'Rami Zenith': 'رامي زين',
  'Huda Peak': 'هدى فريد',
  'Youssef Peak': 'يوسف فريد',
  'Nour Hassan': 'نور حسن',
  'Omar Khaled': 'عمر خالد',
  'Layla Mansour': 'ليلى منصور',
  'Karim Nabil': 'كريم نبيل',
  'Omar Farouk': 'عمر فاروق',
  'Yousef Nabil': 'يوسف نبيل',
  'Lina Farouk': 'لينا فاروق',
  'Unassigned': 'غير معيّن',
  'New Employee': 'موظف جديد',

  // Companies
  'Giroz Website': 'موقع جيروز',
  'Tech Innovators': 'مبتكرو التقنية',
  'Zenith Corp': 'شركة زينيث',
  'Stellar Systems': 'أنظمة ستيلر',
  'Hamada Corp': 'شركة حمادة',
  'Al Noor Trading': 'التجارة النور',
  'Gulf Tech LLC': 'خليج تك',
  'Horizon Retail': 'هورايزون للتجزئة',
  'Global Solutions Inc': 'الحلول العالمية',
  'TechNova': 'تك نوفا',
  'Apex': 'أبيكس',
  'Coca Trading': 'كوكا للتجارة',
  'Giroz Holdings': 'جيروز القابضة',
  'Nile Retail': 'النيل للتجزئة',
  'Orbit Supplies': 'مدار للإمدادات',
  'Summit Corp': 'قمة كورب',
  'Desert Mart': 'سوق الصحراء',
  'Alpha Squad': 'فريق ألفا',
  'Nexus East': 'نكسس الشرق',
  'Gulf Stars': 'نجوم الخليج',
  'Coastal Unit': 'الوحدة الساحلية',
  'Metro Force': 'قوة المترو',
  'Desert Lions': 'أسود الصحراء',
  'Orbit Crew': 'طاقم المدار',
  'Summit Team': 'فريق القمة',
  'Global Solutions': 'الحلول العالمية',

  // Departments
  'Engineering': 'الهندسة',
  'Engineering Dept.': 'قسم الهندسة',
  'Engineering Department': 'قسم الهندسة',
  'Sales': 'المبيعات',
  'Sales & Growth': 'المبيعات والنمو',
  'Sales & Marketing': 'المبيعات والتسويق',
  'Operations': 'العمليات',
  'Global Operations': 'العمليات العالمية',
  'HR': 'الموارد البشرية',
  'People & Culture': 'الأفراد والثقافة',
  'Administration': 'الإدارة',
  'HR & Recruitment': 'الموارد البشرية والتوظيف',

  // Roles / positions
  'Senior Cloud Architect': 'كبير مهندسي السحابة',
  'Systems Engineer': 'مهندس أنظمة',
  'Lead Sales Executive': 'مسؤول مبيعات أول',
  'Operations Manager': 'مدير العمليات',
  'HR Business Partner': 'شريك أعمال الموارد البشرية',
  'HR Coordinator': 'منسق موارد بشرية',
  'Administrator': 'مسؤول النظام',
  'Full-time': 'دوام كامل',
  'Full-Time Permanent': 'دوام كامل دائم',
  'Completed': 'مكتمل',
  'Promotion': 'ترقية',
  'New Hire': 'تعيين جديد',

  // Statuses
  'Active': 'نشط',
  'On Leave': 'في إجازة',
  'Present': 'حاضر',
  'Late': 'متأخر',
  'Absent': 'غائب',
  'Pending': 'معلق',
  'Approved': 'مقبول',
  'Rejected': 'مرفوض',
  'Paid': 'مدفوع',
  'ACTIVE': 'نشط',
  'PENDING': 'معلق',
  'APPROVED': 'مقبول',

  // Leave / request types
  'Annual': 'سنوية',
  'Sick': 'مرضية',
  'Unpaid': 'بدون أجر',
  'Annual Leave': 'إجازة سنوية',
  'Salary Advance': 'سلفة راتب',
  'Visa Support Letter': 'خطاب دعم تأشيرة',
  'Family travel': 'سفر عائلي',
  'Medical appointment': 'موعد طبي',

  // HR request copy
  'Requesting 5 days for family vacation in the third week of October.':
      'طلب 5 أيام لإجازة عائلية في الأسبوع الثالث من أكتوبر.',
  'Emergency repair for home appliance. Approved by Finance Dept.':
      'إصلاح طارئ لجهاز منزلي. تمت الموافقة من قسم المالية.',
  'Personal travel to Europe. Request denied due to missing passport copy.':
      'سفر شخصي إلى أوروبا. رُفض الطلب بسبب نقص صورة جواز السفر.',
  'Oct 15 - Oct 20, 2023': '١٥ أكتوبر - ٢٠ أكتوبر ٢٠٢٣',
  '\$1,200.00 requested': 'مطلوب ١٬٢٠٠٫٠٠ \$',
  'Requested on Sept 28': 'طُلب في ٢٨ سبتمبر',

  // Priorities
  'Urgent': 'عاجل',
  'High': 'مرتفع',
  'Medium': 'متوسط',
  'Low': 'منخفض',

  // Task titles / descriptions
  'UI Implementation': 'تنفيذ الواجهة',
  'Setting up the project repository and main screen user interfaces.':
      'إعداد مستودع المشروع وواجهات الشاشات الرئيسية.',
  'Define folder structure': 'تحديد هيكل المجلدات',
  'Create src, assets, and components folders.':
      'إنشاء مجلدات src و assets و components.',
  'Initialize Git': 'تهيئة Git',
  'Set up .gitignore and first commit.':
      'إعداد ملف .gitignore وأول commit.',
  'Setup CI/CD': 'إعداد CI/CD',
  'Configure GitHub Actions workflow.':
      'ضبط سير عمل GitHub Actions.',
  'Designing initial wireframes.': 'تصميم الإطارات السلكية الأولية.',
  'User Flow Mapping': 'رسم تدفق المستخدم',
  'Sketch out navigation paths.': 'رسم مسارات التنقل.',
  'Low-fi Wireframes': 'إطارات سلكية منخفضة الدقة',
  'Create grayscale mockups.': 'إنشاء نماذج رمادية.',
  'Feedback round 1': 'جولة ملاحظات ١',
  'Present to product owner.': 'عرض على مالك المنتج.',
  'Moodboard creation': 'إنشاء لوحة الإلهام',
  'Inspiration for UI visuals.': 'إلهام لمظهر الواجهة.',
  'Style guide draft': 'مسودة دليل الأنماط',
  'Colors, typography and grid.': 'الألوان والخطوط والشبكة.',
  'User research interviews.': 'مقابلات بحث المستخدم.',
  'Recruit participants': 'استقطاب المشاركين',
  'Email potential interviewees.': 'مراسلة المرشحين للمقابلة.',
  'Draft script': 'مسودة النص',
  'Prepare interview questions.': 'تحضير أسئلة المقابلة.',
  'Competitor analysis.': 'تحليل المنافسين.',
  'Information architecture.': 'هندسة المعلومات.',
  'Queued work for June 6.': 'أعمال مجدولة لـ ٦ يونيو.',
  'Updating continuous documentation...': 'تحديث التوثيق المستمر...',
  'Finishing UI components...': 'إنهاء مكونات الواجهة...',
  'Client feedback session.': 'جلسة ملاحظات العميل.',
  'Accessibility audit.': 'مراجعة إمكانية الوصول.',
  'Final prototype review.': 'مراجعة النموذج الأولي النهائية.',
  'Queued work for June 20.': 'أعمال مجدولة لـ ٢٠ يونيو.',
  'Tomorrow': 'غداً',

  // Addresses / location
  'Cairo, Egypt': 'القاهرة، مصر',
  '12 Nile Corniche, Cairo, Egypt': '١٢ كورنيش النيل، القاهرة، مصر',
  '128 Smart Village, Giza, Egypt': '١٢٨ القرية الذكية، الجيزة، مصر',

  // Profile / docs
  'Employment_Contract.pdf': 'عقد_العمل.pdf',
  'ID_Passport_Copy.pdf': 'صورة_الهوية_جواز.pdf',
  'Degree_Certificate.pdf': 'شهادة_الدرجة.pdf',
  'Profile_Photo_HighRes.jpg': 'صورة_الملف_عالية_الجودة.jpg',
  'Mar 12, 2019 • 2.4 MB': '١٢ مارس ٢٠١٩ • ٢٫٤ م.ب',

  // CRM sources / reasons
  'Organic': 'عضوي',
  'Referral': 'إحالة',
  'LinkedIn': 'لينكدإن',
  'Direct': 'مباشر',
  'Website': 'الموقع',
  'Cold Call': 'اتصال بارد',
  'Expo': 'معرض',
  'High Price': 'سعر مرتفع',
  'Competitor': 'منافس',
  'No Response': 'لا رد',
  'Budget Constraints': 'قيود الميزانية',
  'Pricing clarification': 'توضيح التسعير',
  'Demo reschedule': 'إعادة جدولة العرض',
  'Contract review': 'مراجعة العقد',
  'Customer asked for seat-based pricing breakdown.':
      'العميل طلب تفصيلاً للتسعير حسب المقاعد.',
  'Prospect requested a new demo slot next week.':
      'العميل المحتمل طلب موعداً جديداً للعرض الأسبوع القادم.',
  'Legal review pending on enterprise agreement.':
      'مراجعة قانونية معلقة على اتفاقية المؤسسات.',
  'Open': 'مفتوح',
  'In Progress': 'قيد التنفيذ',
  'Closed': 'مغلق',

  // CRM deals / sales stock
  'ERP Suite License': 'ترخيص حزمة ERP',
  'Warehouse Expansion Deal': 'صفقة توسعة المستودع',
  'POS Rollout': 'طرح نقاط البيع',
  'Support Renewal': 'تجديد الدعم',
  'Industrial Compressor': 'ضاغط صناعي',
  'Hydraulic Hose 2m': 'خرطوم هيدروليك ٢م',
  'Standard Fitting Kit': 'طقم توصيلات قياسي',
  'Network Switch 24-Port': 'سويتش شبكة ٢٤ منفذ',
  'Cat6 Cable Box': 'علبة كابل Cat6',
  'POS Terminal Pro': 'جهاز نقاط بيع برو',
  'Receipt Paper Pack': 'عبوة ورق إيصالات',
  'Marine Anchor Rope': 'حبل مرساة بحرية',
  'Deck Cleat Set': 'طقم كلات سطح',
  'Strategy Workshop Pack': 'حزمة ورشة استراتيجية',
  'Consulting Hours': 'ساعات استشارات',
  'Industrial Sensor Kit': 'طقم حساسات صناعية',
  'Mounting Brackets': 'حوامل تثبيت',
  'ERP License Pack': 'حزمة ترخيص ERP',
  'Training Manuals': 'كتيبات تدريب',
  'POS Terminal': 'جهاز نقاط بيع',
  'A4 Paper Ream': 'رزمة ورق A4',
  'Ink Cartridge': 'خرطوشة حبر',
  'USB Hub': 'موزع USB',
  'Estimated value': 'القيمة التقديرية',
  'Cairo Main WH': 'مستودع القاهرة الرئيسي',
  'New Lead': 'عميل محتمل جديد',
  'New Project': 'مشروع جديد',
  'ERP Mobile Rollout': 'طرح تطبيق ERP للجوال',
  'CRM Pipeline Cleanup': 'تنظيف مسار CRM',
  'HR Attendance Sync': 'مزامنة حضور الموارد البشرية',
  'Wire sales mock repository': 'ربط مستودع مبيعات تجريبي',
  'Prepare leave approval flow': 'إعداد مسار اعتماد الإجازات',
  'Qualify inbound leads': 'تأهيل العملاء المحتملين الواردين',
  'Write localization keys': 'كتابة مفاتيح الترجمة',

  // Teams / misc
  'Lumina Workspace': 'مساحة لومينا',
  'GIROZ Workspace': 'مساحة جيروز',
  'ahmed c': 'أحمد ج',
  'Hello': 'مرحباً',
};
