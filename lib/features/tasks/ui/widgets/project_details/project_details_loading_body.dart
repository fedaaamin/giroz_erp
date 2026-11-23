import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class ProjectDetailsLoadingBody extends StatelessWidget {
  const ProjectDetailsLoadingBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.secondary),
    );
  }
}
