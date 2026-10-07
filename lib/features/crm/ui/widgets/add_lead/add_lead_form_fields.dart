import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class AddLeadSectionCard extends StatelessWidget {
  const AddLeadSectionCard({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.75),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class AddLeadLabeledField extends StatelessWidget {
  const AddLeadLabeledField({
    super.key,
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

InputDecoration addLeadFieldDecoration(
  BuildContext context, {
  String? hint,
  IconData? icon,
  String? prefixText,
  String? errorText,
}) {
  final scheme = Theme.of(context).colorScheme;
  final errorBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: scheme.error, width: 1.4),
  );

  return InputDecoration(
    hintText: hint,
    errorText: errorText,
    errorMaxLines: 2,
    prefixIcon: icon == null
        ? null
        : Icon(icon, color: scheme.onSurfaceVariant, size: 22),
    prefixText: prefixText == null ? null : '$prefixText ',
    prefixStyle: TextStyle(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
      fontFamily: 'monospace',
    ),
    filled: true,
    fillColor: scheme.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: scheme.outlineVariant),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: scheme.outlineVariant),
    ),
    focusedBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
      borderSide: BorderSide(color: AppColors.secondary, width: 1.4),
    ),
    errorBorder: errorBorder,
    focusedErrorBorder: errorBorder,
  );
}

class AddLeadIconTextField extends StatelessWidget {
  const AddLeadIconTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.icon,
    this.prefixText,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.validator,
    this.errorText,
  });

  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final String? prefixText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      validator: validator,
      decoration: addLeadFieldDecoration(
        context,
        hint: hint,
        icon: icon,
        prefixText: prefixText,
        errorText: errorText,
      ),
    );
  }
}

class AddLeadDropdownField<T> extends StatelessWidget {
  const AddLeadDropdownField({
    super.key,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
    required this.icon,
    this.hint,
    this.enabled = true,
    this.errorText,
  });

  final T? value;
  final List<T> items;
  final String Function(T) labelOf;
  final ValueChanged<T?> onChanged;
  final IconData icon;
  final String? hint;
  final bool enabled;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selected = value != null && items.contains(value) ? value : null;

    return ButtonTheme(
      alignedDropdown: true,
      child: InputDecorator(
        decoration: addLeadFieldDecoration(
          context,
          errorText: errorText,
        ).copyWith(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        ),
        isEmpty: selected == null,
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: selected,
            isExpanded: true,
            hint: hint == null
                ? null
                : Text(
                    hint!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
            icon: Icon(icon, color: scheme.onSurfaceVariant),
            borderRadius: BorderRadius.circular(12),
            selectedItemBuilder: (context) => [
              for (final item in items)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    labelOf(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            items: [
              for (final item in items)
                DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    labelOf(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: enabled ? onChanged : null,
          ),
        ),
      ),
    );
  }
}
