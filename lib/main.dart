import 'package:flutter/material.dart';
import 'package:flutter_driver/driver_extension.dart';
import 'package:giroz_erp/app.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/core/di/injection_container.dart';

Future<void> main() async {
  if (const bool.fromEnvironment('ENABLE_FLUTTER_DRIVER')) {
    enableFlutterDriverExtension();
  }
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  // Restore once here — never from Widget.build (avoids disposed-view races on web).
  sl<AuthCubit>().restoreSession();
  runApp(const GirozErpApp());
}
