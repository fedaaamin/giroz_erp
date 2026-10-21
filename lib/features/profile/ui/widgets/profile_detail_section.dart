import 'package:flutter/material.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_card.dart';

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: 8),
        ProfileCard(child: Column(children: _rowsWithDividers(rows))),
      ],
    );
  }
}

List<Widget> _rowsWithDividers(List<Widget> rows) {
  final children = <Widget>[];
  for (var index = 0; index < rows.length; index++) {
    if (index > 0) children.add(const Divider(height: 20));
    children.add(rows[index]);
  }
  return children;
}
