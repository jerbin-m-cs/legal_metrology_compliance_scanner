import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../widgets/action_card.dart';
import 'scan_screen.dart';
import '../models/scan_role.dart';
import 'scan_screen.dart';

/// Landing screen for the Inspector role.
///
/// From here the inspector starts a new inspection, reviews assigned
/// complaints, checks history, or opens profile / logout.
class InspectorHomeScreen extends StatelessWidget {
  const InspectorHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inspector'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 4),

            // --- Header ---
            const Text(
              'Field Inspection Dashboard',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Start a new inspection, review assigned complaints, or check '
              'your scan history. Every scan is captured with secure evidence.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 20),

            // --- Action cards ---
            ActionCard(
              icon: Icons.add_a_photo_outlined,
              title: 'New Inspection',
              subtitle: 'Capture a package and run compliance analysis',
              onTap: () => _onNewInspection(context),
            ),

            ActionCard(
              icon: Icons.assignment_outlined,
              title: 'Complaints Assigned',
              subtitle: 'Review consumer complaints routed to you',
              iconColor: AppColors.accent,
              onTap: () => _onComplaints(context),
            ),

            ActionCard(
              icon: Icons.history,
              title: 'Scan History',
              subtitle: 'Past scans with evidence and results',
              iconColor: AppColors.compliant,
              onTap: () => _onHistory(context),
            ),

            ActionCard(
              icon: Icons.person_outline,
              title: 'Profile / Logout',
              subtitle: 'View credentials and sign out',
              iconColor: AppColors.exempt,
              onTap: () => _onProfile(context),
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
                  Icon(Icons.shield_outlined,
                      size: 18, color: AppColors.textSecondary),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'As Inspector, you verify AI-detected potential violations. '
                      'Your verified reports are sent to Admin for final confirmation.',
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

  void _onNewInspection(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const ScanScreen(role: ScanRole.inspector),
    ),
  );
}

  void _onComplaints(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const _PlaceholderScreen(
        title: 'Complaints Assigned',
        message: 'Assigned complaints will appear here once the backend is '
            'connected.',
      ),
    ),
  );
}

void _onHistory(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const _PlaceholderScreen(
        title: 'Scan History',
        message: 'Past scans will be listed here.',
      ),
    ),
  );
}

  void _onProfile(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile screen coming later')),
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