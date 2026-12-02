import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/day/attendance_done_banner.dart';

/// Primary Day Start attendance CTA (filled when pending, banner when done).
class AttendanceButton extends StatelessWidget {
  const AttendanceButton({
    super.key,
    required this.label,
    required this.loading,
    required this.enabled,
    required this.done,
    required this.onPressed,
  });

  final String label;
  final bool loading;
  final bool enabled;
  final bool done;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    if (done) {
      return AttendanceDoneBanner(label: label);
    }
    return Material(
      color: AppColors.secondary,
      borderRadius: BorderRadius.circular(TrackerUi.radiusMd),
      child: InkWell(
        onTap: enabled && !loading ? onPressed : null,
        borderRadius: BorderRadius.circular(TrackerUi.radiusMd),
        child: SizedBox(
          height: 56,
          child: Center(
            child: loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.fingerprint_rounded,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
