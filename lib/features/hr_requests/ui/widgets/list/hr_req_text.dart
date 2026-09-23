import 'package:flutter/material.dart';

String hrReqText(BuildContext context, String en) {
  final isAr = Localizations.localeOf(context).languageCode == 'ar';
  if (!isAr) return en;
  return switch (en) {
    'Search Requests' => 'بحث في الطلبات',
    'Name, type, or code…' => 'الاسم أو النوع أو الكود…',
    'Apply' => 'تطبيق',
    'New Request' => 'طلب جديد',
    'Employee name' => 'اسم الموظف',
    'Request type' => 'نوع الطلب',
    'Description' => 'الوصف',
    'Submit Request' => 'إرسال الطلب',
    'Request submitted' => 'تم إرسال الطلب',
    'HR Requests' => 'طلبات الموارد البشرية',
    'PENDING' => 'معلق',
    'APPROVED' => 'مقبول',
    'ACTIVE' => 'نشط',
    'No requests found' => 'لا توجد طلبات',
    'Open mail' => 'فتح البريد',
    'Open call' => 'فتح الاتصال',
    'Archived' => 'تمت الأرشفة',
    _ => en,
  };
}
