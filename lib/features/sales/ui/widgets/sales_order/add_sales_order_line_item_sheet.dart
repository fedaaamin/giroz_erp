import 'dart:async';

import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_state.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_item_unit_option.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/logic/category_unit_equivalent.dart';
import 'package:giroz_erp/features/sales/logic/sales_line_quantity_text.dart';
import 'package:giroz_erp/features/sales/ui/widgets/line_item/quantity_sales_limit_hint.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_dropdown_field.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/catalog_item/quotation_catalog_item_dropdown.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/line_item/add_sales_order_line_item_form.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<SalesOrderLineItem?> showAddSalesOrderLineItemSheet({
  required BuildContext context,
  SalesOrderLineItem? initial,
  String currency = 'EGP',
  String customerId = '',
  List<QuotationCatalogItem> catalogItems = const [],
  List<QuotationLookupOption> taxes = const [],
  int itemsPageNumber = 1,
  bool itemsHasNextPage = false,
}) {
  final companyConfig = sl<CompanyConfigCubit>();
  if (companyConfig.state.status != CompanyConfigStatus.success) {
    unawaited(companyConfig.load());
  }
  return showDialog<SalesOrderLineItem>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (dialogContext) => BlocProvider.value(
      value: companyConfig,
      child: AddSalesOrderLineItemSheet(
        initial: initial,
        currency: currency,
        customerId: customerId,
        catalogItems: catalogItems,
        taxes: taxes,
        itemsPageNumber: itemsPageNumber,
        itemsHasNextPage: itemsHasNextPage,
      ),
    ),
  );
}

class AddSalesOrderLineItemSheet extends StatefulWidget {
  const AddSalesOrderLineItemSheet({
    super.key,
    this.initial,
    this.currency = 'EGP',
    this.customerId = '',
    this.catalogItems = const [],
    this.taxes = const [],
    this.itemsPageNumber = 1,
    this.itemsHasNextPage = false,
  });

  final SalesOrderLineItem? initial;
  final String currency;
  final String customerId;
  final List<QuotationCatalogItem> catalogItems;
  final List<QuotationLookupOption> taxes;
  final int itemsPageNumber;
  final bool itemsHasNextPage;

  @override
  State<AddSalesOrderLineItemSheet> createState() =>
      _AddSalesOrderLineItemSheetState();
}

