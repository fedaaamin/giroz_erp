import 'package:flutter/material.dart';
import 'package:giroz_erp/features/profile/domain/entities/user_profile.dart';
import 'package:giroz_erp/features/profile/presentation/widgets/profile_theme_colors.dart';

class ProfileHeaderSection extends StatelessWidget {
  const ProfileHeaderSection({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: profileBlue, width: 2),
                ),
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: profileBlue.withValues(alpha: 0.12),
                  child: const Icon(
                    Icons.person,
                    size: 48,
                    color: profileBlue,
                  ),
                ),
              ),
              const Positioned(
                right: 4,
                bottom: 4,
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: profileBlue,
                  child: Icon(Icons.edit, size: 14, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            profile.displayName,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          Text(
            profile.email,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: profileBlue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              profile.role,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
