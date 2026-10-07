import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/crm/ui/screens/crm_analytics_page.dart';
import 'package:giroz_erp/features/dashboard/data/models/module_deep_link.dart';
import 'package:giroz_erp/features/dashboard/ui/screens/dashboard_page.dart';
import 'package:giroz_erp/features/hr/ui/screens/hr_hub_page.dart';
import 'package:giroz_erp/features/sales/ui/screens/sales_analytics_page.dart';
import 'package:giroz_erp/features/tasks/ui/screens/task_management_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key});

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  int _index = 0;
  int _moduleGen = 0;
  bool _exitDialogOpen = false;

  void _goHome() {
    if (_index != 0) {
      setState(() => _index = 0);
    }
  }

  void _openModule(int index, {int tab = 0}) {
    if (index == 4 && !context.read<ClaimsCubit>().canAccessCrmModule) return;
    if (index >= 1 && index <= 4) {
      ModuleDeepLink.setForModule(index, tab);
    }
    setState(() {
      if (_index == index) {
        _moduleGen++;
      }
      _index = index;
    });
  }

  Future<void> _confirmExit() async {
    if (_exitDialogOpen) return;
    _exitDialogOpen = true;

    final l10n = AppLocalizations.of(context);
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.exitConfirmTitle),
          content: Text(l10n.exitConfirmMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.exitConfirmTitle),
            ),
          ],
        );
      },
    );

    _exitDialogOpen = false;
    if (shouldExit == true) {
      await SystemNavigator.pop();
    }
  }

  Future<void> _onSystemBack() async {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }

    if (_index != 0) {
      _goHome();
      return;
    }

    await _confirmExit();
  }

  Widget _pageFor(int index) {
    return switch (index) {
      1 => SalesAnalyticsPage(onBack: _goHome),
      2 => HrHubPage(onBack: _goHome),
      3 => TaskManagementPage(onHome: _goHome),
      4 => CrmAnalyticsPage(onBack: _goHome),
      _ => DashboardPage(onOpenModule: _openModule),
    };
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _onSystemBack();
      },
      child: Scaffold(
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          reverseDuration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: (currentChild, _) =>
              currentChild ?? const SizedBox.shrink(),
          transitionBuilder: (child, animation) {
            final slide = Tween<Offset>(
              begin: const Offset(0.04, 0.015),
              end: Offset.zero,
            ).animate(animation);
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: slide, child: child),
            );
          },
          child: KeyedSubtree(
            key: ValueKey<String>('$_index-$_moduleGen'),
            child: _pageFor(_index),
          ),
        ),
      ),
    );
  }
}
