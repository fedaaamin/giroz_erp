import 'package:flutter/material.dart';

class ProfileDetailRows extends StatelessWidget {
  const ProfileDetailRows({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Column(children: _stackedRows(rows));
  }
}

List<Widget> _stackedRows(List<Widget> rows) {
  final children = <Widget>[];
  for (var index = 0; index < rows.length; index++) {
    if (index > 0) children.add(const Divider(height: 20));
    children.add(rows[index]);
  }
  return children;
}
