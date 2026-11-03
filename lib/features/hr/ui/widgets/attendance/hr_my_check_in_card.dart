import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/security/biometric_auth_service.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/hr/data/models/attendance_models.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repository.dart';
import 'package:giroz_erp/features/hr/ui/screens/my_attendance_page.dart';
import 'package:giroz_erp/features/hr/ui/widgets/attendance/hr_check_in_gps.dart';
import 'package:giroz_erp/features/hr/ui/widgets/attendance/hr_my_check_in_card_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Manager self check-in — fingerprint + GPS + personal attendance APIs.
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

  final BiometricAuthService _biometric = sl<BiometricAuthService>();
  final HrRepository _remote = sl<HrRepository>();
  final HrCheckInGps _gps = const HrCheckInGps();

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
    unawaited(_bootstrap());
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    await Future.wait([_loadToday(), _refreshLocation()]);
  }

  Future<void> _loadToday() async {
    try {
      final today = await _remote.getAttendanceToday();
      if (!mounted || today == null) return;
      setState(() {
        _checkedIn = today.isCheckedIn;
        _withinZone = today.isWithinGeofence ?? _withinZone;
        final loc = (today.checkInLocation ?? today.checkOutLocation)?.trim();
        if (loc != null && loc.isNotEmpty) {
          _locationLabel = loc;
        }
      });
    } catch (_) {
      // Keep GPS-based UI if today fails.
    }
  }

  Future<void> _refreshLocation() async {
    final position = await _gps.resolve();
    if (!mounted) return;
    setState(() {
      if (position == null) {
        _withinZone ??= null;
        _locationLabel ??= null;
      } else {
        _withinZone ??= true;
        _locationLabel ??=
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

      var wantCheckOut = _checkedIn;
      AttendanceTodayModel result;

      try {
        result = wantCheckOut
            ? await _remote.checkOut(
                latitude: position.latitude,
                longitude: position.longitude,
              )
            : await _remote.checkIn(
                latitude: position.latitude,
                longitude: position.longitude,
              );
      } on ApiException catch (e) {
        final msg = '${e.message} ${e.errors.join(' ')}'.toLowerCase();
        final alreadyIn = !wantCheckOut &&
            (msg.contains('already') ||
                msg.contains('checked in') ||
                msg.contains('check-in') ||
                msg.contains('checkin') ||
                msg.contains('open session') ||
                msg.contains('موجود'));
        if (!alreadyIn) rethrow;

        await _remote.checkOut(
          latitude: position.latitude,
          longitude: position.longitude,
        );
        result = await _remote.checkIn(
          latitude: position.latitude,
          longitude: position.longitude,
        );
        wantCheckOut = false;
      }

      if (!mounted) return;
      final locLabel =
          '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
      setState(() {
        _checkedIn = result.isCheckedIn;
        _withinZone = result.isWithinGeofence ?? true;
        _locationLabel = result.isWithinGeofence == true
            ? 'Within office zone'
            : (result.checkInLocation ??
                result.checkOutLocation ??
                locLabel);
      });
      _snack(wantCheckOut ? l10n.hrCheckedOut : l10n.hrCheckedIn);
      unawaited(_loadToday());
    } on ApiException catch (e) {
      if (!mounted) return;
      final detail = e.errors.isEmpty
          ? e.message
          : '${e.message}: ${e.errors.join(', ')}';
      _snack(detail);
    } catch (_) {
      if (!mounted) return;
      _snack(l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _employeeName() {
    final auth = context.read<AuthCubit>().state;
    final name = auth is AuthSuccess ? auth.user.displayName.trim() : '';
    return name.isEmpty ? 'Me' : name;
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  void _openMyAttendance() {
    Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => MyAttendancePage(
          employeeName: _employeeName(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final time = DateFormat('hh:mm a').format(_now);
    final location = _locationLabel ?? l10n.hrEnableLocation;

    return HrMyCheckInCardBody(
      checkedIn: _checkedIn,
      busy: _busy,
      time: time,
      location: location,
      withinZone: _withinZone,
      onToggle: _toggle,
      onViewAll: _openMyAttendance,
    );
  }
}
