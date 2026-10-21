import 'package:flutter/material.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_all_details_dialog.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_card_nudge.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_detail_rows.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_open_hint.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_section_header.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_tappable_card.dart';

class ProfileDetailSection extends StatelessWidget {
  const ProfileDetailSection({
    super.key,
    required this.title,
    required this.rows,
    this.trailing,
  });

  final String title;
  final List<Widget> rows;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final preview = rows.take(3).toList();
    final hasMore = rows.length > preview.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileSectionHeader(title: title, trailing: trailing),
        const SizedBox(height: 8),
        ProfileCardNudge(
          enabled: hasMore,
          child: ProfileTappableCard(
            onTap: hasMore ? () => _openAll(context) : null,
            child: _preview(preview, hasMore),
          ),
        ),
      ],
    );
  }

  void _openAll(BuildContext context) {
    showProfileAllDetailsDialog(context, title: title, rows: rows);
  }
}

Widget _preview(List<Widget> preview, bool hasMore) {
  if (!hasMore) return ProfileDetailRows(rows: preview);
  return Column(
    children: [
      ProfileDetailRows(rows: preview),
      const SizedBox(height: 12),
      const ProfileOpenHint(),
    ],
  );
}
