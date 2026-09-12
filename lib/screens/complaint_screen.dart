import 'package:flutter/material.dart';

import '../models/evidence.dart';
import '../models/scan_response.dart';
import '../utils/app_colors.dart';
import '../widgets/primary_button.dart';

/// Consumer complaint form. Sent to the backend when submitted.
class ComplaintScreen extends StatefulWidget {
  final Evidence evidence;
  final ScanResponse response;

  const ComplaintScreen({
    super.key,
    required this.evidence,
    required this.response,
  });

  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();

  bool _submitting = false;

  @override
  void dispose() {
    _productCtrl.dispose();
    _descCtrl.dispose();
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    // TODO: Wire to POST /complaints when the backend is ready.
    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;
    setState(() => _submitting = false);

    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Complaint submitted'),
        content: const Text(
          'Your complaint has been recorded. An Inspector will review it '
          'and may contact you for further details.',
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
        title: const Text('File Complaint'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // --- Product ---
              const Text(
                'Product',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _productCtrl,
                decoration: const InputDecoration(
                  hintText: 'e.g. Lays Classic Potato Chips 52.5 g',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter the product name'
                    : null,
              ),
              const SizedBox(height: 16),

              // --- Description ---
              const Text(
                'What is the issue?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText:
                      'Describe the issue you observed on the package label.',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().length < 10)
                    ? 'Please describe the issue (at least 10 characters)'
                    : null,
              ),
              const SizedBox(height: 16),

              // --- Contact ---
              const Text(
                'Your contact (optional)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _contactCtrl,
                decoration: const InputDecoration(
                  labelText: 'Email or phone',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              // --- Detected issues preview ---
              const Text(
                'Detected issues (from scan)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Status: ${widget.response.status.label}'),
                      const SizedBox(height: 6),
                      if (widget.response.violations.isEmpty)
                        const Text('No violations were flagged.',
                            style: TextStyle(fontSize: 12))
                      else
                        ...widget.response.violations.map(
                          (v) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text('• ${v.description}',
                                style: const TextStyle(fontSize: 12)),
                          ),
                        ),
                      const SizedBox(height: 8),
                      Text(
                        'Evidence ID: ${widget.evidence.evidenceId}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              PrimaryButton(
                label: 'Submit Complaint',
                icon: Icons.send,
                loading: _submitting,
                onPressed: _submitting ? null : _submit,
              ),

              const SizedBox(height: 12),

              const Text(
                'Your complaint and the evidence metadata will be sent to the '
                'Department of Legal Metrology. Only an Inspector can confirm '
                'a violation.',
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
      ),
    );
  }
}