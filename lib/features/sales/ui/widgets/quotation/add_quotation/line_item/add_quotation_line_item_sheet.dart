import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_state.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_item_price_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_item_prices.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_items_page.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/logic/category_unit_equivalent.dart';
import 'package:giroz_erp/features/sales/logic/sales_line_quantity_text.dart';
import 'package:giroz_erp/features/sales/ui/widgets/line_item/quantity_sales_limit_hint.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/line_item/add_quotation_line_item_form.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/line_item/add_quotation_line_item_frame.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/catalog_item/quotation_catalog_item_dropdown_result.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<SalesOrderLineItem?> showAddQuotationLineItemSheet({
  required BuildContext context,
  required List<QuotationCatalogItem> catalogItems,
  required List<QuotationLookupOption> taxes,
  required String customerId,
  required int pageNumber,
  required bool hasNextPage,
  SalesOrderLineItem? initial,
  String currencyLabel = 'EGP',
  String defaultTaxId = '',
  bool isTaxLocked = false,
  Future<QuotationItemsPage> Function({
    required String customerId,
    required int pageNumber,
    int pageSize,
    String? searchTerm,
  })?
  loadItems,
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
      child: AddQuotationLineItemSheet(
        catalogItems: catalogItems,
        taxes: taxes,
        customerId: customerId,
        pageNumber: pageNumber,
        hasNextPage: hasNextPage,
        initial: initial,
        currencyLabel: currencyLabel,
        defaultTaxId: defaultTaxId,
        isTaxLocked: isTaxLocked,
        loadItems: loadItems,
      ),
    ),
  );
}

class AddQuotationLineItemSheet extends StatefulWidget {
  const AddQuotationLineItemSheet({
    super.key,
    required this.catalogItems,
    required this.taxes,
    required this.customerId,
    required this.pageNumber,
    required this.hasNextPage,
    this.initial,
    this.currencyLabel = 'EGP',
    this.defaultTaxId = '',
    this.isTaxLocked = false,
    this.loadItems,
  });

  final List<QuotationCatalogItem> catalogItems;
  final List<QuotationLookupOption> taxes;
  final String customerId;
  final int pageNumber;
  final bool hasNextPage;
  final SalesOrderLineItem? initial;
  final String currencyLabel;
  final String defaultTaxId;
  final bool isTaxLocked;
  final Future<QuotationItemsPage> Function({
    required String customerId,
    required int pageNumber,
    int pageSize,
    String? searchTerm,
  })?
  loadItems;

  @override
  State<AddQuotationLineItemSheet> createState() =>
      _AddQuotationLineItemSheetState();
}

const String _customPriceKey = '__custom__';

String? _savedUnitId(SalesOrderLineItem? item) {
  if (item == null) return null;
  if (item.enteredUnitMeasureId.trim().isNotEmpty) {
    return item.enteredUnitMeasureId;
  }
  if (item.unitMeasureId.trim().isNotEmpty) return item.unitMeasureId;
  return null;
}

class _AddQuotationLineItemSheetState extends State<AddQuotationLineItemSheet> {
  late final List<QuotationCatalogItem> _catalogItems;
  late int _pageNumber;
  late bool _hasNextPage;
  String? _itemId;
  String? _unitMeasureId;
  String? _taxId;
  bool _userChoseTax = false;
  double _taxPercentage = 0;
  double _deductionPercentage = 0;
  String? _priceKey;
  QuotationCatalogItem? _selectedItem;
  QuotationItemPrices? _itemPrices;
  late final TextEditingController _qtyCtrl;
  Timer? _quantityAdjustTimer;
  String? _quantityChangedFrom;
  String? _quantityChangedTo;
  bool _writingAdjustedQuantity = false;
  late final TextEditingController _customPriceCtrl;
  late final TextEditingController _discountValueCtrl;
  late final TextEditingController _discountPercentCtrl;
  late final TextEditingController _dimensionsCtrl;
  late final TextEditingController _additionalInfoCtrl;
  bool _syncingDiscount = false;

