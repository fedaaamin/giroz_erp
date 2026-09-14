import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_profile_models.dart';


class HrRoleHistoryTable extends StatelessWidget {
  const HrRoleHistoryTable({super.key, 
    required this.rows,
    required this.isDark,
    required this.scheme,
  });

  final List<HrRoleHistoryRow> rows;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: isDark
                ? scheme.surfaceContainerHighest.withValues(alpha: 0.4)
                : const Color(0xFFDEE8FF).withValues(alpha: 0.5),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Expanded(flex: 5, child: _th(l10n.roleHistory, scheme)),
                Expanded(flex: 4, child: _th(l10n.period, scheme)),
                Expanded(flex: 3, child: _th(l10n.type, scheme)),
              ],
            ),
          ),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.3),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      rows[i].role.mock(context),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      rows[i].period,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: rows[i].highlight
                                ? const Color(0xFF004AC6).withValues(alpha: 0.1)
                                : scheme.onSurfaceVariant.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            rows[i].type.mock(context),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: rows[i].highlight
                                  ? const Color(0xFF004AC6)
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _th(String text, ColorScheme scheme) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        letterSpacing: 0.6,
        fontWeight: FontWeight.w700,
        color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
      ),
    );
  }
}
