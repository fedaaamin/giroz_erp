import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class LeadTimelineTab extends StatelessWidget {
  const LeadTimelineTab({super.key, required this.lead});

  final Lead lead;

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _formatWhen(DateTime at) {
    return DateFormat('dd MMM yyyy • HH:mm').format(at);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final history = lead.stageHistory;

    if (history.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.crmNoStageHistory,
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      );
    }

    return ListView.separated(
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: history.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final entry = history[index];
        final filled = index == 0;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled
                        ? AppColors.secondaryBright
                        : scheme.surfaceContainerHigh,
                    border: Border.all(color: scheme.surface, width: 2),
                  ),
                  child: Icon(
                    Icons.swap_horiz_rounded,
                    size: 14,
                    color: filled ? Colors.white : scheme.onSurfaceVariant,
                  ),
                ),
                if (index != history.length - 1)
                  Container(
                    width: 2,
                    height: 72,
                    margin: const EdgeInsets.only(top: 4),
                    color: scheme.outlineVariant,
                  ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? scheme.surfaceContainerLow
                      : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.7),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.crmStageMovedTitle,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Text(
                          _formatWhen(entry.movedAt),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.crmStageMovedBody(
                        entry.movedBy,
                        entry.from.badgeLabel,
                        entry.to.badgeLabel,
                      ),
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 10,
                          backgroundColor: AppColors.secondary,
                          child: Text(
                            _initials(entry.movedBy),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          entry.movedBy,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
