import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class HrProfileAvatarSection extends StatelessWidget {
  const HrProfileAvatarSection({
    super.key,
    required this.initials,
    required this.imageUrl,
  });

  final String initials;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl.trim();
    return Container(
      width: 128,
      height: 128,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppColors.secondary.withValues(alpha: 0.12),
        border: Border.all(color: const Color(0xFFDEE8FF), width: 2),
        image: url.isEmpty
            ? null
            : DecorationImage(
                image: NetworkImage(url),
                fit: BoxFit.cover,
                onError: (_, _) {},
              ),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: url.isEmpty
          ? Text(
              initials,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                color: AppColors.secondary,
              ),
            )
          : null,
    );
  }
}
