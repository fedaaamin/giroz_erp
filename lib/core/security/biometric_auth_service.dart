import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

enum BiometricAuthOutcome {
  success,
  skipped,
  failed,
  unavailable,
  canceled,
}

class BiometricAuthResult {
  const BiometricAuthResult(this.outcome, {this.detail});

  final BiometricAuthOutcome outcome;
  final String? detail;
}

class BiometricAuthService {
  BiometricAuthService({LocalAuthentication? auth})
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  /// Prefer fingerprint/Face ID when enrolled.
  /// If hardware missing / not enrolled → [skipped] (check-in still allowed).
  /// User cancel of real prompt → [canceled] (block).
  Future<BiometricAuthResult> authenticate({required String reason}) async {
    // Desktop / web: no sensor — skip, don't block attendance.
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return const BiometricAuthResult(BiometricAuthOutcome.skipped);
    }

    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      final available = await _auth.getAvailableBiometrics();

      if (!supported || (!canCheck && available.isEmpty)) {
        return const BiometricAuthResult(
          BiometricAuthOutcome.skipped,
          detail: 'Biometrics not available on device',
        );
      }

      final ok = await _auth.authenticate(
        localizedReason: reason,
        authMessages: const <AuthMessages>[
          AndroidAuthMessages(
            signInTitle: 'Verify identity',
            biometricHint: 'Touch sensor or use face',
            biometricRequiredTitle: 'Biometric required',
            cancelButton: 'Cancel',
            goToSettingsButton: 'Settings',
            goToSettingsDescription: 'Set up fingerprint or face unlock',
          ),
          IOSAuthMessages(
            cancelButton: 'Cancel',
            goToSettingsButton: 'Settings',
            goToSettingsDescription: 'Set up Face ID or Touch ID',
            lockOut: 'Biometrics locked. Unlock device and try again.',
          ),
        ],
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
          useErrorDialogs: true,
          sensitiveTransaction: false,
        ),
      );

      if (ok) {
        return const BiometricAuthResult(BiometricAuthOutcome.success);
      }
      return const BiometricAuthResult(BiometricAuthOutcome.canceled);
    } on PlatformException catch (e) {
      final code = e.code;
      final detail = e.message?.trim();

      // Not enrolled / no hardware → skip so check-in still works.
      if (code == 'NotAvailable' ||
          code == 'NotEnrolled' ||
          code == 'PasscodeNotSet' ||
          code == 'NotSupported' ||
          code == 'no_fragment_activity') {
        return BiometricAuthResult(
          BiometricAuthOutcome.skipped,
          detail: detail ?? code,
        );
      }
      if (code == 'UserCancel' ||
          code == 'SystemCancel' ||
          code == 'UserFallback') {
        return BiometricAuthResult(
          BiometricAuthOutcome.canceled,
          detail: detail ?? code,
        );
      }
      if (code == 'LockedOut' || code == 'PermanentlyLockedOut') {
        return BiometricAuthResult(
          BiometricAuthOutcome.failed,
          detail: detail ?? code,
        );
      }
      return BiometricAuthResult(
        BiometricAuthOutcome.failed,
        detail: detail ?? code,
      );
    } catch (e) {
      return BiometricAuthResult(
        BiometricAuthOutcome.failed,
        detail: e.toString(),
      );
    }
  }
}
