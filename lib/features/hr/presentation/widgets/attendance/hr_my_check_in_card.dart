import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/security/biometric_auth_service.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_state.dart';
import 'package:giroz_erp/features/hr/domain/entities/attendance.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/attendance_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/attendance_state.dart';
import 'package:giroz_erp/features/hr/presentation/pages/my_attendance_page.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/attendance/hr_check_in_gps.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/attendance/hr_my_check_in_card_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Manager self check-in — fingerprint + GPS, no attendance API.
class HrMyCheckInCard extends StatefulWidget {
  const HrMyCheckInCard({super.key});

  @override
  State<HrMyCheckInCard> createState() => _HrMyCheckInCardState();
}

class _HrMyCheckInCardState extends State<HrMyCheckInCard> {
  late DateTime _now;
  Timer? _clock;
  bool _checkedIn = false;
  bool _busy = false;
  bool? _withinZone;
  String? _locationLabel;
  bool _syncedOpenSession = false;

  final BiometricAuthService _biometric = sl<BiometricAuthService>();
  final HrCheckInGps _gps = const HrCheckInGps();

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
    unawaited(_refreshLocation());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_syncedOpenSession) return;
    _syncedOpenSession = true;
    _checkedIn = _openSessionToday() != null;
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  Future<void> _refreshLocation() async {
    final position = await _gps.resolve();
    if (!mounted) return;
    setState(() {
      if (position == null) {
        _withinZone = null;
        _locationLabel = null;
      } else {
        _withinZone = true;
        _locationLabel =
            '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
      }
    });
  }

  Future<void> _toggle() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);

    setState(() => _busy = true);
    try {
      final position = await _gps.resolve(required: true);
      if (!mounted) return;
      if (position == null) {
        _snack(
          'Enable GPS + location permission, then try check-in again',
        );
        return;
      }

      final bio = await _biometric.authenticate(
        reason: _checkedIn
            ? l10n.hrBiometricReasonCheckOut
            : l10n.hrBiometricReasonCheckIn,
      );
      if (!mounted) return;

      if (bio.outcome == BiometricAuthOutcome.canceled ||
          bio.outcome == BiometricAuthOutcome.failed) {
        final base = bio.outcome == BiometricAuthOutcome.canceled
            ? l10n.hrBiometricCanceled
            : l10n.hrBiometricRequired;
        final detail = bio.detail?.trim();
        _snack(detail == null || detail.isEmpty ? base : '$base ($detail)');
        return;
      }

      final locLabel =
          '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
      final checkingOut = _checkedIn;
      await _persistLocalAttendance(checkingOut: checkingOut);
      if (!mounted) return;

      setState(() {
        _checkedIn = !checkingOut;
        _withinZone = true;
        _locationLabel = locLabel;
      });
      _snack(_checkedIn ? l10n.hrCheckedIn : l10n.hrCheckedOut);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _employeeName() {
    final auth = context.read<AuthCubit>().state;
    final name = auth is AuthSuccess ? auth.user.displayName.trim() : '';
    return name.isEmpty ? 'Me' : name;
  }

  Attendance? _openSessionToday() {
    final key = _employeeName().toLowerCase();
    final now = DateTime.now();
    for (final item in context.read<AttendanceCubit>().state.items) {
      if (item.employeeName.trim().toLowerCase() != key) continue;
      if (item.date.year != now.year ||
          item.date.month != now.month ||
          item.date.day != now.day) {
        continue;
      }
      if (!item.hasCheckedOut) return item;
    }
    return null;
  }

  List<Attendance> _myItems() {
    final key = _employeeName().toLowerCase();
    final items = context
        .read<AttendanceCubit>()
        .state
        .items
        .where((e) => e.employeeName.trim().toLowerCase() == key)
        .toList(growable: false)
      ..sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  Future<void> _persistLocalAttendance({required bool checkingOut}) async {
    final cubit = context.read<AttendanceCubit>();
    final name = _employeeName();
    final stamp = DateFormat('HH:mm:ss').format(DateTime.now());
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);

    if (checkingOut) {
      final open = _openSessionToday();
      if (open != null) {
        await cubit.update(
          open.copyWith(checkOut: stamp, status: 'Present'),
        );
        return;
      }
      await cubit.add(
        Attendance(
          id: 'me-${now.millisecondsSinceEpoch}',
          employeeName: name,
          department: 'Administration',
          date: day,
          checkIn: stamp,
          checkOut: stamp,
          status: 'Present',
        ),
      );
      return;
    }

    await cubit.add(
      Attendance(
        id: 'me-${now.millisecondsSinceEpoch}',
        employeeName: name,
        department: 'Administration',
        date: day,
        checkIn: stamp,
        status: 'Present',
      ),
    );
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  void _openMyAttendance() {
    final name = _employeeName();
    Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => MyAttendancePage(
          localOnly: true,
          employeeName: name,
          localItems: _myItems(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final time = DateFormat('hh:mm a').format(_now);
    final location = _locationLabel ?? l10n.hrEnableLocation;

    return BlocListener<AttendanceCubit, AttendanceState>(
      listenWhen: (p, n) => p.items != n.items,
      listener: (context, state) {
        if (_busy) return;
        final open = _openSessionToday() != null;
        if (open != _checkedIn) {
          setState(() => _checkedIn = open);
        }
      },
      child: HrMyCheckInCardBody(
        checkedIn: _checkedIn,
        busy: _busy,
        time: time,
        location: location,
        withinZone: _withinZone,
        onToggle: _toggle,
        onViewAll: _openMyAttendance,
      ),
    );
  }
}