  @override
  void initState() {
    super.initState();
    _catalogItems = List<QuotationCatalogItem>.from(widget.catalogItems);
    _pageNumber = widget.pageNumber;
    _hasNextPage = widget.hasNextPage;
    final initial = widget.initial;
    _itemId = initial?.itemId.isNotEmpty == true ? initial!.itemId : null;
    final savedUnitId = _savedUnitId(initial);
    _unitMeasureId = savedUnitId;
    final lockedTaxId = _lockedTaxId();
    final savedTaxId = initial?.taxId.trim() ?? '';
    final configuredTaxId = _configuredTaxId();
    if (lockedTaxId != null) {
      _taxId = lockedTaxId;
    } else {
      _taxId = savedTaxId.isNotEmpty
          ? savedTaxId
          : (configuredTaxId ??
                (initial == null && widget.taxes.isNotEmpty
                    ? widget.taxes.first.id
                    : null));
    }
    final usingSavedTax = lockedTaxId == null && savedTaxId.isNotEmpty;
    _taxPercentage = usingSavedTax
        ? (initial?.taxPercentage ?? 0)
        : (_percentageForTaxId(_taxId) ?? 0);
    _deductionPercentage = usingSavedTax
        ? (initial?.deductionPercentage ?? 0)
        : _deductionForTaxId(_taxId);
    _qtyCtrl = TextEditingController(
      text: formatSalesQuantity(initial?.enteredQuantity ?? 1),
    );
    _customPriceCtrl = TextEditingController(
      text: initial == null ? '' : initial.unitPrice.toStringAsFixed(2),
    );
    final percent = initial?.discountPercent ?? 0;
    final discountPerUnit = initial?.discountValue ?? 0;
    _discountPercentCtrl = TextEditingController(
      text: percent == 0 ? '' : percent.toStringAsFixed(2),
    );
    _discountValueCtrl = TextEditingController(
      text: discountPerUnit == 0 ? '' : discountPerUnit.toStringAsFixed(2),
    );
    _dimensionsCtrl = TextEditingController(
      text: initial?.dimensionsText ?? '',
    );
    _additionalInfoCtrl = TextEditingController(
      text: initial?.additionalInfo ?? '',
    );
    if (initial?.lessPrice == true) {
      _priceKey = _customPriceKey;
    }
    _qtyCtrl.addListener(_onQtyOrPriceChanged);
    _customPriceCtrl.addListener(_onQtyOrPriceChanged);
    final itemId = _itemId;
    if (itemId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _hydrateCatalogThenApply(itemId);
      });
    }
  }

  Future<void> _hydrateCatalogThenApply(String itemId) async {
    if (_findCatalogItem(itemId) == null) {
      await _loadCatalogForInitial(itemId);
      if (!mounted) return;
    }
    _applyCatalogItem(itemId);
  }

  Future<void> _loadCatalogForInitial(String itemId) async {
    final load = widget.loadItems ?? sl<SalesRepository>().getQuotationItems;
    final sku = (widget.initial?.sku ?? '').trim();
    final name = (widget.initial?.name ?? '').trim();
    final searchTerm = sku.isNotEmpty ? sku : name;
    try {
      final page = await load(
        customerId: widget.customerId,
        pageNumber: 1,
        pageSize: 20,
        searchTerm: searchTerm.isEmpty ? null : searchTerm,
      );
      if (!mounted) return;
      _catalogItems = List<QuotationCatalogItem>.from(page.items);
      _pageNumber = page.pageNumber;
      _hasNextPage = page.hasNextPage;
      if (_findCatalogItem(itemId) != null) return;
      if (searchTerm.isEmpty) return;
      final fallback = await load(
        customerId: widget.customerId,
        pageNumber: 1,
        pageSize: 20,
      );
      if (!mounted) return;
      _catalogItems = List<QuotationCatalogItem>.from(fallback.items);
      _pageNumber = fallback.pageNumber;
      _hasNextPage = fallback.hasNextPage;
    } catch (_) {}
  }

  @override
  void dispose() {
    _quantityAdjustTimer?.cancel();
    _qtyCtrl
      ..removeListener(_onQtyOrPriceChanged)
      ..dispose();
    _customPriceCtrl
      ..removeListener(_onQtyOrPriceChanged)
      ..dispose();
    _discountValueCtrl.dispose();
    _discountPercentCtrl.dispose();
    _dimensionsCtrl.dispose();
    _additionalInfoCtrl.dispose();
    super.dispose();
  }

  QuotationCatalogItem? _findCatalogItem(String itemId) {
    for (final item in _catalogItems) {
      if (item.itemId == itemId) return item;
    }
    return null;
  }

  String? _lockedTaxId() {
    if (!widget.isTaxLocked) return null;
    final id = widget.defaultTaxId.trim();
    if (id.isEmpty) return null;
    return id;
  }

  String? _configuredTaxId() {
    final formDefault = widget.defaultTaxId.trim();
    if (formDefault.isNotEmpty) {
      for (final tax in widget.taxes) {
        if (tax.id == formDefault) return formDefault;
      }
    }
    return context
        .read<CompanyConfigCubit>()
        .state
        .modules
        .matchingDefaultTaxId([for (final tax in widget.taxes) tax.id]);
  }

  double? _percentageForTaxId(String? taxId) {
    if (taxId == null || taxId.trim().isEmpty) return null;
    for (final tax in widget.taxes) {
      if (tax.id == taxId) return tax.percentage;
    }
    return null;
  }

  double _deductionForTaxId(String? taxId) {
    if (taxId == null || taxId.trim().isEmpty) return 0;
    for (final tax in widget.taxes) {
      if (tax.id == taxId) return tax.deductionPercentage;
    }
    return 0;
  }

  void _applyTaxSelection(String? taxId, {double? catalogPercentage}) {
    _taxId = taxId;
    _deductionPercentage = _deductionForTaxId(taxId);
    final fromTaxes = _percentageForTaxId(taxId);
    if (fromTaxes != null) {
      _taxPercentage = fromTaxes;
      return;
    }
    if (catalogPercentage != null && catalogPercentage > 0) {
      _taxPercentage = catalogPercentage;
      return;
    }
    _taxPercentage = 0;
  }

  /// Same line keeps its saved tax until the user picks another one.
  String? _taxIdForItem(
    QuotationCatalogItem catalogItem, {
    required bool sameItem,
  }) {
    final lockedTaxId = _lockedTaxId();
    if (lockedTaxId != null) return lockedTaxId;
    if (_userChoseTax) return _taxId;
    if (sameItem) {
      final previous = widget.initial?.taxId.trim() ?? '';
      if (previous.isNotEmpty) return previous;
    }
    if (catalogItem.taxId.trim().isNotEmpty) return catalogItem.taxId;
    final current = _taxId?.trim() ?? '';
    if (current.isNotEmpty) return current;
    if (widget.taxes.isEmpty) return null;
    return widget.taxes.first.id;
  }

  String _savedTaxId() {
    final lockedTaxId = _lockedTaxId();
    if (lockedTaxId != null) return lockedTaxId;
    if (_userChoseTax) return (_taxId ?? '').trim();
    final previous = widget.initial?.taxId.trim() ?? '';
    if (previous.isNotEmpty) return previous;
    return (_taxId ?? '').trim();
  }

  String? _dropdownTaxId() {
    final id = _taxId?.trim() ?? '';
    if (id.isEmpty) return null;
    for (final tax in widget.taxes) {
      if (tax.id == id) return id;
    }
    return null;
  }

  double get _unitPrice => _resolvedPrice() ?? 0;

  void _onQtyOrPriceChanged() {
    if (_syncingDiscount) return;
    if (!_writingAdjustedQuantity) _clearQuantityChangeIfUserEdited();
    _syncDiscountFromPercent();
    if (_writingAdjustedQuantity) return;
    _scheduleDecimalQuantityAdjust();
  }

  void _clearQuantityChangeIfUserEdited() {
    if (_quantityChangedTo == null) return;
    if (_qtyCtrl.text.trim() == _quantityChangedTo) return;
    _quantityChangedFrom = null;
    _quantityChangedTo = null;
    setState(() {});
  }

  void _scheduleDecimalQuantityAdjust() {
    _quantityAdjustTimer?.cancel();
    final text = _qtyCtrl.text.trim();
    if (!text.contains('.') || text.endsWith('.')) return;
    _quantityAdjustTimer = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      _clampQuantity();
    });
  }

  void _onQuantityEditingComplete() {
    _quantityAdjustTimer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _clampQuantity();
    });
  }

  /// Discount Value is **per unit**; % = value / unitPrice.
  void _syncDiscountFromPercent() {
    if (_syncingDiscount) return;
    _syncingDiscount = true;
    final percent = double.tryParse(_discountPercentCtrl.text.trim()) ?? 0;
    final clamped = percent.clamp(0.0, 100.0);
    final unitPrice = _unitPrice;
    final value = unitPrice * (clamped / 100);
    final next = value == 0 ? '' : value.toStringAsFixed(2);
    if (_discountValueCtrl.text != next) {
      _discountValueCtrl.text = next;
    }
    _syncingDiscount = false;
  }

  void _onDiscountPercentChanged(String _) {
    if (_syncingDiscount) return;
    _syncingDiscount = true;
    var percent = double.tryParse(_discountPercentCtrl.text.trim()) ?? 0;
    if (percent < 0) percent = 0;
    if (percent > 100) {
      percent = 100;
      _discountPercentCtrl.text = '100';
    }
    final value = _unitPrice * (percent / 100);
    _discountValueCtrl.text = value == 0 ? '' : value.toStringAsFixed(2);
    _syncingDiscount = false;
    setState(() {});
  }

  void _onDiscountValueChanged(String _) {
    if (_syncingDiscount) return;
    _syncingDiscount = true;
    final unitPrice = _unitPrice;
    var value = double.tryParse(_discountValueCtrl.text.trim()) ?? 0;
    if (value < 0) value = 0;
    if (unitPrice > 0 && value > unitPrice) {
      value = unitPrice;
      _discountValueCtrl.text = value.toStringAsFixed(2);
    }
    final percent = unitPrice <= 0 ? 0.0 : (value / unitPrice) * 100;
    _discountPercentCtrl.text = percent == 0 ? '' : percent.toStringAsFixed(2);
    _syncingDiscount = false;
    setState(() {});
  }

  void _applyCatalogItem(String itemId) {
    final catalogItem = _findCatalogItem(itemId);
    if (catalogItem == null) {
      setState(() {
        _selectedItem = null;
        _itemPrices = null;
        _unitMeasureId = null;
        _priceKey = null;
      });
      return;
    }

    final prices = catalogItem.toItemPrices();
    final initial = widget.initial;
    final sameItem = initial != null && initial.itemId == itemId;

    var unitId = prices.defaultUnitId;
    final savedUnitId = _savedUnitId(initial);
    if (sameItem &&
        savedUnitId != null &&
        prices.unitsForSales.any((unit) => unit.id == savedUnitId)) {
      unitId = savedUnitId;
    }

    String? priceKey;
    if (sameItem && initial.lessPrice) {
      priceKey = _customPriceKey;
      _customPriceCtrl.text = initial.unitPrice.toStringAsFixed(2);
    } else if (sameItem) {
      priceKey = _matchPriceKey(prices.priceOptions, initial.unitPrice);
      if (priceKey == null) {
        priceKey = _customPriceKey;
        _customPriceCtrl.text = initial.unitPrice.toStringAsFixed(2);
      }
    } else if (prices.priceOptions.isNotEmpty) {
      priceKey = prices.priceOptions.first.key;
      _customPriceCtrl.clear();
    } else {
      priceKey = _customPriceKey;
      _customPriceCtrl.clear();
    }

    final taxId = _taxIdForItem(catalogItem, sameItem: sameItem);
    _setLineTexts(catalogItem, sameItem: sameItem);

    setState(() {
      _selectedItem = catalogItem;
      _itemPrices = prices;
      _unitMeasureId = unitId;
      _priceKey = priceKey;
      _applyTaxSelection(taxId, catalogPercentage: catalogItem.taxPercentage);
    });
    _clampQuantity();
    _syncDiscountFromPercent();
  }

  void _setLineTexts(
    QuotationCatalogItem catalogItem, {
    required bool sameItem,
  }) {
    final modules = context.read<CompanyConfigCubit>().state.modules;
    final initial = widget.initial;
    if (sameItem && initial != null) {
      if (modules.itemDimensions) {
        _dimensionsCtrl.text = initial.dimensionsText;
      }
      if (modules.hasAdditionalColumn) {
        _additionalInfoCtrl.text = initial.additionalInfo;
      }
      return;
    }
    if (modules.itemDimensions) {
      _dimensionsCtrl.text = catalogItem.dimensionsText;
    }
    if (modules.hasAdditionalColumn) _additionalInfoCtrl.clear();
  }

  String? _matchPriceKey(
    List<QuotationItemPriceOption> options,
    double amount,
  ) {
    for (final option in options) {
      if ((option.amount - amount).abs() < 0.0001) return option.key;
    }
    return null;
  }

  void _onCatalogSelected(QuotationCatalogItemDropdownResult result) {
    setState(() {
      _catalogItems
        ..clear()
        ..addAll(result.catalogItems);
      _pageNumber = result.pageNumber;
      _hasNextPage = result.hasNextPage;
      _itemId = result.selectedItem.itemId;
      _unitMeasureId = null;
      _priceKey = null;
      _selectedItem = null;
      _itemPrices = null;
      _customPriceCtrl.clear();
    });
    _applyCatalogItem(result.selectedItem.itemId);
  }

  void _onPriceKeyChanged(String? value) {
    setState(() => _priceKey = value);
    _syncDiscountFromPercent();
  }

  void _clampQuantity() {
    _quantityAdjustTimer?.cancel();
    final parsed = double.tryParse(_qtyCtrl.text.trim());
    if (parsed == null) return;
    final catalog = _selectedItem;
    final qty = adjustedSalesQuantity(
      quantity: parsed,
      isUnitUom: catalog?.isUnitUom ?? true,
      isCategoryUnitDiscrete: catalog?.isCategoryUnitDiscrete ?? false,
      hasCategoryBinding: catalog?.hasCategoryBinding ?? false,
      selectedUnitId: _unitMeasureId ?? '',
      categoryUnitId: catalog?.categoryUnitMeasureId ?? '',
      unitRefRatio: _unitRefRatio(),
      unitIsSmaller: _unitIsSmaller(),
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

  double _unitRefRatio() {
    final unitId = _unitMeasureId;
    for (final unit in _itemPrices?.unitsForSales ?? const []) {
      if (unit.id == unitId) return unit.refRatio;
    }
    return 1;
  }

  bool _unitIsSmaller() {
    final unitId = _unitMeasureId;
    for (final unit in _itemPrices?.unitsForSales ?? const []) {
      if (unit.id == unitId) return unit.isSmaller;
    }
    return false;
  }

  double? _resolvedPrice() {
    if (_priceKey == _customPriceKey) {
      return double.tryParse(_customPriceCtrl.text.trim());
    }
    final prices = _itemPrices;
    if (prices == null || _priceKey == null) return null;
    for (final option in prices.priceOptions) {
      if (option.key == _priceKey) return option.amount;
    }
    return null;
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final itemId = _itemId?.trim() ?? '';
    if (itemId.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.addItem)));
      return;
    }
    if (_itemPrices == null || _selectedItem == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
      return;
    }
    _clampQuantity();
    final qty = double.tryParse(_qtyCtrl.text.trim()) ?? 0;
    final price = _resolvedPrice();
    if (qty <= 0 || price == null || price < 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.itemPriceRequired)));
      return;
    }
    if (isQuantityOutsideSalesLimit(
      rawQuantity: _qtyCtrl.text,
      minSalesLimit: _itemPrices?.minSalesLimit,
      maxSalesLimit: _itemPrices?.maxSalesLimit,
    )) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              quantitySalesLimitMessage(
                l10n: l10n,
                minSalesLimit: _itemPrices?.minSalesLimit,
                maxSalesLimit: _itemPrices?.maxSalesLimit,
              ),
            ),
          ),
        );
      return;
    }

    var unitName = 'pc';
    var unitRatio = 1.0;
    final unitId = _unitMeasureId ?? '';
    for (final option in _itemPrices!.unitsForSales) {
      if (option.id == unitId) {
        unitName = option.name;
        unitRatio = option.refRatio;
        break;
      }
    }
    final catalog = _selectedItem!;

    final allowItemDiscount = context
        .read<CompanyConfigCubit>()
        .state
        .modules
        .salesOrderPerItemDiscount;
    final percent = allowItemDiscount
        ? (double.tryParse(_discountPercentCtrl.text.trim()) ?? 0).clamp(
            0.0,
            100.0,
          )
        : 0.0;
    var discountPerUnit = allowItemDiscount
        ? (double.tryParse(_discountValueCtrl.text.trim()) ?? 0)
        : 0.0;
    if (discountPerUnit < 0) discountPerUnit = 0;
    if (price > 0 && discountPerUnit > price) discountPerUnit = price;

    Navigator.pop(
      context,
      SalesOrderLineItem(
        id: widget.initial?.id ?? '',
        name: _selectedItem!.displayName,
        sku: _selectedItem!.itemNumber,
        quantity: qty,
        unitPrice: price,
        originalPrice: catalog.defaultPrice,
        unit: unitName,
        itemId: itemId,
        unitMeasureId: unitId,
        enteredQuantity: qty,
        enteredUnitMeasureId: unitId,
        enteredUnitMeasureName: unitName,
        hasCategoryBinding: catalog.hasCategoryBinding,
        isUnitUom: catalog.isUnitUom,
        categoryUnitMeasureId: catalog.categoryUnitMeasureId,
        categoryUnitMeasureName: catalog.categoryUnitMeasureName,
        categoryRefRatio: catalog.categoryRefRatio,
        selectedUnitRefRatio: unitRatio,
        taxId: _savedTaxId(),
        taxPercentage: _taxPercentage,
        deductionPercentage: _deductionPercentage,
        discountPercent: percent.toDouble(),
        discountValue: discountPerUnit,
        lessPrice: _priceKey == _customPriceKey,
        dimensionsText: _dimensionsCtrl.text.trim(),
        additionalInfo: _additionalInfoCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AddQuotationLineItemFrame(
      child: AddQuotationLineItemForm(
        catalogItems: _catalogItems,
        customerId: widget.customerId,
        pageNumber: _pageNumber,
        hasNextPage: _hasNextPage,
        selectedItemId: _itemId,
        valueLabel: _selectedItem?.displayName,
        loadItems: widget.loadItems,
        onCatalogSelected: _onCatalogSelected,
        prices: _itemPrices,
        currencyLabel: widget.currencyLabel,
        unitMeasureId: _unitMeasureId,
        onUnitChanged: (value) {
          _unitMeasureId = value;
          _clampQuantity();
          setState(() {});
        },
        quantityController: _qtyCtrl,
        quantityChangedFrom: _quantityChangedFrom,
        quantityChangedTo: _quantityChangedTo,
        onQuantityEditingComplete: _onQuantityEditingComplete,
        priceKey: _priceKey,
        customPriceKey: _customPriceKey,
        onPriceKeyChanged: _onPriceKeyChanged,
        customPriceController: _customPriceCtrl,
        discountValueController: _discountValueCtrl,
        onDiscountValueChanged: _onDiscountValueChanged,
        discountPercentController: _discountPercentCtrl,
        onDiscountPercentChanged: _onDiscountPercentChanged,
        taxes: widget.taxes,
        taxId: _dropdownTaxId(),
        onTaxChanged: (value) => setState(() {
          if (widget.isTaxLocked) return;
          _userChoseTax = true;
          _applyTaxSelection(value);
        }),
        isTaxLocked: widget.isTaxLocked,
        dimensionsController: _dimensionsCtrl,
        additionalInfoController: _additionalInfoCtrl,
        onCancel: () => Navigator.pop(context),
        onSave: _save,
        catalogItem: _selectedItem,
      ),
    );
  }
}
