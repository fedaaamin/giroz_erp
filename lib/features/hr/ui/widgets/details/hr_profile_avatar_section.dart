import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class HrProfileAvatarSection extends StatelessWidget {
  const HrProfileAvatarSection({
    super.key,
    required this.initials,
    required this.avatarBytes,
    required this.onEditPhoto,
  });

  final String initials;
  final Uint8List? avatarBytes;
  final VoidCallback onEditPhoto;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 128,
          height: 128,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: AppColors.secondary.withValues(alpha: 0.12),
            border: Border.all(color: const Color(0xFFDEE8FF), width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          alignment: Alignment.center,
          child: avatarBytes != null
              ? Image.memory(
                  avatarBytes!,
                  fit: BoxFit.cover,
                  width: 128,
                  height: 128,
                )
              : Text(
                  initials,
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    color: AppColors.secondary,
                  ),
                ),
        ),
        Positioned(
          right: -6,
          bottom: -6,
          child: Material(
            color: const Color(0xFF004AC6),
            shape: const CircleBorder(),
            elevation: 3,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onEditPhoto,
              child: const SizedBox(
                width: 32,
                height: 32,
                child: Icon(Icons.edit_rounded, size: 16, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
