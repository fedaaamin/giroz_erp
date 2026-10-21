import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_item_prices.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_dropdown_field.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_catalog_item_dropdown.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

const String _customPriceKey = '__custom__';

Future<SalesOrderLineItem?> showAddQuotationLineItemSheet({
  required BuildContext context,
  required List<QuotationCatalogItem> catalogItems,
  required List<QuotationLookupOption> taxes,
  required String customerId,
  required int pageNumber,
  required bool hasNextPage,
  SalesOrderLineItem? initial,
  String currencyLabel = 'EGP',
  Future<QuotationItemsPage> Function({
    required String customerId,
    required int pageNumber,
    int pageSize,
  })? loadItems,
}) {
  return showDialog<SalesOrderLineItem>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) => AddQuotationLineItemSheet(
      catalogItems: catalogItems,
      taxes: taxes,
      customerId: customerId,
      pageNumber: pageNumber,
      hasNextPage: hasNextPage,
      initial: initial,
      currencyLabel: currencyLabel,
      loadItems: loadItems,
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
    this.loadItems,
  });

  final List<QuotationCatalogItem> catalogItems;
  final List<QuotationLookupOption> taxes;
  final String customerId;
  final int pageNumber;
  final bool hasNextPage;
  final SalesOrderLineItem? initial;
  final String currencyLabel;
  final Future<QuotationItemsPage> Function({
    required String customerId,
    required int pageNumber,
    int pageSize,
  })? loadItems;

  @override
  State<AddQuotationLineItemSheet> createState() =>
      _AddQuotationLineItemSheetState();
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
  late final TextEditingController _customPriceCtrl;
  late final TextEditingController _discountValueCtrl;
  late final TextEditingController _discountPercentCtrl;
  bool _syncingDiscount = false;

  @override
  void initState() {
    super.initState();
    _catalogItems = List<QuotationCatalogItem>.from(widget.catalogItems);
    _pageNumber = widget.pageNumber;
    _hasNextPage = widget.hasNextPage;
    final initial = widget.initial;
    _itemId = initial?.itemId.isNotEmpty == true ? initial!.itemId : null;
    _unitMeasureId = initial?.unitMeasureId.isNotEmpty == true
        ? initial!.unitMeasureId
        : null;
    final savedTaxId = initial?.taxId.trim() ?? '';
    final configuredTaxId = _configuredTaxId();
    _taxId = savedTaxId.isNotEmpty
        ? savedTaxId
        : (configuredTaxId ??
            (initial == null && widget.taxes.isNotEmpty
                ? widget.taxes.first.id
                : null));
    final usingSavedTax = savedTaxId.isNotEmpty;
    _taxPercentage = usingSavedTax
        ? (initial?.taxPercentage ?? 0)
        : (_percentageForTaxId(_taxId) ?? 0);
    _deductionPercentage = usingSavedTax
        ? (initial?.deductionPercentage ?? 0)
        : _deductionForTaxId(_taxId);
    _qtyCtrl = TextEditingController(text: (initial?.quantity ?? 1).toString());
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
    if (initial?.lessPrice == true) {
      _priceKey = _customPriceKey;
    }
    _qtyCtrl.addListener(_onQtyOrPriceChanged);
    _customPriceCtrl.addListener(_onQtyOrPriceChanged);
    if (_itemId != null) {
      _applyCatalogItem(_itemId!);
    }
  }

  @override
  void dispose() {
    _qtyCtrl
      ..removeListener(_onQtyOrPriceChanged)
      ..dispose();
    _customPriceCtrl
      ..removeListener(_onQtyOrPriceChanged)
      ..dispose();
    _discountValueCtrl.dispose();
    _discountPercentCtrl.dispose();
    super.dispose();
  }

  QuotationCatalogItem? _findCatalogItem(String itemId) {
    for (final item in _catalogItems) {
      if (item.itemId == itemId) return item;
    }
    return null;
  }

  String? _configuredTaxId() {
    return context.read<CompanyConfigCubit>().state.modules.matchingDefaultTaxId(
      [for (final tax in widget.taxes) tax.id],
    );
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
    _syncDiscountFromPercent();
  }

  /// Discount Value is **per unit**; % = value / unitPrice.
  void _syncDiscountFromPercent() {
    if (_syncingDiscount) return;
    _syncingDiscount = true;
    final percent = double.tryParse(_discountPercentCtrl.text.trim()) ?? 0;
    final clamped = percent.clamp(0.0, 100.0);
    final unitPrice = _unitPrice;
    final value = unitPrice * (clamped / 100);
    _discountValueCtrl.text = value == 0 ? '' : value.toStringAsFixed(2);
    _syncingDiscount = false;
    setState(() {});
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
    if (sameItem &&
        initial.unitMeasureId.isNotEmpty &&
        prices.unitsForSales.any((u) => u.id == initial.unitMeasureId)) {
      unitId = initial.unitMeasureId;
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
    final prices = _itemPrices;
    if (prices == null) return;
    final parsed = int.tryParse(_qtyCtrl.text.trim());
    if (parsed == null) return;
    var qty = parsed;
    final minLimit = prices.minSalesLimit;
    final maxLimit = prices.maxSalesLimit;
    if (minLimit != null && qty < minLimit.ceil()) {
      qty = minLimit.ceil();
    }
    if (maxLimit != null && qty > maxLimit.floor()) {
      qty = maxLimit.floor();
    }
    if (qty != parsed) {
      _qtyCtrl.text = qty.toString();
    }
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
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    final price = _resolvedPrice();
    if (qty <= 0 || price == null || price < 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.itemPriceRequired)));
      return;
    }

    var unitName = 'pc';
    final unitId = _unitMeasureId ?? '';
    for (final option in _itemPrices!.unitsForSales) {
      if (option.id == unitId) {
        unitName = option.name;
        break;
      }
    }

    final percent = (double.tryParse(_discountPercentCtrl.text.trim()) ?? 0)
        .clamp(0.0, 100.0);
    var discountPerUnit = double.tryParse(_discountValueCtrl.text.trim()) ?? 0;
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
        originalPrice: _selectedItem!.defaultPrice,
        unit: unitName,
        itemId: itemId,
        unitMeasureId: unitId,
        taxId: _savedTaxId(),
        taxPercentage: _taxPercentage,
        deductionPercentage: _deductionPercentage,
        discountPercent: percent.toDouble(),
        discountValue: discountPerUnit,
        lessPrice: _priceKey == _customPriceKey,
        dimensionsText: _selectedItem!.dimensionsText,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final prices = _itemPrices;
    final showCustomPrice = _priceKey == _customPriceKey;
    final units = prices?.unitsForSales ?? const <QuotationItemUnitOption>[];
    final priceOptions =
        prices?.priceOptions ?? const <QuotationItemPriceOption>[];
    final showDimensions =
        context.read<CompanyConfigCubit>().state.modules.itemDimensions;
    final dimensions = showDimensions
        ? (_selectedItem?.dimensionsText.trim() ?? '')
        : '';

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.addItem,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                QuotationCatalogItemDropdown(
                  label: l10n.lineItems,
                  hint: l10n.addItem,
                  catalogItems: _catalogItems,
                  customerId: widget.customerId,
                  pageNumber: _pageNumber,
                  hasNextPage: _hasNextPage,
                  selectedItemId: _itemId,
                  valueLabel: _selectedItem?.displayName,
                  loadItems: widget.loadItems,
                  onSelected: _onCatalogSelected,
                ),
                if (dimensions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    dimensions,
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ],
                if (_itemId != null && prices != null) ...[
                  const SizedBox(height: 12),
                  SalesDropdownField<String>(
                    key: ValueKey('uom_${_itemId}_${units.length}'),
                    label: l10n.unit,
                    value: _unitMeasureId,
                    enabled: units.isNotEmpty,
                    items: [
                      for (final unit in units)
                        DropdownMenuItem(
                          value: unit.id,
                          child: Text(unit.name),
                        ),
                    ],
                    onChanged: (value) =>
                        setState(() => _unitMeasureId = value),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _qtyCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l10n.quantity),
                    onEditingComplete: _clampQuantity,
                    onTapOutside: (_) => _clampQuantity(),
                  ),
                  const SizedBox(height: 12),
                  SalesDropdownField<String>(
                    key: ValueKey('price_${_itemId}_${priceOptions.length}'),
                    label: '${l10n.unitPrice} (${widget.currencyLabel})',
                    value: _priceKey,
                    hint: l10n.unitPrice,
                    items: [
                      for (final option in priceOptions)
                        DropdownMenuItem(
                          value: option.key,
                          child: Text(
                            '${option.label}: ${option.amount.toStringAsFixed(2)}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      DropdownMenuItem(
                        value: _customPriceKey,
                        child: Text(l10n.customize),
                      ),
                    ],
                    onChanged: _onPriceKeyChanged,
                  ),
                  if (showCustomPrice) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _customPriceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText:
                            '${l10n.unitPrice} ',
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: _discountValueCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText:
                          '${l10n.discountValue} (${widget.currencyLabel})',
                    ),
                    onChanged: _onDiscountValueChanged,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _discountPercentCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.discountPercent,
                    ),
                    onChanged: _onDiscountPercentChanged,
                  ),
                  const SizedBox(height: 12),
                  SalesDropdownField<String>(
                    label: l10n.taxes,
                    value: _dropdownTaxId(),
                    hint: l10n.taxes,
                    enabled: widget.taxes.isNotEmpty,
                    items: [
                      for (final tax in widget.taxes)
                        if (tax.id.trim().isNotEmpty)
                          DropdownMenuItem(
                          value: tax.id,
                          child: Text(
                            tax.percentage > 0 ? '${tax.name} ' : tax.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) => setState(() {
                      _userChoseTax = true;
                      _applyTaxSelection(value);
                    }),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.cancel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                        ),
                        child: Text(l10n.save),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
