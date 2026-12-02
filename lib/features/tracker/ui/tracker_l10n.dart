import 'package:flutter/widgets.dart';

class TrackerL10n {
  const TrackerL10n(this.locale);

  final Locale locale;

  /// Strings for the current app locale (ar/en).
  static TrackerL10n of(BuildContext context) =>
      TrackerL10n(Localizations.localeOf(context));

  bool get isAr => locale.languageCode == 'ar';

  String t(String ar, String en) => isAr ? ar : en;

  String get appName => t('فيلد فورس', 'Field Force');
  String get appTag => t('قوة البيع الميداني', 'Van sales field force');
  String get companyCode => t('كود الشركة', 'Company code');
  String get username => t('اسم المستخدم', 'Username');
  String get password => t('كلمة المرور', 'Password');
  String get login => t('تسجيل الدخول', 'Sign in');
  String get loginSubtitle => t(
    'أدخل بيانات المندوب أو المشرف',
    'Enter salesman or supervisor credentials',
  );
  String get demoHint => t('حسابات التجربة', 'Demo accounts');
  String get salesman => t('مندوب بيع', 'Van salesman');
  String get supervisor => t('مشرف', 'Supervisor');
  String get noConnection => t(
    'لا يوجد اتصال — لن يتم حفظ أي إجراء',
    'No connection — action not saved',
  );
  String get retry => t('إعادة المحاولة', 'Retry');
  String get lastSynced => t('آخر مزامنة', 'Last synced');
  String get syncNow => t('مزامنة الآن', 'Sync now');
  String get dayStart => t('بدء اليوم', 'Start day');
  String get mandatorySync => t('مزامنة بيانات اليوم', 'Today\'s data sync');
  String get attendance => t('تسجيل الحضور', 'Attendance check-in');
  String get vehicleChecklist => t('كشف المركبة', 'Vehicle checklist');
  String get loadOut => t('تأكيد التحميل', 'Load-out confirmation');
  String get home => t('الرئيسية', 'Home');
  String get journey => t('مسار الرحلة', 'Itinerary');
  String get buildItinerary => t('بناء المسار', 'Build itinerary');
  String get editItinerary =>
      t('تعديل مسار المندوب', 'Edit salesman itinerary');
  String get saveItinerary => t('حفظ المسار', 'Save itinerary');
  String get itinerarySaved => t(
    'تم حفظ مسار الرحلة وإشعار المندوب',
    'Itinerary saved and salesman notified',
  );
  String get addStop => t('إضافة توقف', 'Add stop');
  String get removeStop => t('إزالة', 'Remove');
  String get emptyItinerary => t(
    'لا توقفات بعد — اختر المنطقة والعميل',
    'No stops yet — pick area & customer',
  );
  String get itineraryPickHint => t(
    'اختر المندوب ومناطق أو أكثر والعملاء — المهام اختيارية لكل توقف',
    'Pick salesman, one or more areas and customers — tasks optional per stop',
  );
  String get optionalStopTasks => t(
    'مهام اختيارية — تقدر تحفظ المسار بدونها',
    'Optional — you can save the route without tasks',
  );
  String get areasRequired => t('المناطق *', 'Areas *');
  String get mustPickAreas => t('اختر منطقة أو أكثر', 'Pick one or more areas');
  String get pickAreasFirst =>
      t('اختر المناطق أولاً لعرض العملاء', 'Pick areas first to see customers');
  String get confirmAreas => t('تأكيد المناطق', 'Confirm areas');
  String get mustAddStop =>
      t('أضف عميلاً واحداً على الأقل', 'Add at least one customer');
  String get mustAddStopTasks => t(
    'أضف مهمة واحدةلى الأقل لكل توقف',
    'Add at least one task for every stop',
  );
  String itineraryVisitTask(String customer) =>
      t('زيارة · $customer', 'Visit · $customer');
  String get itineraryStops => t('توقفات المسار', 'Itinerary stops');
  String itineraryBuiltFor(int stops) =>
      t('مسار مبني · $stops توقف', 'Route built · $stops stops');
  String get openEditItinerary =>
      t('فتح وتعديل المسار', 'Open & edit itinerary');
  String get addMoreStopsHint => t(
    'اختَر عميلًا آخر لإضافة توقف جديد — تقدر تعدّل المسار في أي وقت',
    'Pick another customer to add a stop — you can edit anytime',
  );
  String get addAnotherStop => t('إضافة توقف آخر', 'Add another stop');
  String get stopAddedAddMore => t(
    'تم حفظ التوقف — اختَر عميلًا لإضافة توقف آخر أو احفظ المسار',
    'Stop saved — pick a customer to add another or save the route',
  );
  String get stopAlreadyOnRoute => t(
    'العميل موجود في المسار — عدّل مهامه من القائمة بالأسفل',
    'Customer already on route — edit tasks in the list below',
  );
  String get itineraryUpdatedPush => t(
    'المشرف حدّث مسار رحلتك — راجع التوقفات والمهام',
    'Supervisor updated your itinerary — check stops & tasks',
  );
  String get newItineraryBanner =>
      t('مسار جديد من المشرف', 'New route from supervisor');
  String get noSupervisorRouteYet => t(
    'لا مسار بعد — المشرف يحدد التوقفات من بناء المسار',
    'No route yet — supervisor sets stops via Build itinerary',
  );
  String get onRoute => t('في المسار', 'On route');
  String get routeOnlyVisitHint => t(
    'توقف مسار بدون مهام إلزامية — ابدأ الزيارة  متى كنت جاهز',
    'Route stop with no mandatory tasks — start the visit when ready',
  );
  String get routeStopCompleted => t('تم إنهاء التوقف', 'Stop completed');
  String get reorderHint =>
      t('استخدم الأسهم لإعادة الترتيب', 'Use arrows to reorder');
  String get stock => t('المخزون', 'Van stock');
  String get day => t('اليوم', 'Day');
  String get more => t('المزيد', 'More');
  String get welcomeName => t('مرحباً،', 'Welcome,');
  String get morningShift => t('الوردية الصباحية', 'Morning shift');
  String get attendanceStartDay =>
      t('تسجيل الحضور وبدء اليوم', 'Check in and start the day');
  String get attendanceDone => t('تم تسجيل الحضور', 'Attendance recorded');
  String get mustConfirmStock => t(
    'يجب تأكيد المخزون والتواجد داخل المستودع لبدء اليوم',
    'Confirm stock and be inside the warehouse to start the day',
  );
  String get qtyMustMatch => t(
    'الكمية الفعلية يجب تطابق كمية النظام لتأكيد الصنف',
    'Actual qty must match system qty to confirm the item',
  );
  String get totalProducts => t('إجمالي المنتجات', 'Total products');
  String get readyToLoad => t('جاهز للتحميل', 'Ready for loading');
  String get totalQty => t('إجمالي الكمية', 'Total quantity');
  String get cartons => t('كرتونة', 'cartons');
  String get skus => t('أصناف', 'SKUs');
  String get totalValue => t('القيمة الإجمالية', 'Total value');
  String get inspectStock =>
      t('فحص وتأكيد المخزون', 'Inspect and confirm stock');
  String get confirmStock => t('تأكيد المخزون', 'Confirm stock');
  String get underReview => t('قيد المراجعة', 'Under review');
  String get systemQty => t('الكمية بالنظام', 'System quantity');
  String get actualQty => t('الكمية الفعلية', 'Actual quantity');
  String get cairoEgypt => t('القاهرة، مصر', 'Cairo, Egypt');
  String get map => t('الخريطة', 'Map');
  String get kpis => t('الأداء', 'Performance');
  String get approvals => t('الموافقات', 'Approvals');
  String get checkIn => t('تسجيل الدخول للعميل', 'Check in');
  String get checkOut => t('إنهاء الزيارة', 'Check out');
  String get customer360 => t('ملف العميل', 'Customer 360');
  String get balance => t('الرصيد', 'Balance');
  String get creditLimit => t('حد الائتمان', 'Credit limit');
  String get aging => t('أعمار الديون', 'Aging');
  String get lastInvoices => t('آخر الفواتير', 'Last invoices');
  String get promotions => t('العروض', 'Promotions');
  String get newOrder => t('طلب جديد', 'New order');
  String get cart => t('السلة', 'Cart');
  String get confirmInvoice => t('تأكيد الفاتورة', 'Confirm invoice');
  String get collection => t('تحصيل', 'Collection');
  String get returns => t('مرتجعات', 'Returns');
  String get settlement => t('تسوية نهاية اليوم', 'Day-end settlement');
  String get cashInHand => t('النقد في اليد', 'Cash in hand');
  String get empSafe => t('الخزنة', 'Safe');
  String get empInventory => t('مخزون المندوب', 'Emp inventory');
  String get safeFromInvoices => t(
    'الخزنة من الفواتير النقدية والتحصيل النقدي',
    'Safe from cash invoices & cash collections',
  );
  String get safeCashInvoices => t('فواتير نقدية', 'Cash invoices');
  String get safeCashCollections =>
      t('تحصيل نقدي على الآجل', 'Cash collections on credit');
  String get safeEmpty =>
      t('لا مبالغ في الخزنة بعد', 'Nothing in the safe yet');
  String get collectionDetails => t('تفاصيل التحصيل', 'Collection details');
  String get latestInvoicesOnly => t('آخر الفواتير', 'Latest invoices');
  String safeMoreInvoices(int n) => t('+$n فاتورة أخرى', '+$n more invoices');
  String get emptyInventory =>
      t('لا مخزون لهذا المندوب', 'No inventory for this salesman');
  String get collectionFromInventory => t(
    'التحصيل من مبيعات المخزون الآجلة',
    'Collection from credit inventory sales',
  );
  String get inventorySold =>
      t('أصناف صُرفت من المخزون', 'Items issued from inventory');
  String get maxCollectable => t('أقصى تحصيل', 'Max collectable');
  String get noInventorySales => t(
    'لا مبيعات مخزون آجلة لهذا العميل',
    'No credit inventory sales for this customer',
  );
  String get overCollectable => t(
    'المبلغ أكبر من المستحق من المخزون',
    'Amount exceeds inventory collectable',
  );
  String get emptyInventorySold => t('لا أصناف مصروفة', 'No issued items');
  String get pickInvoiceForCollection =>
      t('الفاتورة (اختياري)', 'Invoice (optional)');
  String get mustPickInvoice =>
      t('يجب اختيار فاتورة أولاً', 'Pick an invoice first');
  String get remainingOnInvoice =>
      t('المتبقي على الفاتورة', 'Remaining on invoice');
  String get noOpenInvoices => t(
    'لا فواتير آجلة مفتوحة — تقدر تحصّل على رصيد العميل',
    'No open credit invoices — you can collect against customer balance',
  );
  String get collectionDependsOnInvoice => t(
    'الفاتورة اختيارية — تقدر تحصّل على رصيد العميل أو تربط التحصيل بفاتورة',
    'Invoice optional — collect against customer balance or link to an invoice',
  );
  String get noInvoiceOptional => t(
    'بدون فاتورة — على رصيد العميل',
    'No invoice — against customer balance',
  );
  String get youCollected => t('تم تحصيل', 'Collected');
  String get stillRemaining => t('المتبقي', 'Still remaining');
  String get collectionInSafe =>
      t('التحصيل النقدي دخل الخزنة', 'Cash collection added to safe');
  String get collectFromCustomer => t('تحصيل من عميل', 'Collect from customer');
  String get changeCustomer => t('تغيير العميل', 'Change customer');
  String get collectFromCustomerHint => t(
    'اختر عميلاً للتحصيل على رصيده أو فاتورة آجلة',
    'Pick a customer to collect against balance or a credit invoice',
  );
  String get customersWithDue =>
      t('عملاء عليهم مستحقات', 'Customers with dues');
  String get noCustomersWithDue => t(
    'لا عملاء عليهم رصيد مستحق حالياً',
    'No customers with outstanding balance',
  );
  String get print => t('طباعة', 'Print');
  String get downloadPdf => t('تحميل PDF', 'Download PDF');
  String get sharePdf => t('مشاركة PDF', 'Share PDF');
  String taxPct(String p) => t('الضريبة ($p%)', 'Tax ($p%)');
  String get pickQty => t('حدد الكمية أولاً', 'Set quantity first');
  String get approve => t('موافقة', 'Approve');
  String get reject => t('رفض', 'Reject');
  String get pending => t('قيد الانتظار', 'Pending');
  String get outsideGeofence => t(
    'خارج النطاق الجغرافي — سبب مطلوب',
    'Outside geofence — reason required',
  );
  String get mockGpsBlocked => t(
    'تم اكتشاف موقع وهمي — تم حظر الدخول وتنبيه المشرف',
    'Mock location detected — check-in blocked and supervisor alerted',
  );
  String get locationConsentTitle =>
      t('تتبع الموقع أثناء العمل', 'Location tracking while working');
  String get locationConsentBody => t(
    'لتسجيل الحضور والزيارات وحماية المسار، يجمع التطبيق موقعك فقط أثناء استخدامك للتطبيق وهو متصل. لن يعمل التتبع في الخلفية في هذه المرحلة. يتم ذلك وفق قانون حماية البيانات الشخصية (قانون 151 لسنة 2020).',
    'To record attendance, visits, and route protection, the app collects your location only while the app is in use and connected. Background tracking is not used in this phase. This complies with PDPL 151/2020.',
  );
  String get accept => t('موافق', 'Accept');
  String get pinTitle => t('رمز الدخول السريع', 'Session PIN');
  String get pinSetup =>
      t('عيّن رمزاً من 4 أرقام لهذا اليوم', 'Set a 4-digit PIN for today');
  String get pinEnter => t('أدخل رمز اليوم', 'Enter today\'s PIN');
  String get sortNearest => t('الأقرب أولاً', 'Nearest first');
  String get sortSequence => t('حسب التسلسل', 'By sequence');
  String get navigate => t('انتقال للخريطة', 'Navigate');
  String get directions => t('الاتجاهات', 'Directions');
  String get call => t('اتصال', 'Call');
  String get startVisit => t('بدء الزيارة', 'Start visit');
  String get continueVisit => t('متابعة الزيارة', 'Continue visit');
  String get startNewInvoice => t('بدء فاتورة جديدة', 'Start new invoice');
  String get salesPath => t('مسار المبيعات', 'Sales path');
  String get backToPath => t('العودة للمسار', 'Back to path');
  String get totalDebt => t('إجمالي المديونية', 'Total outstanding');
  String get purchaseVolume =>
      t('حجم المشتريات (أخر 3 أشهر)', 'Purchase volume (last 3 months)');
  String get latestInvoices => t('أحدث الفواتير', 'Latest invoices');
  String get txHistory => t('تاريخ المعاملات', 'Transaction history');
  String get lastVisits => t('آخر الزيارات', 'Last visits');
  String get viewAll => t('عرض الكل', 'View all');
  String get paid => t('مدفوع', 'Paid');
  String get hanging => t('معلق', 'Pending');
  String get backToJourney => t('العودة إلى مسار الرحلة', 'Back to journey');
  String get customerNo => t('رقم العميل', 'Customer no.');
  String get customer => t('العميل', 'Customer');
  String get activeStatus => t('نشط', 'Active');
  String get financialSummary => t('الملخص المالي', 'Financial summary');
  String get indebtedness => t('المديونية', 'Outstanding');
  String get lastPayment => t('تاريخ آخر دفعة', 'Last payment date');
  String get used => t('المستخدم', 'Used');
  String get remaining => t('المتبقي', 'Remaining');
  String get expected => t('المتوقع', 'Expected');
  String get counted => t('العدّ', 'Counted');
  String get declared => t('المصرّح', 'Declared');
  String get variance => t('الفارق', 'Variance');
  String get handoverCheques =>
      t('تسليم الشيكات للصندوق', 'Hand cheques to cashier');
  String get bankTransfers => t('تحويلات بنكية', 'Bank transfers');
  String get language => t('اللغة', 'Language');
  String get logout => t('تسجيل الخروج', 'Sign out');
  String get connected => t('متصل', 'Online');
  String get offline => t('غير متصل', 'Offline');
  String get searching =>
      t('بحث عن صنف أو باركود', 'Search product or barcode');
  String get searchProductHint =>
      t('البحث عن منتج، رمز، أو فئة...', 'Search product, SKU, or category...');
  String inStock(String n) => t('متوفر: $n', 'In stock: $n');
  String lowStockOf(String n) => t('مخزون منخفض: $n', 'Low stock: $n');
  String get addToCart => t('إضافة', 'Add');
  String issueInvoice(int n) =>
      t('إصدار الفاتورة ($n منتج)', 'Issue invoice ($n items)');
  String get addNewInvoice => t('إضافة فاتورة جديدة', 'Add new invoice');
  String get products => t('المنتجات', 'Products');
  String get addProduct => t('إضافة منتج', 'Add product');
  String get invoiceSummary => t('ملخص الفاتورة', 'Invoice summary');
  String get subtotal => t('الإجمالي الفرعي', 'Subtotal');
  String get tax => t('الضريبة', 'Tax');
  String get totalInclTax => t('الإجمالي (شاملاً الضريبة)', 'Total incl. tax');
  String get promoApplied =>
      t('تم تطبيق عرض ترويجي', 'Promotional offer applied');
  String get confirmPrint => t('تأكيد وطباعة', 'Confirm and print');
  String get price => t('السعر', 'Price');
  String get confirmFirst =>
      t('أكد الفاتورة أولاً', 'Confirm the invoice first');
  String get scanBarcode => t('مسح الباركود', 'Scan barcode');
  String get barcodeNotFound =>
      t('الصنف غير موجود في القائمة', 'Product not found');
  String barcodeAdded(String name) => t('تمت إضافة $name', 'Added $name');
  String get emptyCart => t('السلة فارغة', 'Cart is empty');
  String get creditOverride =>
      t('طلب تجاوز الائتمان', 'Request credit override');
  String get waitingSupervisor =>
      t('بانتظار رد المشرف', 'Waiting for supervisor');
  String get discountOverride =>
      t('طلب تخفيض أعلى من السقف', 'Discount override');
  String get invoicePosted =>
      t('تم ترحيل الفاتورة إلى النظام', 'Invoice posted to ERP');
  String get actionFailed => t('تعذّر الإجراء', 'Action failed');
  String get actionNotSaved =>
      t('لا يوجد اتصال — الإجراء لم يُحفظ', 'No connection — action not saved');
  String get loadConfirm => t(
    'تأكيد التحميل وترحيل التحويل المخزني',
    'Confirm load & post stock transfer',
  );
  String get liveStock => t('المخزون الحالي', 'On-hand stock');
  String get vanStockOverview =>
      t('نظرة عامة على مخزون الشاحنة', 'Van stock overview');
  String get totalItems => t('إجمالي العناصر', 'Total items');
  String get refillRequest => t('طلب إعادة تعبئة', 'Refill request');
  String get all => t('الكل', 'All');
  String get lowStockAlerts => t('تنبيهات انخفاض المخزون', 'Low stock alerts');
  String itemsBadge(int n) => t(n == 2 ? 'عنصرين' : '$n عناصر', '$n items');
  String get skuNo => t('رقم الصنف', 'SKU');
  String get remainingQty => t('متبقي', 'left');
  String get stockLevel => t('مستوى المخزون', 'Stock level');
  String get todayStockMove =>
      t('حركة المخزون اليوم', 'Inventory movement today');
  String soldInvoice(String no) =>
      t('تم بيع - فاتورة $no', 'Sold — invoice $no');
  String get loadedFromWh => t('تحميل من المستودع', 'Loaded from warehouse');
  String get warehouseGiza => t('مستودع الجيزة', 'Giza warehouse');
  String get fullAssortment => t('تشكيلة كاملة', 'Full assortment');
  String get saleable => t('قابل للبيع', 'Saleable');
  String get quarantine => t('حجر', 'Quarantine');
  String get teamMap => t('مواقع الفريق الآن', 'Live team map');
  String get inbox => t('صندوق الموافقات', 'Approval inbox');
  String get noApprovals => t('لا توجد طلبات معلّقة', 'No pending requests');
  String get reason => t('السبب', 'Reason');
  String get cancel => t('إلغاء', 'Cancel');
  String get save => t('حفظ', 'Save');
  String get continueLabel => t('متابعة', 'Continue');
  String get skip => t('تخطي', 'Skip');
  String get required => t('مطلوب', 'Required');
  String get lastVisit => t('آخر زيارة', 'Last visit');
  String get lastOrder => t('آخر طلب', 'Last order');
  String get distance => t('المسافة', 'Distance');
  String get outstanding => t('المستحق', 'Outstanding');
  String get topOutstanding => t('أعلى مديونية', 'Top outstanding');
  String get visits => t('الزيارات', 'Visits');
  String get invoices => t('الفواتير', 'Invoices');
  String get collections => t('التحصيلات', 'Collections');
  String get coverage => t('التغطية', 'Coverage');
  String get cash => t('نقدي', 'Cash');
  String get credit => t('آجل', 'Credit');
  String get cheque => t('شيك', 'Cheque');
  String get bankTransfer => t('تحويل بنكي', 'Bank transfer');
  String get onAccount => t('على الحساب', 'On account');
  String get partial => t('تحصيل جزئي', 'Partial');
  String get gross => t('الإجمالي', 'Gross');
  String get discount => t('الخصم', 'Discount');
  String get vat => t('ض.ق.م', 'VAT');
  String get net => t('الصافي', 'Net');
  String get postOrderBalance => t('الرصيد بعد الفاتورة', 'Post-order balance');
  String get note => t('ملاحظة', 'Note');
  String get reprint => t('إعادة طباعة', 'Reprint');
  String get cancelInvoice => t('إلغاء الفاتورة', 'Cancel invoice');
  String get againstInvoice => t('مقابل فاتورة', 'Against invoice');
  String get disposition => t('التصرف', 'Disposition');
  String get chequeNo => t('رقم الشيك', 'Cheque number');
  String get bank => t('البنك', 'Bank');
  String get dueDate => t('تاريخ الاستحقاق', 'Due date');
  String get photoAttached => t('تم إرفاق صورة', 'Photo attached');
  String get attachPhoto => t('إرفاق صورة الشيك', 'Attach cheque photo');
  String get takePhoto => t('التقاط صورة', 'Take photo');
  String get uploadFile => t('رفع ملف', 'Upload file');
  String get fileAttached => t('تم إرفاق الملف', 'File attached');
  String get reference => t('المرجع', 'Reference');
  String get settleDay => t('إقفال اليوم', 'Close the day');
  String get waitingCashier =>
      t('بانتظار تأكيد الصندوق', 'Awaiting cashier confirmation');
  String get handedOver => t('تم التسليم', 'Handed over');
  String get matched => t('مطابق', 'Matched');
  String get unmatched => t('غير مطابق', 'Unmatched');
  String get manualMatch => t('مطابقة يدوية', 'Manual match');
  String get locationOff => t(
    'خدمات الموقع مغلقة — لا يمكن تسجيل الدخول',
    'Location services off — check-in rejected',
  );
  String get visitImmutable =>
      t('الزيارة مغلقة ولا يمكن تعديلها', 'Visit is closed and immutable');
  String get deviceBound =>
      t('الجهاز مرتبط بهذا المستخدم', 'Device bound to this user');
  String get demoOffline => t('محاكاة انقطاع الشبكة', 'Simulate offline');
  String get demoMockGps => t('محاكاة موقع وهمي', 'Simulate mock GPS');
  String get autoApproveDemo =>
      t('محاكاة موافقة المشرف', 'Simulate supervisor approval');
  String get battery => t('البطارية', 'Battery');
  String get network => t('الشبكة', 'Network');
  String get accuracy => t('الدقة', 'Accuracy');
  String get tasks => t('مهام الزيارة', 'Visit tasks');
  String get assignedTasks => t('المهام', 'Tasks');
  String get myTasks => t('مهامي', 'My tasks');
  String get newTaskNotification => t('مهمة جديدة', 'New task');
  String get taskStop => t('مهمة', 'Task');
  String get openTaskCustomer =>
      t('افتح العميل للمهمة', 'Open customer for task');
  String get navTasks => t('المهام', 'Tasks');
  String get addTask => t('إضافة مهمة', 'Add task');
  String get addTaskForMyself => t('مهمة', 'Task for myself');
  String get selfTaskHint => t(
    'اختر من عملائك المتاحين أو أضف عميلاً جديداً ثم حدّد بنود المهمة',
    'Pick from your available customers or add a new one, then set checklist items',
  );
  String get selfAssignAsTask => t('إضافة مهمة', 'Add task');
  String get selfAssignAsVisit => t('زيارة', 'Will be a visit');
  String get selfVisitHint => t(
    'زيارة مسار بدون مهام إلزامية — احفظ مباشرة بعد اختيار العميل',
    'Route visit with no mandatory tasks — save after picking the customer',
  );
  String get selfVisitAdded =>
      t('تم إضافة الزيارة لنفسك', 'Visit added for yourself');
  String get myAvailableCustomers =>
      t('عملائي المتاحون', 'My available customers');
  String get addNewCustomer => t('إضافة عميل جديد', 'Add new customer');
  String get selfTaskAdded =>
      t('تم إضافة المهمة لنفسك', 'Task added for yourself');
  String get areaOptionalFilter => t('المنطقة (فلتر)', 'Area (filter)');
  String get allAreas => t('كل المناطق', 'All areas');
  String get taskChecklist => t('قائمة المهام', 'Task Checklist');
  String get addChecklistTask => t('إضافة مهمة للقائمة', 'Add checklist task');
  String get addTaskItem => t('أضف بند مهمة', 'Add a task item');
  String get mustAddChecklist => t(
    'أضف بنداً واحداً على الأقل للقائمة',
    'Add at least one checklist item',
  );
  String get taskItemDetail => t('التفاصيل', 'Details');
  String get taskDetailsHint =>
      t('تفاصيل اختيارية للمهمة', 'Optional task details');
  String get taskRequirementLabel => t('متطلب المهمة', 'Task requirement');
  String get taskRequirementNone => t('بدون', 'None');
  String get taskRequirementPhoto => t('صورة', 'Photo');
  String get taskRequirementDocument => t('مستند', 'Document');
  String get taskRequirementShelf => t('جرد رف', 'Shelf check');
  String get taskQuickSuggestions => t('اقتراحات سريعة', 'Quick suggestions');
  String get taskTitleRequired =>
      t('عنوان المهمة مطلوب', 'Task title is required');
  String get taskPriority => t('الأولوية', 'Priority');
  String get choosePriority => t('اختر الأولوية', 'Choose priority');
  String get priorityHigh => t('عالية', 'High');
  String get priorityMedium => t('متوسطة', 'Medium');
  String get priorityLow => t('منخفضة', 'Low');
  String get taskDate => t('التاريخ', 'Date');
  String get pickTaskDate => t('اختر تاريخ المهمة', 'Pick task date');
  String get mustPickDate => t('اختر تاريخ المهمة', 'Please pick a date');
  String get taskTime => t('الوقت', 'Time');
  String get pickTaskTime => t('اختر وقت المهمة', 'Pick task time');
  String get taskDateTime => t('التاريخ والوقت', 'Date & time');
  String get customTask => t('مهمة مخصصة', 'Custom task');
  String get mustPickTime => t('اختر وقت المهمة', 'Please pick a time');
  String get pickSalesman => t('اختر المندوب', 'Choose salesman');
  String get salesmanRequired => t('المندوب *', 'Salesman *');
  String get area => t('المنطقة', 'Area');
  String get areaRequired => t('المنطقة *', 'Area *');
  String get areaOptional => t('المنطقة (اختياري)', 'Area (optional)');
  String get customerOptional => t('العميل (اختياري)', 'Customer (optional)');
  String get customerRequired => t('العميل *', 'Customer *');
  String get mapOptional =>
      t('الموقع على الخريطة (اختياري)', 'Map location (optional)');
  String get pickAreaFirst => t(
    'اختر المنطقة أولاً لعرض العملاء',
    'Pick an area first to see customers',
  );
  String get mustPickArea => t('اختر المنطقة', 'Please select an area');
  String get mustPickCustomer => t('اختر العميل', 'Please select a customer');
  String get clearSelection => t('مسح', 'Clear');
  String get tapMapHint => t(
    'اضغط علامة عميل لاختياره، أو الخريطة لتحديد موقع',
    'Tap a customer pin to select, or the map to set a location',
  );
  String get expandMap => t('توسيع الخريطة', 'Expand map');
  String get pickCustomerOnMap =>
      t('اختر عميلاً من الخريطة', 'Pick a customer on the map');
  String get saveTask => t('حفظ المهمة', 'Save task');
  String get taskTitle => t('عنوان المهمة', 'Task title');
  String get taskAdded =>
      t('تم إسناد المهمة للمندوب', 'Task assigned to salesman');
  String get taskKind => t('نوع المهمة', 'Task type');
  String get taskKindCheck => t('مهمة عامة', 'General task');
  String get taskKindShelf => t('جرد رفوف', 'Shelf check');
  String get taskKindPhoto => t('تصوير', 'Photo');
  String get taskKindFile => t('رفع ملف', 'File upload');
  String get noAssignedTasks => t('لا توجد مهام مسندة', 'No assigned tasks');
  String get completeTasks => t(
    'أكمل المهام الإلزامية قبل إنهاء الزيارة',
    'Complete mandatory tasks before check-out',
  );
  String get category => t('التصنيف', 'Category');
  String get barcode => t('باركود', 'Barcode');
  String get lastOrderFill => t('تعبئة من آخر طلب', 'Fill from last order');
  String get uom => t('وحدة القياس', 'UoM');
  String get available => t('المتاح', 'Available');
  String get overStock =>
      t('الكمية أكبر من مخزون العربية', 'Qty exceeds van stock');
  String get invoiceType => t('نوع الفاتورة', 'Invoice type');
  String get paymentMethod => t('طريقة الدفع', 'Payment method');
  String get cashInvoice => t('فاتورة نقدية', 'Cash invoice');
  String get creditInvoice => t('فاتورة آجلة', 'Credit invoice');
  String get receipt => t('إيصال', 'Receipt');
  String get amount => t('المبلغ', 'Amount');
  String get returnReason => t('سبب المرتجع', 'Return reason');
  String get damaged => t('تالف', 'Damaged');
  String get expired => t('منتهي الصلاحية', 'Expired');
  String get wrongItem => t('صنف خطأ', 'Wrong item');
  String get unsold => t('عدم بيع', 'Unsold');
  String get customerRefused => t('رفض العميل', 'Customer refused');
  String get collectionDayTitle =>
      t('التحصيل وتصفية نهاية اليوم', 'Collection & end-of-day settlement');
  String get collectionDayHint => t(
    'قم بمراجعة وإدخال المبالغ المحصلة والمردودات لإغلاق يوم العمل.',
    'Review collected amounts and returns to close the workday.',
  );
  String get collectedAmounts => t('المبالغ المحصلة', 'Collected amounts');
  String get collectedAmount => t('المبلغ المحصّل', 'Collected amount');
  String get addCollectionLine =>
      t('إضافة تحصيل فاتورة', 'Add invoice collection');
  String get settlementCollectHint => t(
    'اختر الفاتورة من القائمة ثم اكتب المبلغ المحصّل وطريقة الدفع',
    'Pick invoice from the list, then enter collected amount and payment method',
  );
  String get cashEgp => t('كاش (EGP)', 'Cash (EGP)');
  String get chequesEgp => t('شيكات (EGP)', 'Cheques (EGP)');
  String get bankTransferEgp => t('تحويل بنكي (EGP)', 'Bank transfer (EGP)');
  String get returnsAndDamage =>
      t('المردودات والتوالف', 'Returns and damaged items');
  String get selectItem => t('اختر الصنف', 'Select item');
  String get qty => t('الكمية', 'Quantity');
  String qtyWithUnit(String n) => t('$n كرتونة', '$n cartons');
  String qtyOfProduct(String n) => t('منه $n كرتونة', '$n cartons of it');
  String swapQtyLabel(String n) => n;
  String get invoiceLines => t('أصناف الفاتورة', 'Invoice items');
  String get colItemName => t('اسم الصنف', 'Item name');
  String get colQty => t('العدد', 'Qty');
  String get colAmount => t('المبلغ', 'Amount');
  String get addAnotherItem => t('إضافة صنف آخر', 'Add another item');
  String get settlementSummary => t('ملخص التصفية', 'Settlement summary');
  String get expectedTotal =>
      t('إجمالي المتوقع (حسب النظام)', 'Expected total (system)');
  String get actualCollected => t('إجمالي المحصل (الفعلي)', 'Actual collected');
  String get difference =>
      t('الفرق (العجز/الزيادة)', 'Difference (short/over)');
  String get settleAndSend =>
      t('تصفية اليوم وإرسال البيانات', 'Settle today and send data');
  String get endDay => t('تسجيل إنهاء اليوم', 'End day (check-out)');
  String get mustCollectFirst => t(
    'يجب التحصيل أولاً قبل إنهاء اليوم',
    'Collect first before ending the day',
  );
  String get varianceReason => t('سبب الفروقات', 'Variance reason');
  String get confirmSettlement =>
      t('إرسال التسوية للصندوق', 'Submit settlement to cashier');
  String get dayClosed => t('تم إقفال اليوم', 'Day closed');
  String get cannotStartDay => t(
    'تعذرت المزامنة — لا يمكن بدء اليوم بدون اتصال',
    'Sync failed — the day cannot start without a connection',
  );
  String get loadFailed => t(
    'فشل ترحيل التحويل المخزني — التحميل غير مؤكد',
    'Stock transfer failed — load not confirmed',
  );
  String get invoiceFailed =>
      t('فشل ترحيل الفاتورة — لم تُحفظ', 'Invoice posting failed — not saved');
  String get pinMismatch => t('الرمز غير صحيح', 'Incorrect PIN');
  String get invalidLogin =>
      t('بيانات الدخول غير صحيحة', 'Invalid credentials');
  String get deviceMismatch =>
      t('هذا المستخدم مرتبط بجهاز آخر', 'This user is bound to another device');
  String get consentRequired =>
      t('الموافقة مطلوبة للمتابعة', 'Consent is required to continue');
  String get english => 'English';
  String get arabic => 'العربية';
  String get settings => t('الإعدادات', 'Settings');
  String get profile => t('الملف', 'Profile');
  String get phone => t('الهاتف', 'Phone');
  String get role => t('الدور', 'Role');
  String get permissions => t('الصلاحيات', 'Permissions');
  String get deviceId => t('معرّف الجهاز', 'Device ID');
  String get noProfileData => t('لا توجد بيانات للملف', 'No profile data');
  String get todayPlan => t('خطة اليوم', 'Today\'s plan');
  String get done => t('منجز', 'Done');
  String get inVisit => t('في زيارة', 'In visit');
  String get planned => t('مخطط', 'Planned');
  String get idle => t('متوقف', 'Idle');
  String get traveling => t('في الطريق', 'Traveling');
  String get visiting => t('يزور عميلاً', 'Visiting');
  String get lastUpdated => t('آخر تحديث', 'Last updated');
  String get team => t('الفريق', 'Team');
  String get requestContext => t('تفاصيل الطلب', 'Request context');
  String get rejectReason => t('سبب الرفض', 'Rejection reason');
  String get approved => t('تمت الموافقة', 'Approved');
  String get rejected => t('مرفوض', 'Rejected');
  String get creditNote => t('إشعار دائن', 'Credit note');
  String get lineByLine => t('تأكيد كل صنف', 'Confirm each line');
  String get confirmAll => t('تأكيد الكل كما هو', 'Confirm all as loaded');
  String get selectAllStock => t('تحديد الكل', 'Select all');
  String get deselectAllStock => t('إلغاء تحديد الكل', 'Deselect all');
  String get qtyEditableHint => t('اكتب الكمية', 'Enter qty');
  String get onHand => t('رصيد العربية', 'Van on-hand');
  String get checklistTires => t('الإطارات والضغط', 'Tires & pressure');
  String get checklistLights => t('الأنوار والإشارات', 'Lights & signals');
  String get checklistCooling => t('التبريد (إن وُجد)', 'Cooling (if any)');
  String get checklistClean => t('نظافة الصندوق', 'Cargo cleanliness');
  String get checklistDocs => t('رخصة ووثائق المركبة', 'Vehicle documents');
  String get allChecked => t('تم الكشف', 'Checked');
  String get captureGps => t('تثبيت الموقع', 'Stamp GPS');
  String get syncCustomers => t('العملاء', 'Customers');
  String get syncProducts => t('الأصناف', 'Products');
  String get syncPrices => t('قوائم الأسعار', 'Price lists');
  String get syncJourney => t('خطة الرحلة', 'Journey plan');
  String get syncStock => t('مخزون العربية', 'Van stock');
  String get syncPromos => t('العروض', 'Promotions');
  String get startSelling => t('ابدأ المسار', 'Start the route');
  String get mustLoadFirst =>
      t('أكد التحميل قبل إصدار فواتير', 'Confirm load-out before invoicing');
  String get outsideReasonHint =>
      t('اكتب سبب الزيارة خارج النطاق', 'Enter reason for off-geofence visit');
  String get laterCollection => t('تحصيل لاحقاً', 'Collect later');
  String get receiptNo => t('رقم الإيصال', 'Receipt no.');
  String get invoiceNo => t('رقم الفاتورة', 'Invoice no.');
  String get trn => t('الرقم الضريبي', 'TRN');
  String get registerNewCustomer => t('تسجيل عميل جديد', 'Register new outlet');
  String get outletName => t('اسم العميل *', 'Outlet name *');
  String get outletNameEn => t('الاسم بالإنجليزية', 'Name in English');
  String get contactPerson => t('اسم المسؤول', 'Contact person');
  String get altPhone => t('هاتف بديل', 'Alternate phone');
  String get landmark => t('علامة مميزة / أقرب معلم', 'Landmark');
  String get channel => t('القناة', 'Channel');
  String get channelRetail => t('تجزئة', 'Retail');
  String get channelKiosk => t('كشك', 'Kiosk');
  String get channelWholesale => t('جملة', 'Wholesale');
  String get requestedCredit =>
      t('حد الائتمان المطلوب', 'Requested credit limit');
  String get customerNotes => t('ملاحظات', 'Notes');
  String get customerVisitTasks =>
      t('مهام الزيارة عند العميل', 'Visit tasks at outlet');
  String get customerVisitTasksHint => t(
    'اختَر أو اكتب المهام الممكن تنفيذها عند هذا العميل',
    'Pick or write tasks that can be done at this outlet',
  );
  String get addCustomTask => t('مهمة مخصصة', 'Custom task');
  String get customTaskTitle => t('عنوان المهمة', 'Task title');
  String get captureLocation =>
      t('التقاط الموقع الحالي', 'Capture current location');
  String get locationCaptured => t('تم التقاط الموقع', 'Location captured');
  String get sendToSupervisor => t('إرسال للمشرف', 'Send to supervisor');
  String get newCustomerHint => t(
    'يُرسل الطلب للمشرف. بعد الموافقة يظهر العميل في خطة اليوم.',
    'Sent to the supervisor. After approval the outlet appears on today\'s plan.',
  );
  String get basicDetails => t('بيانات أساسية', 'Basic details');
  String get locationDetails => t('الموقع والعنوان', 'Location & address');
  String get commercialDetails => t('بيانات تجارية', 'Commercial details');
  String get mustEnterNamePhoneAddress =>
      t('أدخل الاسم والهاتف والعنوان', 'Enter name, phone and address');
  String get printCount => t('عدد الطبعات', 'Print count');
  String get shareWhatsapp => t('مشاركة واتساب', 'Share via WhatsApp');
  String get demoBanner => t(
    'وضع تجريبي — البيانات محلية حتى ربط الـ API',
    'Demo mode — local data until the API is connected',
  );
  String get staleData => t('قد تكون البيانات غير محدّثة', 'Data may be stale');
  String get cashExpected => t('النقد المتوقع', 'Expected cash');
  String get stockOk => t('المخزون مطابق', 'Stock matches');
  String get chequesToday => t('شيكات اليوم', 'Today\'s cheques');
  String get transfersToday => t('تحويلات اليوم', 'Today\'s transfers');
  String get submitToCashier => t('إرسال للصندوق', 'Send to cashier');
  String get cashierPosted =>
      t('رحّل الصندوق الإيصال', 'Cashier posted the voucher');
  String get remainingCredit => t('الائتمان المتاح', 'Available credit');
  String get overLimitBy => t('التجاوز', 'Over by');
  String get requestSent =>
      t('تم إرسال الطلب للمشرف', 'Request sent to supervisor');
  String get stillPending => t(
    'الطلب معلّق — يمكنك الانتقال لعميل آخر والعودة لاحقاً',
    'Request pending — you can visit another customer and return later',
  );
  String get continueRoute => t('متابعة المسار', 'Continue route');
  String get priceList => t('قائمة الأسعار', 'Price list');
  String get visitHistory => t('سجل الزيارات', 'Visit history');
  String get returnsHistory => t('المرتجعات', 'Returns');
  String get reviewBalance =>
      t('مراجعة رصيد العميل', 'Review customer balance');
  String get confirmAvailability =>
      t('تأكيد توفر الأصناف', 'Confirm item availability');
  String get demoAutoApproveIn =>
      t('موافقة تجريبية خلال ثوانٍ', 'Demo auto-approve in seconds');
  String get salesmanDetails => t('تفاصيل المندوب', 'Salesman details');
  String get completedVisits => t('زيارات مكتملة', 'Completed visits');
  String get remainingVisits => t('زيارات متبقية', 'Remaining visits');
  String get soldToday => t('مبيعات اليوم', 'Sold today');
  String get teamTotal => t('إجمالي أداء الفريق', 'Team total performance');
  String get salesmen => t('المندوبين', 'Salesmen');
  String get nowAt => t('الآن عند', 'Now at');
  String get appSettings => t('إعدادات التطبيق', 'App settings');
  String get appearance => t('المظهر', 'Theme');
  String get lightTheme => t('فاتح (Light)', 'Light');
  String get darkTheme => t('داكن (Dark)', 'Dark');
  String get darkMode => t('الوضع الداكن', 'Dark mode');
  String get notifications => t('الإشعارات', 'Notifications');
  String get noNotifications => t('لا إشعارات', 'No notifications');
  String get markAllRead => t('تعليمليم الكل كمقروء', 'Mark all read');
  String get replacementItems => t('أصناف استبدال', 'Replacement items');
  String get replacement => t('استبدال', 'Replacement');
  String get replacementHint => t(
    'اختر الفاتورة ثم الصنف المراد استبداله والصنف البديل — فرق السعر يظهر في الإجمالي ويُعدَّل على نفس الفاتورة',
    'Pick invoice, then item to replace and the substitute — price difference updates the same invoice total',
  );
  String get replaceFromInvoice =>
      t('استبدال من فاتورة', 'Replace from invoice');
  String get replaceOutItem => t('الصنف المستبدل', 'Item to replace');
  String get replaceInItem => t('الصنف البديل', 'Replacement item');
  String get priceDiff => t('فرق السعر', 'Price difference');
  String get sameInvoiceNote => t(
    'يُحدَّث على نفس الفاتورة — بدون فاتورة جديدة',
    'Updates the same invoice — no new invoice',
  );
  String get addSwapLine => t('إضافة سطر استبدال', 'Add swap line');
  String get confirmReplacement => t('تأكيد الاستبدال', 'Confirm replacement');
  String get noInvoiceLines =>
      t('لا أصناف على هذه الفاتورة', 'No lines on this invoice');
  String get returnItems => t('أصناف مرتجعة', 'Return items');
  String get fieldOps => t('استبدال ومرتجعات', 'Replacements & returns');
  String get noFieldOps => t(
    'لا أصناف استبدال أو مرتجعات حالياً',
    'No replacement or return items now',
  );
  String get relatedCustomer => t('العميل', 'Customer');
  String get syncData => t('مزامنة البيانات', 'Sync data');
  String lastSyncToday(String t) =>
      this.t('آخر مزامنة: اليوم، $t', 'Last sync: today, $t');
  String get helpCenter => t('مركز المساعدة', 'Help center');
  String get contactSupervisor => t('اتصل بالمشرف', 'Contact supervisor');
  String get helpSoon => t('مركز المساعدة قريباً', 'Help center coming soon');
  String get notificationsSheet => t('التنبيهات', 'Notifications');
  String get noAlerts => t('لا تنبيهات', 'No notifications');
  String get btThermalPrint =>
      t('طباعة بلوتوث حرارية', 'Bluetooth thermal print');
  String get printerConnected => t('متصلة', 'Connected');
  String get tapToConnect => t('اضغط للاتصال', 'Tap to connect');
  String get sentToThermalPrinter => t(
    'تم الإرسال للطابعة الحرارية (تجريبي)',
    'Sent to thermal printer (demo)',
  );
  String get forceLogoutSalesman =>
      t('إنهاء جلسة المندوب عن بُعد', 'Force-logout salesman');
  String get forceLogoutDone =>
      t('تم طلب إنهاء جلسة المندوب', 'Salesman session will end on next check');
  String get forceLogoutSubtitle =>
      t('أحمد محمود — يُغلق خلال ثوانٍ', 'Ahmed Mahmoud — ends within seconds');
  String get lastSessionCheck => t('آخر تحقق من الجلسة', 'Last session check');
  String get approvalNewCustomer => t('عميل جديد', 'New customer');
  String get approvalReturn => t('مرتجع', 'Return');
  String get approvalCredit => t('تجاوز ائتمان', 'Credit override');
  String get approvalDiscount => t('خصم', 'Discount');
  String get salesOrderLabel => t('أمر البيع', 'Sales order');
  String get bluetoothPrint => t('طباعة بلوتوث', 'Bluetooth print');
  String get attachProofHint => t(
    'كاميرا أو اختيار صورة — إن تعذّر تُسجَّل كمرفق تجريبي',
    'Camera or gallery — falls back to a demo attachment',
  );
  String get returnInvoiceHint => t(
    'يمكنك الإرجاع مقابل فاتورة اليوم أو فاتورة سابقة للعميل.',
    'You can return against today\'s invoice or a prior customer invoice.',
  );
  String get simulateOtherDevice =>
      t('محاكاة جهاز آخر (ربط الجهاز)', 'Simulate another device');
  String get unlockBiometrics =>
      t('افتح التطبيق بالبصمة أو الوجه', 'Unlock with biometrics');
  String get biometricsOrPin =>
      t('بصمة / وجه — أو أدخل الرقم السري', 'Biometrics — or enter PIN');
  String get cameraUnavailableDesktop => t(
    'الكاميرا غير متاحة على ويندوز. اكتب الباركود تحت.',
    'Camera unavailable on desktop. Type the barcode below.',
  );
  String get cameraUnavailable => t(
    'الكاميرا غير متاحة. اكتب الباركود تحت.',
    'Camera unavailable. Type the barcode below.',
  );
  String get typeBarcodeHint =>
      t('أو اكتب الباركود / SKU', 'Or type barcode / SKU');
  String get addressLabel => t('العنوان', 'Address');
  String get currencyPrefix => t('ج.م ', 'EGP ');
  String get fieldCancelReason => t('إلغاء من الحقل', 'Cancelled from field');
}
