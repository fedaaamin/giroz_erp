import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

class StockRow extends StatelessWidget {
  const StockRow({
    super.key,
    required this.product,
    required this.expected,
    required this.controller,
    required this.checked,
    required this.locked,
    required this.onCheck,
    required this.l10n,
  });

  final String product;
  final double expected;
  final TextEditingController controller;
  final bool checked;
  final bool locked;
  final VoidCallback onCheck;
  final TrackerL10n l10n;

  @override
  Widget build(BuildContext context) {
    final fieldBorder = BorderSide(
      color: locked ? TrackerColors.border : TrackerColors.primary,
      width: locked ? 1 : 1.4,
    );
    return Row(
      children: [
        Expanded(
          child: Text(
            product,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: TrackerColors.primary,
            ),
          ),
        ),
        Text(
          AppFormat.qty(expected),
          style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 72,
          height: 36,
          child: TextField(
            controller: controller,
            enabled: !locked,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: locked ? TrackerColors.textMuted : TrackerColors.text,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: locked ? TrackerColors.surface : TrackerColors.card,
              hintText: locked ? null : l10n.qtyEditableHint,
              hintStyle: TextStyle(
                fontSize: 10,
                color: TrackerColors.textMuted,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 6,
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 18,
                minHeight: 18,
              ),
              prefixIcon: locked
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Icon(
                        Icons.edit_outlined,
                        size: 14,
                        color: TrackerColors.primary.withValues(alpha: 0.7),
                      ),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: fieldBorder,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: fieldBorder,
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: TrackerColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: TrackerColors.primary, width: 2),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: locked ? null : onCheck,
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: checked ? TrackerColors.success : Colors.transparent,
              border: Border.all(
                color: checked ? TrackerColors.success : TrackerColors.border,
                width: 2,
              ),
            ),
            child: checked
                ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                : null,
          ),
        ),
      ],
    );
  }
}
