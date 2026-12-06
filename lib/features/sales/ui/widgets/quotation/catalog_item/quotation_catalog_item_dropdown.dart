import 'dart:async';

import 'package:giroz_erp/features/sales/data/models/quotation/quotation_items_page.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/catalog_item/quotation_catalog_item_dropdown_result.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_form_label.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/catalog_item/quotation_catalog_item_dropdown_overlay.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_search_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationCatalogItemDropdown extends StatefulWidget {
  const QuotationCatalogItemDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.catalogItems,
    required this.customerId,
    required this.pageNumber,
    required this.hasNextPage,
    required this.onSelected,
    this.selectedItemId,
    this.valueLabel,
    this.loadItems,
  });

  final String label;
  final String hint;
  final List<QuotationCatalogItem> catalogItems;
  final String customerId;
  final int pageNumber;
  final bool hasNextPage;
  final String? selectedItemId;
  final String? valueLabel;
  final ValueChanged<QuotationCatalogItemDropdownResult> onSelected;
  final Future<QuotationItemsPage> Function({
    required String customerId,
    required int pageNumber,
    int pageSize,
    String? searchTerm,
  })?
  loadItems;

  @override
  State<QuotationCatalogItemDropdown> createState() =>
      _QuotationCatalogItemDropdownState();
}

class _QuotationCatalogItemDropdownState
    extends State<QuotationCatalogItemDropdown> {
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _fieldKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchTimer;
  int _searchGeneration = 0;
  String _searchTerm = '';
  OverlayEntry? _overlayEntry;
  late List<QuotationCatalogItem> _catalogItems;
  late int _pageNumber;
  late bool _hasNextPage;
  bool _loading = false;
  bool _loadingMore = false;
  bool _open = false;
  double _fieldWidth = 280;
  double _fieldHeight = 48;

  @override
  void initState() {
    super.initState();
    _syncFromWidget();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant QuotationCatalogItemDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_open) _syncFromWidget();
  }

  void _syncFromWidget() {
    _catalogItems = List<QuotationCatalogItem>.from(widget.catalogItems);
    _pageNumber = widget.pageNumber;
    _hasNextPage = widget.hasNextPage;
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _removeOverlay(clearSearch: false);
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 80) return;
    _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasNextPage) return;
    setState(() => _loadingMore = true);
    _overlayEntry?.markNeedsBuild();
    try {
      final page =
          await (widget.loadItems ?? sl<SalesRepository>().getQuotationItems)(
            customerId: widget.customerId,
            pageNumber: _pageNumber + 1,
            pageSize: 20,
            searchTerm: _searchTerm,
          );
      if (!mounted) return;
      _catalogItems.addAll(page.items);
      _pageNumber = page.pageNumber;
      _hasNextPage = page.hasNextPage;
      _loadingMore = false;
      _overlayEntry?.markNeedsBuild();
      setState(() {});
    } catch (_) {
      if (!mounted) return;
      _loadingMore = false;
      _overlayEntry?.markNeedsBuild();
      setState(() {});
    }
  }

  void _toggle() {
    if (_open) {
      _removeOverlay();
      setState(() {});
      return;
    }
    final box = _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null) {
      _fieldWidth = box.size.width;
      _fieldHeight = box.size.height;
    }
    _syncFromWidget();
    _open = true;
    _overlayEntry = OverlayEntry(
      builder: (overlayContext) => QuotationCatalogItemDropdownOverlay(
        layerLink: _layerLink,
        fieldWidth: _fieldWidth,
        fieldHeight: _fieldHeight,
        items: _catalogItems,
        selectedItemId: widget.selectedItemId,
        loading: _loading,
        loadingMore: _loadingMore,
        scrollController: _scrollController,
        search: _searchField(),
        onSelect: _select,
        onDismiss: () {
          _removeOverlay();
          setState(() {});
        },
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
    setState(() {});
    if (_catalogItems.isEmpty) {
      _search('');
    }
  }

  void _removeOverlay({bool clearSearch = true}) {
    _searchTimer?.cancel();
    if (clearSearch) {
      _searchController.clear();
    }
    _searchTerm = '';
    _overlayEntry?.remove();
    _overlayEntry = null;
    _open = false;
  }

  Widget _searchField() {
    return QuotationLookupSearchField(
      controller: _searchController,
      hint: AppLocalizations.of(context).search,
      onChanged: _onSearchChanged,
    );
  }

  void _onSearchChanged(String value) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 300), () {
      _search(value);
    });
  }

  Future<void> _search(String value) async {
    final term = value.trim();
    final generation = ++_searchGeneration;
    _loading = true;
    _loadingMore = false;
    _overlayEntry?.markNeedsBuild();
    setState(() {});
    try {
      final page =
          await (widget.loadItems ?? sl<SalesRepository>().getQuotationItems)(
            customerId: widget.customerId,
            pageNumber: 1,
            pageSize: 20,
            searchTerm: term,
          );
      if (!mounted || generation != _searchGeneration) return;
      _catalogItems = List<QuotationCatalogItem>.from(page.items);
      _pageNumber = page.pageNumber;
      _hasNextPage = page.hasNextPage;
      _searchTerm = term;
      _loading = false;
      _overlayEntry?.markNeedsBuild();
      setState(() {});
    } catch (_) {
      if (!mounted || generation != _searchGeneration) return;
      _loading = false;
      _overlayEntry?.markNeedsBuild();
      setState(() {});
    }
  }

  void _select(QuotationCatalogItem item) {
    widget.onSelected(
      QuotationCatalogItemDropdownResult(
        selectedItem: item,
        catalogItems: List<QuotationCatalogItem>.from(_catalogItems),
        pageNumber: _pageNumber,
        hasNextPage: _hasNextPage,
      ),
    );
    _removeOverlay();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasValue =
        widget.valueLabel != null && widget.valueLabel!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesFormLabel(widget.label),
        CompositedTransformTarget(
          link: _layerLink,
          child: InkWell(
            key: _fieldKey,
            onTap: _toggle,
            borderRadius: BorderRadius.circular(14),
            child: InputDecorator(
              decoration: salesFieldDecoration(context, hint: widget.hint)
                  .copyWith(
                    suffixIcon: Icon(
                      _open
                          ? Icons.arrow_drop_up_rounded
                          : Icons.arrow_drop_down_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              child: Text(
                hasValue ? widget.valueLabel! : widget.hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: hasValue ? scheme.onSurface : scheme.onSurfaceVariant,
                  fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
