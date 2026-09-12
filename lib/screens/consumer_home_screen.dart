import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../widgets/action_card.dart';
import 'scan_screen.dart';
import '../models/scan_role.dart';
import 'scan_screen.dart';

/// Landing screen for the Consumer role.
///
/// From here the consumer can start a scan, view complaints,
/// or open help / about information.
class ConsumerHomeScreen extends StatelessWidget {
  const ConsumerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consumer'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 4),

            // --- Greeting block ---
            const Text(
              'Check a packaged product',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Scan a package label to see if it meets Legal Metrology requirements. '
              'AI extracts information; you decide what to do with the result.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 20),

            // --- Action cards ---
            ActionCard(
              icon: Icons.qr_code_scanner,
              title: 'Scan Product',
              subtitle: 'Capture or upload a package label image',
              onTap: () => _onScanProduct(context),
            ),

            ActionCard(
              icon: Icons.report_problem_outlined,
              title: 'My Complaints',
              subtitle: 'View complaints you have submitted',
              iconColor: AppColors.accent,
              onTap: () => _onMyComplaints(context),
            ),

            ActionCard(
              icon: Icons.help_outline,
              title: 'Help / About',
              subtitle: 'How this prototype works and what it does not do',
              iconColor: AppColors.exempt,
              onTap: () => _onHelp(context),
            ),

            const SizedBox(height: 24),

            // --- Disclaimer ---
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.exempt.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.exempt.withValues(alpha: 0.25),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline,
                      size: 18, color: AppColors.textSecondary),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This app is a decision-support prototype. It does not make '
                      'final legal decisions. Only an authorised Inspector or Admin '
                      'can confirm a violation.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onScanProduct(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const ScanScreen(role: ScanRole.consumer),
    ),
  );
}

  void _onMyComplaints(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const _PlaceholderScreen(
        title: 'My Complaints',
        message: 'Complaint history will be added after backend integration.',
      ),
    ),
  );
}

  void _onHelp(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Help screen coming later')),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  final String title;
  final String message;
  const _PlaceholderScreen({required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}