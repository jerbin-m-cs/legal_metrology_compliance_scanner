import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../utils/app_colors.dart';
import '../widgets/primary_button.dart';
import 'consumer_home_screen.dart';
import 'inspector_home_screen.dart';

/// First screen of the app. Lets the user pick a role.
///
/// Consumer and Inspector flows differ after this point, so we ask
/// up front which one the user wants.
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),

              // --- Logo / title block ---
              const Icon(
                Icons.verified_user,
                size: 84,
                color: AppColors.primary,
              ),
              const SizedBox(height: 20),
              const Text(
                'Legal Metrology\nCompliance Scanner',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Detect potential packaged-commodity label violations\nunder Indian Legal Metrology rules.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),

              const Spacer(),

              // --- Role buttons ---
              const Text(
                'Continue as',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),

              PrimaryButton(
                label: 'Consumer',
                icon: Icons.person_outline,
                onPressed: () => _goToConsumer(context),
              ),
              const SizedBox(height: 12),

              PrimaryButton(
                label: 'Inspector',
                icon: Icons.badge_outlined,
                onPressed: () => _goToInspector(context),
              ),

              const SizedBox(height: 24),

                            // --- Footer ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.compliant,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${AppConfig.appVersion}  •  System ready',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _goToConsumer(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const ConsumerHomeScreen()),
  );
}

  void _goToInspector(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const InspectorHomeScreen()),
  );
}
}