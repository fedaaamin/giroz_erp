import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';

/// Field-sales checklist templates (adapted from Giroz manager create-task).
class TaskTemplateItem {
  const TaskTemplateItem({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.detailEn,
    required this.detailAr,
    this.kind = VisitTaskKind.check,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final String detailEn;
  final String detailAr;
  final VisitTaskKind kind;

  String title(bool isAr) => isAr ? titleAr : titleEn;
  String detail(bool isAr) => isAr ? detailAr : detailEn;
}

class TaskTemplates {
  TaskTemplates._();

  static const List<TaskTemplateItem> sales = [
    TaskTemplateItem(
      id: 'shelf_photo',
      titleEn: 'Before and after shelf photo',
      titleAr: 'تصوير الرف قبل وبعد',
      detailEn: 'Take a clear photo of the shelf before restocking and after.',
      detailAr: 'التقط صورة واضحة للرف قبل الترتيب وبعده.',
      kind: VisitTaskKind.photo,
    ),
    TaskTemplateItem(
      id: 'inventory',
      titleEn: 'Inventory check',
      titleAr: 'جرد البضائع',
      detailEn: 'Count stock on the shelf and report missing SKUs.',
      detailAr: 'عدّ البضاعة على الرف وسجّل الأصناف الناقصة.',
      kind: VisitTaskKind.shelf,
    ),
    TaskTemplateItem(
      id: 'payment',
      titleEn: 'Payment collection',
      titleAr: 'تحصيل المبلغ',
      detailEn: 'Collect cash or card payment at the site.',
      detailAr: 'حصّل المبلغ نقداً أو بالبطاقة في الموقع.',
    ),
    TaskTemplateItem(
      id: 'receipt',
      titleEn: 'Print collection receipt',
      titleAr: 'طباعة إيصال التحصيل',
      detailEn: 'Print and hand the receipt to the client.',
      detailAr: 'اطبع الإيصال وسلّمه للعميل.',
      kind: VisitTaskKind.file,
    ),
    TaskTemplateItem(
      id: 'invoice',
      titleEn: 'Generate sales invoice',
      titleAr: 'إنشاء فاتورة مبيعات',
      detailEn: 'Create a new invoice for the visit.',
      detailAr: 'أنشئ فاتورة جديدة لهذه الزيارة.',
    ),
    TaskTemplateItem(
      id: 'new_order',
      titleEn: 'Record new order',
      titleAr: 'تسجيل طلبية جديدة',
      detailEn: 'Log any new order requested by the client.',
      detailAr: 'سجّل أي طلبية جديدة من العميل.',
    ),
    TaskTemplateItem(
      id: 'replacement_items',
      titleEn: 'Replacement items',
      titleAr: 'أصناف استبدال',
      detailEn:
          'Exchange damaged or wrong items with the customer and log SKUs.',
      detailAr: 'استبدل الأصناف التالفة أو الخاطئة لدى العميل وسجّل الأصناف.',
      kind: VisitTaskKind.shelf,
    ),
    TaskTemplateItem(
      id: 'return_items',
      titleEn: 'Return items',
      titleAr: 'أصناف مرتجعة',
      detailEn:
          'Collect returned goods, reason, and quantities from the outlet.',
      detailAr: 'استلم المرتجعات مع السبب والكميات من نقطة البيع.',
      kind: VisitTaskKind.file,
    ),
    TaskTemplateItem(
      id: 'custom',
      titleEn: 'Custom task',
      titleAr: 'مهمة مخصصة',
      detailEn: 'Write your own task title and details.',
      detailAr: 'اكتب عنوان المهمة وتفاصيلها بنفسك.',
    ),
  ];
}
