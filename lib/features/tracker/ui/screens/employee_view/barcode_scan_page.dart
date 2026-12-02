import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

class BarcodeScanPage extends StatefulWidget {
  const BarcodeScanPage({super.key});

  @override
  State<BarcodeScanPage> createState() => _BarcodeScanPageState();
}

class _BarcodeScanPageState extends State<BarcodeScanPage> {
  MobileScannerController? _controller;
  final _manual = TextEditingController();
  bool _busy = false;

  bool get _cameraScanSupported {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  void initState() {
    super.initState();
    if (_cameraScanSupported) {
      _controller = MobileScannerController();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _manual.dispose();
    super.dispose();
  }

  Product? _find(MasterData master, String code) {
    final c = code.trim();
    if (c.isEmpty) return null;
    for (final p in master.products) {
      if (p.barcode == c ||
          p.sku == c ||
          p.barcode.toLowerCase() == c.toLowerCase() ||
          p.sku.toLowerCase() == c.toLowerCase()) {
        return p;
      }
    }
    return null;
  }

  Future<void> _apply(String code) async {
    if (_busy) return;
    final l10n = TrackerL10n.of(context);
    final session = context.read<TrackerSessionCubit>().state;
    final master = session.master;
    if (master == null) return;
    final product = _find(master, code);
    if (product == null) {
      if (mounted) context.showError(l10n.barcodeNotFound);
      return;
    }
    setState(() => _busy = true);
    await _controller?.stop();
    final customerId =
        session.cart.customerId ??
        session.activeVisit?.customerId ??
        (master.journey.isEmpty ? null : master.journey.first.customerId);
    if (!mounted) return;
    if (customerId != null && session.cart.customerId == null) {
      context.read<TrackerSessionCubit>().setCart(
        session.cart.copyWith(customerId: customerId),
      );
    }
    final customer = customerId == null ? null : master.customer(customerId);
    final list = customer != null
        ? master.priceList(customer.priceListId)
        : (master.priceLists.isEmpty ? null : master.priceLists.first);
    if (list == null) {
      setState(() => _busy = false);
      return;
    }
    final inCart = context
        .read<TrackerSessionCubit>()
        .state
        .cart
        .lines
        .where((l) => l.productId == product.id)
        .fold(0.0, (a, l) => a + l.qtyBase);
    if (inCart + 1 > master.stockOf(product.id)) {
      context.showError(l10n.overStock);
      setState(() => _busy = false);
      await _controller?.start();
      return;
    }
    context.read<TrackerSessionCubit>().addLine(product, list, qty: 1);
    context.showOk(l10n.barcodeAdded(product.label(l10n.isAr)));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final cam = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                  Expanded(
                    child: Text(
                      l10n.scanBarcode,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  if (cam != null)
                    IconButton(
                      onPressed: () => cam.toggleTorch(),
                      icon: const Icon(Icons.flash_on, color: Colors.white),
                    )
                  else
                    const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: cam == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.cameraUnavailableDesktop,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    )
                  : MobileScanner(
                      controller: cam,
                      onDetect: (cap) {
                        final code = cap.barcodes
                            .where(
                              (b) =>
                                  b.rawValue != null &&
                                  b.rawValue!.trim().isNotEmpty,
                            )
                            .firstOrNull
                            ?.rawValue;
                        if (code != null) _apply(code);
                      },
                      errorBuilder: (context, error) => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l10n.cameraUnavailable,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _manual,
                      style: const TextStyle(color: Colors.white),
                      textInputAction: TextInputAction.done,
                      onSubmitted: _apply,
                      decoration: InputDecoration(
                        hintText: l10n.typeBarcodeHint,
                        hintStyle: const TextStyle(color: Colors.white70),
                        filled: true,
                        fillColor: Colors.white12,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () => _apply(_manual.text),
                    style: IconButton.styleFrom(
                      backgroundColor: TrackerColors.fill,
                    ),
                    icon: const Icon(Icons.check),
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
