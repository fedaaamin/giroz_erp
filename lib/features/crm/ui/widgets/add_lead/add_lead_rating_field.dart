import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class AddLeadRatingField extends StatelessWidget {
  const AddLeadRatingField({
    super.key,
    required this.rating,
    required this.onChanged,
    this.maxStars = 5,
  });

  final int rating;
  final ValueChanged<int> onChanged;
  final int maxStars;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final clamped = rating.clamp(0, maxStars);

    return Row(
      children: List.generate(maxStars, (index) {
        final starValue = index + 1;
        final filled = starValue <= clamped;
        return IconButton(
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          onPressed: () {
            if (clamped == starValue) {
              onChanged(0);
              return;
            }
            onChanged(starValue);
          },
          icon: Icon(
            filled ? Icons.star_rounded : Icons.star_outline_rounded,
            size: 28,
            color: filled ? AppColors.secondary : scheme.outlineVariant,
          ),
        );
      }),
    );
  }
}