class _AddSalesOrderLineItemSheetState
    extends State<AddSalesOrderLineItemSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _skuCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _qtyCtrl;
  Timer? _quantityAdjustTimer;
  String? _quantityChangedFrom;
  String? _quantityChangedTo;
  bool _writingAdjustedQuantity = false;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _discountCtrl;
  late final TextEditingController _dimensionsCtrl;
  late final TextEditingController _additionalInfoCtrl;
  late List<QuotationCatalogItem> _catalogItems;
  QuotationCatalogItem? _catalogItem;
  String? _unitMeasureId;
  late int _itemsPageNumber;
  late bool _itemsHasNextPage;
  String? _itemId;
  String? _taxId;
  double _taxPercentage = 0;
  double _deductionPercentage = 0;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameCtrl = TextEditingController(text: initial?.name ?? '');
    _skuCtrl = TextEditingController(text: initial?.sku ?? '');
    _descCtrl = TextEditingController(text: initial?.description ?? '');
    _qtyCtrl = TextEditingController(
      text: formatSalesQuantity(initial?.enteredQuantity ?? 1),
    );
    _priceCtrl = TextEditingController(
      text: initial == null ? '' : initial.unitPrice.toStringAsFixed(2),
    );
    _discountCtrl = TextEditingController(
      text: (initial?.discountPercent ?? 0).toStringAsFixed(0),
    );
    _dimensionsCtrl = TextEditingController(
      text: initial?.dimensionsText ?? '',
    );
    _additionalInfoCtrl = TextEditingController(
      text: initial?.additionalInfo ?? '',
    );
    _catalogItems = List<QuotationCatalogItem>.from(widget.catalogItems);
    _catalogItem = _catalogFor(initial?.itemId ?? '');
    _unitMeasureId = _savedOrderUnitId(initial);
    _itemsPageNumber = widget.itemsPageNumber;
    _itemsHasNextPage = widget.itemsHasNextPage;
    _itemId = initial?.itemId;
    _taxId = initial?.taxId;
    _taxPercentage = initial?.taxPercentage ?? 0;
    _deductionPercentage = initial?.deductionPercentage ?? 0;
    _applyConfiguredTax();
    _qtyCtrl.addListener(_onQuantityTextChanged);
  }

  String? _savedOrderUnitId(SalesOrderLineItem? item) {
    if (item == null) return null;
    if (item.enteredUnitMeasureId.trim().isNotEmpty) {
      return item.enteredUnitMeasureId;
    }
    if (item.unitMeasureId.trim().isNotEmpty) return item.unitMeasureId;
    return null;
  }

  QuotationCatalogItem? _catalogFor(String itemId) {
    if (itemId.trim().isEmpty) return null;
    for (final item in _catalogItems) {
      if (item.itemId == itemId) return item;
    }
    return null;
  }

  List<QuotationItemUnitOption> _unitOptions() {
    return _catalogItem?.toItemPrices().unitsForSales ?? const [];
  }

  QuotationItemUnitOption? _selectedUnit() {
    for (final unit in _unitOptions()) {
      if (unit.id == _unitMeasureId) return unit;
    }
    return null;
  }

  @override
  void dispose() {
    _quantityAdjustTimer?.cancel();
    _qtyCtrl.removeListener(_onQuantityTextChanged);
    _nameCtrl.dispose();
    _skuCtrl.dispose();
    _descCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    _discountCtrl.dispose();
    _dimensionsCtrl.dispose();
    _additionalInfoCtrl.dispose();
    super.dispose();
  }

  double get _qty => double.tryParse(_qtyCtrl.text.trim()) ?? 0;
  double get _price => double.tryParse(_priceCtrl.text.trim()) ?? 0;
  double get _discount {
    final v = double.tryParse(_discountCtrl.text.trim()) ?? 0;
    return v.clamp(0, 100);
  }

  double get _subtotal => _qty * _price;
  double get _discountAmount => _subtotal * (_discount / 100);
  double get _total => _subtotal - _discountAmount;

  bool get _allowItemDiscount =>
      sl<CompanyConfigCubit>().state.modules.salesOrderPerItemDiscount;

  void _applyConfiguredTax() {
    if ((_taxId?.trim() ?? '').isNotEmpty) return;
    final taxId = sl<CompanyConfigCubit>().state.modules.matchingDefaultTaxId([
      for (final tax in widget.taxes) tax.id,
    ]);
    if (taxId == null) return;
    _taxId = taxId;
    _applyTax(taxId);
  }

  void _applyTax(String? taxId) {
    _taxId = taxId;
    _taxPercentage = 0;
    _deductionPercentage = 0;
    if (taxId == null || taxId.trim().isEmpty) return;
    for (final tax in widget.taxes) {
      if (tax.id != taxId) continue;
      _taxPercentage = tax.percentage;
      _deductionPercentage = tax.deductionPercentage;
      return;
    }
  }

  void _onQuantityTextChanged() {
    if (_writingAdjustedQuantity) return;
    _clearQuantityChangeIfUserEdited();
    _quantityAdjustTimer?.cancel();
    final text = _qtyCtrl.text.trim();
    if (!text.contains('.') || text.endsWith('.')) return;
    _quantityAdjustTimer = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      _adjustQuantity();
      setState(() {});
    });
  }

  void _clearQuantityChangeIfUserEdited() {
    if (_quantityChangedTo == null) return;
    if (_qtyCtrl.text.trim() == _quantityChangedTo) return;
    _quantityChangedFrom = null;
    _quantityChangedTo = null;
    setState(() {});
  }

  void _onQuantityEditingComplete() {
    _quantityAdjustTimer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _adjustQuantity();
      setState(() {});
    });
  }

  void _adjustQuantity() {
    _quantityAdjustTimer?.cancel();
    final parsed = double.tryParse(_qtyCtrl.text.trim());
    if (parsed == null) return;
    final catalog = _catalogItem;
    final qty = adjustedSalesQuantity(
      quantity: parsed,
      isUnitUom: catalog?.isUnitUom ?? widget.initial?.isUnitUom ?? true,
      isCategoryUnitDiscrete: catalog?.isCategoryUnitDiscrete ?? false,
      hasCategoryBinding:
          catalog?.hasCategoryBinding ??
          widget.initial?.hasCategoryBinding ??
          false,
      selectedUnitId: _unitMeasureId ?? '',
      categoryUnitId:
          catalog?.categoryUnitMeasureId ??
          widget.initial?.categoryUnitMeasureId ??
          '',
      unitRefRatio: _selectedUnit()?.refRatio ?? 1,
      unitIsSmaller: _selectedUnit()?.isSmaller ?? false,
    );
    if (qty == parsed) {
      if (_quantityChangedFrom == null && _quantityChangedTo == null) return;
      setState(() {
        _quantityChangedFrom = null;
        _quantityChangedTo = null;
      });
      return;
    }
    final next = formatSalesQuantity(qty);
    final from = _qtyCtrl.text.trim();
    _writingAdjustedQuantity = true;
    _qtyCtrl.text = next;
    _writingAdjustedQuantity = false;
    setState(() {
      _quantityChangedFrom = from;
      _quantityChangedTo = next;
    });
  }

  void _save() {
    _adjustQuantity();
    final l10n = AppLocalizations.of(context);
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.itemNameRequired)));
      return;
    }
    final qty = double.tryParse(_qtyCtrl.text.trim()) ?? 0;
    if (qty <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.itemQuantityRequired)));
      return;
    }
    if (isQuantityOutsideSalesLimit(
      rawQuantity: _qtyCtrl.text,
      minSalesLimit: _catalogItem?.minSalesLimit,
      maxSalesLimit: _catalogItem?.maxSalesLimit,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            quantitySalesLimitMessage(
              l10n: l10n,
              minSalesLimit: _catalogItem?.minSalesLimit,
              maxSalesLimit: _catalogItem?.maxSalesLimit,
            ),
          ),
        ),
      );
      return;
    }
    if (_price < 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.itemPriceRequired)));
      return;
    }

    final unit = _selectedUnit();
    final catalog = _catalogItem;
    final initial = widget.initial;
    Navigator.pop(
      context,
      SalesOrderLineItem(
        id: initial?.id ?? '',
        name: name,
        sku: _skuCtrl.text.trim().isEmpty ? null : _skuCtrl.text.trim(),
        description: _descCtrl.text.trim().isEmpty
            ? null
            : _descCtrl.text.trim(),
        quantity: qty,
        unit: unit?.name ?? initial?.enteredUnitMeasureName ?? '',
        unitPrice: _price,
        discountPercent: _allowItemDiscount ? _discount : 0,
        discountValue: _allowItemDiscount ? _price * (_discount / 100) : 0,
        itemId: _itemId ?? '',
        unitMeasureId: unit?.id ?? _unitMeasureId ?? '',
        enteredQuantity: qty,
        enteredUnitMeasureId: unit?.id ?? _unitMeasureId ?? '',
        enteredUnitMeasureName:
            unit?.name ?? initial?.enteredUnitMeasureName ?? '',
        hasCategoryBinding:
            catalog?.hasCategoryBinding ?? initial?.hasCategoryBinding ?? false,
        isUnitUom: catalog?.isUnitUom ?? initial?.isUnitUom ?? true,
        categoryUnitMeasureId:
            catalog?.categoryUnitMeasureId ??
            initial?.categoryUnitMeasureId ??
            '',
        categoryUnitMeasureName:
            catalog?.categoryUnitMeasureName ??
            initial?.categoryUnitMeasureName ??
            '',
        categoryRefRatio:
            catalog?.categoryRefRatio ?? initial?.categoryRefRatio ?? 1,
        selectedUnitRefRatio:
            unit?.refRatio ?? initial?.selectedUnitRefRatio ?? 1,
        taxId: _taxId ?? '',
        taxPercentage: _taxPercentage,
        deductionPercentage: _deductionPercentage,
        dimensionsText: _dimensionsCtrl.text.trim(),
        additionalInfo: _additionalInfoCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? scheme.surface : const Color(0xFFF8F9FF);
    final isEdit = widget.initial != null;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 680),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isEdit ? l10n.editLineItem : l10n.addLineItem,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.customerId.trim().isNotEmpty) ...[
                      QuotationCatalogItemDropdown(
                        label: l10n.itemName,
                        hint: l10n.itemNameHint,
                        catalogItems: _catalogItems,
                        customerId: widget.customerId,
                        pageNumber: _itemsPageNumber,
                        hasNextPage: _itemsHasNextPage,
                        selectedItemId: _itemId,
                        valueLabel: _nameCtrl.text.trim().isEmpty
                            ? null
                            : _nameCtrl.text.trim(),
                        loadItems: sl<SalesRepository>().getOrderItems,
                        onSelected: (result) {
                          final item = result.selectedItem;
                          setState(() {
                            _catalogItems = result.catalogItems;
                            _itemsPageNumber = result.pageNumber;
                            _itemsHasNextPage = result.hasNextPage;
                            _itemId = item.itemId;
                            _nameCtrl.text = item.displayName;
                            _skuCtrl.text = item.itemNumber;
                            _priceCtrl.text = item.defaultPrice.toStringAsFixed(
                              2,
                            );
                            _catalogItem = item;
                            _unitMeasureId = item.toItemPrices().defaultUnitId;
                            _taxId = item.taxId;
                            _applyTax(item.taxId);
                            final sameItem =
                                item.itemId == widget.initial?.itemId &&
                                (widget.initial?.itemId.trim().isNotEmpty ??
                                    false);
                            if (!sameItem) {
                              final modules =
                                  sl<CompanyConfigCubit>().state.modules;
                              if (modules.itemDimensions) {
                                _dimensionsCtrl.text = item.dimensionsText;
                              }
                              if (modules.hasAdditionalColumn) {
                                _additionalInfoCtrl.clear();
                              }
                            }
                            _adjustQuantity();
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (widget.taxes.isNotEmpty) ...[
                      SalesDropdownField<String>(
                        label: l10n.taxAmount,
                        value: _taxId,
                        hint: l10n.taxAmount,
                        items: [
                          for (final tax in widget.taxes)
                            if (tax.id.trim().isNotEmpty)
                              DropdownMenuItem(
                                value: tax.id,
                                child: Text(tax.name),
                              ),
                        ],
                        onChanged: (value) => setState(() => _applyTax(value)),
                      ),
                      const SizedBox(height: 12),
                    ],
                    AddSalesOrderLineItemForm(
                      nameCtrl: _nameCtrl,
                      skuCtrl: _skuCtrl,
                      descCtrl: _descCtrl,
                      qtyCtrl: _qtyCtrl,
                      priceCtrl: _priceCtrl,
                      discountCtrl: _discountCtrl,
                      dimensionsCtrl: _dimensionsCtrl,
                      additionalInfoCtrl: _additionalInfoCtrl,
                      unitMeasureId: _unitMeasureId,
                      units: _unitOptions(),
                      catalogItem: _catalogItem,
                      quantityChangedFrom: _quantityChangedFrom,
                      quantityChangedTo: _quantityChangedTo,
                      currency: widget.currency,
                      subtotal: _subtotal,
                      discountAmount: _discountAmount,
                      total: _total,
                      onUnit: (value) {
                        _unitMeasureId = value;
                        _adjustQuantity();
                        setState(() {});
                      },
                      onChanged: () => setState(() {}),
                      onQuantityEditingComplete: _onQuantityEditingComplete,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: scheme.surfaceContainerHighest,
                        foregroundColor: scheme.onSurface,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        l10n.cancel,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check_rounded, size: 20),
                      label: Text(
                        l10n.save,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
