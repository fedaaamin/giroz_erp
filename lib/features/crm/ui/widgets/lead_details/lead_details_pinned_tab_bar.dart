import 'package:flutter/material.dart';

class LeadDetailsPinnedTabBar extends StatelessWidget {
  const LeadDetailsPinnedTabBar({
    super.key,
    required this.tabBar,
    required this.backgroundColor,
  });

  final TabBar tabBar;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: LeadDetailsTabBarHeaderDelegate(
        tabBar: tabBar,
        backgroundColor: backgroundColor,
      ),
    );
  }
}

class LeadDetailsTabBarHeaderDelegate extends SliverPersistentHeaderDelegate {
  LeadDetailsTabBarHeaderDelegate({
    required this.tabBar,
    required this.backgroundColor,
  });

  final TabBar tabBar;
  final Color backgroundColor;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: backgroundColor,
      elevation: overlapsContent ? 1 : 0,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant LeadDetailsTabBarHeaderDelegate oldDelegate) {
    return tabBar != oldDelegate.tabBar ||
        backgroundColor != oldDelegate.backgroundColor;
  }
}
