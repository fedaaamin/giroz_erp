import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/security/biometric_auth_service.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_state.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/attendance_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/attendance_state.dart';
import 'package:giroz_erp/features/hr/domain/entities/attendance.dart';
import 'package:giroz_erp/features/hr/presentation/pages/my_attendance_page.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_employee_dashboard_widgets.dart';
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
    final position = await _resolvePosition();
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
      final position = await _resolvePosition(required: true);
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
        _snack(
          detail == null || detail.isEmpty ? base : '$base ($detail)',
        );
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

  Future<Position?> _resolvePosition({bool required = false}) async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (required) {
        try {
          await Geolocator.openLocationSettings();
        } catch (_) {}
      }
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) return null;
    if (permission == LocationPermission.deniedForever) {
      if (required) {
        try {
          await Geolocator.openAppSettings();
        } catch (_) {}
      }
      return null;
    }

    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        final age = DateTime.now().difference(last.timestamp);
        if (!age.isNegative && age <= const Duration(minutes: 5)) {
          return last;
        }
      }
    } catch (_) {}

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 8),
        ),
      );
    } catch (_) {}

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );
    } catch (_) {}

    try {
      return await Geolocator.getLastKnownPosition();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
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
      child: Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.fingerprint_rounded,
                  color: AppColors.secondary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.myAttendance,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      time,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _openMyAttendance,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.secondary,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l10n.viewAll,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          HrEmployeeDashStatusPill(
            checkedIn: _checkedIn,
            label: _checkedIn ? l10n.hrCheckedIn : l10n.hrCheckedOut,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _busy ? null : _toggle,
              style: FilledButton.styleFrom(
                backgroundColor: _checkedIn
                    ? AppColors.accentAmber
                    : AppColors.accentGreen,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    AppColors.accentGreen.withValues(alpha: 0.55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      _checkedIn
                          ? Icons.logout_rounded
                          : Icons.fingerprint_rounded,
                      size: 22,
                    ),
              label: Text(
                _checkedIn ? l10n.hrCheckOut : l10n.hrCheckIn,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.location_on_rounded,
                size: 15,
                color: _withinZone == false
                    ? AppColors.danger
                    : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    );
  }
}
