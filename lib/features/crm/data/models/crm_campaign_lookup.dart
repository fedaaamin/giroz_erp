import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';

class CrmCampaignLookup extends Equatable {
  const CrmCampaignLookup({
    required this.id,
    required this.title,
    this.channels = const [],
  });

  final String id;
  final String title;
  final List<CrmNamedOption> channels;

  @override
  List<Object?> get props => [id, title, channels];
}
