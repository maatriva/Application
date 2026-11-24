import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:maatriva/core/theme/app_colors.dart';

/// Clean real-time popup dialog shown on caretaker devices when parent extends caretaker access.
class CaretakerTimeExtendedDialog extends StatelessWidget {
  final String extensionText;
  final String remainingText;

  const CaretakerTimeExtendedDialog({
    super.key,
    required this.extensionText,
    required this.remainingText,
  });

  static Future<void> show(
    BuildContext context, {
    required String extensionText,
    required String remainingText,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => CaretakerTimeExtendedDialog(
        extensionText: extensionText,
        remainingText: remainingText,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      backgroundColor: isDark ? AppColors.plumDusk : AppColors.warmWhite,
      elevation: 8,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 22.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: isDark ? AppColors.plumDuskLight : AppColors.blush,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.timer_outlined,
                size: 32,
                color: isDark ? AppColors.terracottaSoft : AppColors.terracotta,
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              '⏱ Time Extended',
              style: GoogleFonts.outfit(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.cream : AppColors.deepPlum,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'The parent has extended your caretaker access time.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.sp,
                color: isDark
                    ? AppColors.cream.withValues(alpha: 0.75)
                    : AppColors.textSecondary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
              decoration: BoxDecoration(
                color: isDark ? AppColors.plumDuskDark : AppColors.cream,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: isDark
                      ? AppColors.plumDuskLight
                      : AppColors.roseClay.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    '+$extensionText',
                    style: GoogleFonts.outfit(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.statusNormal,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Remaining time: $remainingText',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.cream : AppColors.deepPlum,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.terracotta,
                  foregroundColor: AppColors.buttonTextLight,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  elevation: 0,
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'OK',
                  style: GoogleFonts.outfit(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
