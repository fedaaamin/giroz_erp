import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

import 'app_scaffold_background.dart';

typedef EntityTitleBuilder<T> = String Function(T item);
typedef EntitySubtitleBuilder<T> = String Function(T item);
typedef EntityStatusBuilder<T> = String? Function(T item);

class EntityListScaffold<T> extends StatelessWidget {
  const EntityListScaffold({
    super.key,
    required this.title,
    required this.items,
    required this.isLoading,
    required this.query,
    required this.onSearchChanged,
    required this.titleBuilder,
    this.subtitleBuilder,
    this.statusBuilder,
    this.statusFilters = const [],
    this.selectedStatus,
    this.onStatusFilterChanged,
    this.onAdd,
    this.onItemTap,
    this.errorMessage,
    this.onRetry,
    this.showAppBar = true,
    this.fabHeroTag,
  });

  final String title;
  final List<T> items;
  final bool isLoading;
  final String query;
  final ValueChanged<String> onSearchChanged;
  final EntityTitleBuilder<T> titleBuilder;
  final EntitySubtitleBuilder<T>? subtitleBuilder;
  final EntityStatusBuilder<T>? statusBuilder;
  final List<String> statusFilters;
  final String? selectedStatus;
  final ValueChanged<String?>? onStatusFilterChanged;
  final VoidCallback? onAdd;
  final ValueChanged<T>? onItemTap;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final bool showAppBar;
  final Object? fabHeroTag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: showAppBar
            ? AppBar(
                title: Text(title),
                actions: [
                  if (onAdd != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: IconButton.filledTonal(
                        tooltip: l10n.add,
                        onPressed: onAdd,
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ),
                ],
              )
            : null,
        floatingActionButton: (!showAppBar && onAdd != null)
            ? FloatingActionButton(
                heroTag: fabHeroTag,
                onPressed: onAdd,
                tooltip: l10n.add,
                child: const Icon(Icons.add_rounded),
              )
            : null,
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                onChanged: onSearchChanged,
                decoration: InputDecoration(
                  hintText: l10n.search,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () => onSearchChanged(''),
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
            ),
            if (statusFilters.isNotEmpty)
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FilterChip(
                        label: Text(l10n.all),
                        selected: selectedStatus == null,
                        showCheckmark: false,
                        onSelected: (_) => onStatusFilterChanged?.call(null),
                      ),
                    ),
                    ...statusFilters.map(
                      (status) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FilterChip(
                          label: Text(status),
                          selected: selectedStatus == status,
                          showCheckmark: false,
                          onSelected: (_) =>
                              onStatusFilterChanged?.call(status),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.itemsCount(items.length),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : errorMessage != null
                      ? _ErrorBody(
                          message: errorMessage!,
                          onRetry: onRetry,
                        )
                      : items.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.inbox_outlined,
                                    size: 42,
                                    color: colorScheme.onSurfaceVariant
                                        .withValues(alpha: 0.5),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    l10n.noResults,
                                    style: TextStyle(
                                      color: colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              itemCount: items.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final item = items[index];
                                final status = statusBuilder?.call(item);
                                final tileColor =
                                    colorScheme.brightness == Brightness.dark
                                        ? colorScheme.surfaceContainerLow
                                        : Colors.white.withValues(alpha: 0.92);
                                return Material(
                                  color: tileColor,
                                  borderRadius: BorderRadius.circular(16),
                                  clipBehavior: Clip.antiAlias,
                                  child: ListTile(
                                    tileColor: tileColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      side: BorderSide(
                                        color: colorScheme.outlineVariant
                                            .withValues(alpha: 0.55),
                                      ),
                                    ),
                                    title: Text(
                                      titleBuilder(item),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    subtitle: subtitleBuilder == null
                                        ? null
                                        : Text(subtitleBuilder!(item)),
                                    trailing: status == null
                                        ? const Icon(
                                            Icons.chevron_right_rounded,
                                            size: 20,
                                          )
                                        : Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.secondary
                                                  .withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              status,
                                              style: const TextStyle(
                                                color: AppColors.secondary,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                    onTap: onItemTap == null
                                        ? null
                                        : () => onItemTap!(item),
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ],
      ),
    );
  }
}
