import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_type_info.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/create/create_request_sheet.dart';

/// Result of create-request sheet: type id + multipart field map.
class CreateRequestDraft {
  const CreateRequestDraft({
    required this.requestTypeId,
    required this.fields,
  });

  final int requestTypeId;
  final Map<String, dynamic> fields;
}

Future<CreateRequestDraft?> showCreateRequestSheet({
  required BuildContext context,
  required List<RequestTypeInfo> types,
  required InputDecoration Function(ColorScheme scheme, bool isDark) fieldDeco,
  int? initialTypeId,
  Map<String, String>? initialValues,
  bool lockType = false,
  String? title,
}) {
  return showModalBottomSheet<CreateRequestDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (ctx) => CreateRequestSheet(
      types: types,
      fieldDeco: fieldDeco,
      initialTypeId: initialTypeId,
      initialValues: initialValues ?? const {},
      lockType: lockType,
      title: title,
    ),
  );
}
