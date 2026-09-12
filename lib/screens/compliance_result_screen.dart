import 'package:flutter/material.dart';

import '../models/evidence.dart';
import '../models/scan_response.dart';
import '../utils/app_colors.dart';

/// Displays the compliance status returned by the backend.
///
/// Optionally shows a linked evidence summary so the compliance result and
/// the evidence are traceable to each other.
class ComplianceResultScreen extends StatelessWidget {
  final ScanResponse response;
  final bool fromMock;
  final Evidence? evidence;

  const ComplianceResultScreen({
    super.key,
    required this.response,
    required this.fromMock,
    this.evidence,
  });

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(response.status);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compliance Result'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // --- Status banner ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color, width: 1.5),
              ),
              child: Column(
                children: [
                  Icon(_statusIcon(response.status), color: color, size: 56),
                  const SizedBox(height: 10),
                  Text(
                    response.status.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Applicability: ${response.applicability}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (response.confidence != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Confidence: '
                      '${(response.confidence! * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // --- Mock badge ---
            if (fromMock) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.science_outlined,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Mock response — the real backend is not yet connected.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),

            // --- Violations ---
            if (response.violations.isEmpty)
              _noViolationsCard()
            else
              ...response.violations.map(_violationCard),

            const SizedBox(height: 20),

            // --- Notes ---
            if (response.notes != null && response.notes!.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.exempt.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  response.notes!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),

            // --- Linked evidence (Phase 12) ---
            if (evidence != null) ...[
              const SizedBox(height: 20),
              const Text(
                'Linked Evidence',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ID: ${evidence!.evidenceId}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Captured: '
                        '${evidence!.capturedAtUtc.toIso8601String()}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        evidence!.hasLocation
                            ? 'Location: ${evidence!.locationString}'
                            : 'Location: not available',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Hash: '
                        '${evidence!.sha256Hash.substring(0, 16)}...',
                        style: const TextStyle(
                          fontSize: 12,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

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
                  Icon(
                    Icons.shield_outlined,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This result is decision support only. It does not '
                      'constitute a legal finding. Only an authorised Inspector '
                      'or Admin can confirm a violation.',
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

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _noViolationsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.compliant.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.compliant.withValues(alpha: 0.3)),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle_outline, color: AppColors.compliant),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'No potential violations detected for the scanned fields.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _violationCard(ViolationItem v) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.accent,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    v.code,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              v.description,
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
            if (v.ruleReference != null) ...[
              const SizedBox(height: 6),
              Text(
                'Reference: ${v.ruleReference}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _statusColor(ComplianceStatus s) {
    switch (s) {
      case ComplianceStatus.compliant:
        return AppColors.compliant;
      case ComplianceStatus.potentialViolation:
        return AppColors.potentialViolation;
      case ComplianceStatus.review:
        return AppColors.review;
      case ComplianceStatus.exempt:
        return AppColors.exempt;
    }
  }

  IconData _statusIcon(ComplianceStatus s) {
    switch (s) {
      case ComplianceStatus.compliant:
        return Icons.verified;
      case ComplianceStatus.potentialViolation:
        return Icons.report_problem;
      case ComplianceStatus.review:
        return Icons.help_outline;
      case ComplianceStatus.exempt:
        return Icons.block;
    }
  }
}