import 'package:flutter/material.dart';
import 'package:giroz_erp/app.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:giroz_erp/core/di/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  // Restore once here — never from Widget.build (avoids disposed-view races on web).
  sl<AuthCubit>().restoreSession();
  runApp(const GirozErpApp());
}
