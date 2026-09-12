import 'package:flutter/material.dart';

import '../models/evidence.dart';
import '../models/scan_response.dart';
import '../utils/app_colors.dart';
import '../widgets/primary_button.dart';

/// Inspector screen to review, verify, and submit a violation report to Admin.
class ViolationReportScreen extends StatefulWidget {
  final Evidence evidence;
  final ScanResponse response;

  const ViolationReportScreen({
    super.key,
    required this.evidence,
    required this.response,
  });

  @override
  State<ViolationReportScreen> createState() => _ViolationReportScreenState();
}

class _ViolationReportScreenState extends State<ViolationReportScreen> {
  final _remarksCtrl = TextEditingController();
  bool _verified = false;
  bool _submitting = false;

  @override
  void dispose() {
    _remarksCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);

    // TODO: Wire to POST /reports when the backend is ready.
    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;
    setState(() => _submitting = false);

    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Report sent to Admin'),
        content: const Text(
          'Your inspection report has been submitted. Admin will review it '
          'and decide whether to confirm the violation and initiate '
          'enforcement action.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Violation Report'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // --- Evidence summary ---
            const Text(
              'Evidence',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ID: ${widget.evidence.evidenceId}'),
                    const SizedBox(height: 4),
                    Text(
                      'Captured: ${widget.evidence.capturedAtUtc.toIso8601String()}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.evidence.hasLocation
                          ? 'Location: ${widget.evidence.locationString}'
                          : 'Location: not available',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hash: ${widget.evidence.sha256Hash.substring(0, 16)}...',
                      style: const TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- Detected violations ---
            const Text(
              'Detected Issues',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (widget.response.violations.isEmpty)
              const Text('No violations flagged by the AI pipeline.')
            else
              ...widget.response.violations.map((v) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.warning_amber_rounded,
                          color: AppColors.accent),
                      title: Text(v.code),
                      subtitle: Text(v.description),
                    ),
                  )),

            const SizedBox(height: 20),

            // --- Remarks ---
            const Text(
              'Inspector remarks',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _remarksCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText:
                    'Notes about the inspection, additional observations, '
                    'or recommended action.',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // --- Verify checkbox ---
            CheckboxListTile(
              value: _verified,
              onChanged: (v) => setState(() => _verified = v ?? false),
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'I have personally verified these findings',
                style: TextStyle(fontSize: 14),
              ),
              subtitle: const Text(
                'Verification is required before sending a report to Admin.',
                style: TextStyle(fontSize: 11),
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),

            const SizedBox(height: 20),

            PrimaryButton(
              label: 'Send Report to Admin',
              icon: Icons.assignment_turned_in_outlined,
              loading: _submitting,
              onPressed: (_submitting || !_verified) ? null : _submit,
            ),

            const SizedBox(height: 12),

            const Text(
              'AI-detected violations are decision support only. The Admin '
              'makes the final legal determination.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}