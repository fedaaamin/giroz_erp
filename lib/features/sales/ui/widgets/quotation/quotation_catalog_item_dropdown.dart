import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_form_label.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_catalog_item_dropdown_menu.dart';

class QuotationCatalogItemDropdownResult {
  const QuotationCatalogItemDropdownResult({
    required this.selectedItem,
    required this.catalogItems,
    required this.pageNumber,
    required this.hasNextPage,
  });

  final QuotationCatalogItem selectedItem;
  final List<QuotationCatalogItem> catalogItems;
  final int pageNumber;
  final bool hasNextPage;
}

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
  })? loadItems;

  @override
  State<QuotationCatalogItemDropdown> createState() =>
      _QuotationCatalogItemDropdownState();
}

class _QuotationCatalogItemDropdownState
    extends State<QuotationCatalogItemDropdown> {
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _fieldKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  OverlayEntry? _overlayEntry;
  late List<QuotationCatalogItem> _catalogItems;
  late int _pageNumber;
  late bool _hasNextPage;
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
    _removeOverlay();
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
      final page = await (widget.loadItems ??
          sl<SalesRepository>().getQuotationItems)(
        customerId: widget.customerId,
        pageNumber: _pageNumber + 1,
        pageSize: 20,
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
    _overlayEntry = OverlayEntry(builder: _buildOverlay);
    Overlay.of(context).insert(_overlayEntry!);
    setState(() {});
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _open = false;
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

  Widget _buildOverlay(BuildContext overlayContext) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _removeOverlay();
              setState(() {});
            },
          ),
        ),
        CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, _fieldHeight + 4),
          child: SizedBox(
            width: _fieldWidth,
            child: QuotationCatalogItemDropdownMenu(
              items: _catalogItems,
              selectedItemId: widget.selectedItemId,
              loadingMore: _loadingMore,
              scrollController: _scrollController,
              onSelect: _select,
            ),
          ),
        ),
      ],
    );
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
