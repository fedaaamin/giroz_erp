import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_attachment.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage_history.dart';

class Lead extends Equatable {
  const Lead({
    required this.id,
    required this.name,
    required this.company,
    required this.source,
    required this.stage,
    required this.email,
    required this.createdAt,
    this.phone = '',
    this.owner = 'Admin',
    this.quotationNumber,
    this.value = 0,
    this.rating = 0,
    this.quotationFrozen = false,
    this.lossReason,
    this.closeDate,
    this.feedbackNotes,
    List<LeadStageHistoryEntry>? stageHistory,
    List<LeadAttachment>? attachments,
  })  : _stageHistory = stageHistory,
        _attachments = attachments;

  final String id;
  final String name;
  final String company;
  final String source;
  final LeadStage stage;
  final String email;
  final String phone;
  final DateTime createdAt;
  final String owner;
  final String? quotationNumber;
  final double value;
  final int rating;
  final bool quotationFrozen;
  final LeadLossReason? lossReason;
  final DateTime? closeDate;
  final String? feedbackNotes;
  final List<LeadStageHistoryEntry>? _stageHistory;
  final List<LeadAttachment>? _attachments;

  /// Never null — empty list when unset (safe after hot reload).
  List<LeadStageHistoryEntry> get stageHistory =>
      _stageHistory ?? const <LeadStageHistoryEntry>[];

  /// Never null — empty list when unset (safe after hot reload).
  List<LeadAttachment> get attachments =>
      _attachments ?? const <LeadAttachment>[];

  /// Backward-compatible status string for list filters.
  String get status => stage.badgeLabel;

  String get initial =>
      company.isNotEmpty ? company[0].toUpperCase() : name[0].toUpperCase();

  Lead copyWith({
    String? id,
    String? name,
    String? company,
    String? source,
    LeadStage? stage,
    String? email,
    String? phone,
    DateTime? createdAt,
    String? owner,
    String? quotationNumber,
    double? value,
    int? rating,
    bool? quotationFrozen,
    LeadLossReason? lossReason,
    DateTime? closeDate,
    String? feedbackNotes,
    List<LeadStageHistoryEntry>? stageHistory,
    List<LeadAttachment>? attachments,
    bool clearLossReason = false,
    bool clearCloseDate = false,
    bool clearFeedback = false,
  }) {
    return Lead(
      id: id ?? this.id,
      name: name ?? this.name,
      company: company ?? this.company,
      source: source ?? this.source,
      stage: stage ?? this.stage,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      owner: owner ?? this.owner,
      quotationNumber: quotationNumber ?? this.quotationNumber,
      value: value ?? this.value,
      rating: rating ?? this.rating,
      quotationFrozen: quotationFrozen ?? this.quotationFrozen,
      lossReason: clearLossReason ? null : (lossReason ?? this.lossReason),
      closeDate: clearCloseDate ? null : (closeDate ?? this.closeDate),
      feedbackNotes:
          clearFeedback ? null : (feedbackNotes ?? this.feedbackNotes),
      stageHistory: stageHistory ?? _stageHistory,
      attachments: attachments ?? _attachments,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        company,
        source,
        stage,
        email,
        phone,
        createdAt,
        owner,
        quotationNumber,
        value,
        rating,
        quotationFrozen,
        lossReason,
        closeDate,
        feedbackNotes,
        stageHistory,
        attachments,
      ];
}
