import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

/// A reusable full-width primary button.
///
/// Used across the app for main actions ("Continue", "Capture", "Submit", ...).
/// Keeping one button widget ensures the app has a consistent look.
class PrimaryButton extends StatelessWidget {
  /// Text shown inside the button.
  final String label;

  /// Callback fired when the button is tapped.
  final VoidCallback? onPressed;

  /// Optional icon shown to the left of the label.
  final IconData? icon;

  /// If true, shows a small spinner instead of the label.
  final bool loading;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}