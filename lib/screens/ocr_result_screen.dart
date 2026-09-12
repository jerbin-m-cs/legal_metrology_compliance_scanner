import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../models/evidence.dart';
import '../models/extracted_fields.dart';
import '../models/scan_request.dart';
import '../models/scan_response.dart';
import '../models/scan_role.dart';
import '../services/api_service.dart';
import '../services/evidence_service.dart';
import '../services/field_extractor.dart';
import '../services/ocr_service.dart';
import '../utils/app_colors.dart';
import '../utils/error_messages.dart';
import 'complaint_screen.dart';
import 'compliance_result_screen.dart';
import 'violation_report_screen.dart';

/// Screen that displays the OCR result for a scanned package label.
///
/// Shows:
///   - Evidence summary (ID, timestamp, location, SHA-256) — Phase 7
///   - Extracted fields (regex + fuzzy pattern matching) — Phase 6
///   - Role-specific actions (Consumer: file complaint, Inspector: report)
///   - Raw recognized text and OCR blocks
class OcrResultScreen extends StatefulWidget {
  final OcrResult result;
  final Evidence evidence;
  final ScanRole role;

  const OcrResultScreen({
    super.key,
    required this.result,
    required this.evidence,
    required this.role,
  });

  @override
  State<OcrResultScreen> createState() => _OcrResultScreenState();
}

class _OcrResultScreenState extends State<OcrResultScreen> {
  bool _submitting = false;
  String? _lastError;

  OcrResult get result => widget.result;
  Evidence get evidence => widget.evidence;
  ScanRole get role => widget.role;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OCR Result'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: result.success
              ? _buildSuccessView(context)
              : _buildErrorView(context),
        ),
      ),
    );
  }

  Widget _buildSuccessView(BuildContext context) {
    final ExtractedFields fields = FieldExtractor().extract(result.fullText);

    return ListView(
      children: [
        // --- Status banner ---
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.compliant.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.compliant.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.compliant),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Text extracted successfully. ${result.blocks.length} block(s) found.',
                  style: const TextStyle(fontSize: 13, height: 1.3),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // --- Evidence summary ---
        const Text(
          'Evidence Summary',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _EvidenceCard(evidence: evidence),

        const SizedBox(height: 20),

        // --- Extracted fields ---
        const Text(
          'Extracted Fields',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _ExtractedFieldsCard(fields: fields),

        const SizedBox(height: 16),

        // --- Inline error banner (if last backend call failed) ---
        if (_lastError != null) ...[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.potentialViolation.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.potentialViolation.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 16,
                  color: AppColors.potentialViolation,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _lastError!,
                    style: const TextStyle(fontSize: 12, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],

        // --- Send to Backend ---
        ElevatedButton.icon(
          onPressed: _submitting ? null : () => _submitToBackend(fields),
          icon: _submitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.cloud_upload_outlined),
          label: Text(_submitting
              ? 'Sending to backend...'
              : 'Send to Backend'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),

        const SizedBox(height: 10),

        // --- Role-specific actions ---
        if (role == ScanRole.consumer)
          OutlinedButton.icon(
            onPressed:
                _submitting ? null : () => _submitToBackendThenComplaint(fields),
            icon: const Icon(Icons.report_problem_outlined),
            label: const Text('Scan, then file complaint'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
              foregroundColor: AppColors.accent,
              side: const BorderSide(color: AppColors.accent),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          )
        else
          OutlinedButton.icon(
            onPressed:
                _submitting ? null : () => _submitToBackendThenReport(fields),
            icon: const Icon(Icons.assignment_turned_in_outlined),
            label: const Text('Scan, then create violation report'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

        const SizedBox(height: 20),

        // --- Recognized text ---
        const Text(
          'Recognized Text',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.black12),
          ),
          child: SelectableText(
            result.fullText.isEmpty
                ? '(no text recognized)'
                : result.fullText,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
        ),

        const SizedBox(height: 20),

        // --- Structured blocks ---
        const Text(
          'Structured Blocks',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...result.blocks.asMap().entries.map((entry) {
          final i = entry.key;
          final block = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Block ${i + 1}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...block.lines.map(
                    (line) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• $line',
                        style: const TextStyle(fontSize: 13, height: 1.4),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 20),

        // --- Footer note ---
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                size: 18,
                color: AppColors.textSecondary,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Field extraction uses pattern matching. Evidence metadata '
                  'is captured on-device. The backend rules engine evaluates '
                  'compliance and an Inspector confirms any violation.',
                  style: TextStyle(fontSize: 12, height: 1.4),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Backend calls
  // ---------------------------------------------------------------------------

  Future<void> _submitToBackend(ExtractedFields fields) async {
    setState(() {
      _submitting = true;
      _lastError = null;
    });
    try {
      final api = createApiService();
      final request = ScanRequest(
        fields: fields,
        evidence: widget.evidence,
        userRole: widget.role.name,
        userId: null,
      );
      final response = await api.submitScan(request);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ComplianceResultScreen(
            response: response,
            fromMock: ApiConfig.useMock,
            evidence: widget.evidence,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _lastError = ErrorMessages.friendly(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submitToBackendThenComplaint(ExtractedFields fields) async {
    final response = await _runBackendAndReturn(fields);
    if (response == null || !mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ComplaintScreen(
          evidence: widget.evidence,
          response: response,
        ),
      ),
    );
  }

  Future<void> _submitToBackendThenReport(ExtractedFields fields) async {
    final response = await _runBackendAndReturn(fields);
    if (response == null || !mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ViolationReportScreen(
          evidence: widget.evidence,
          response: response,
        ),
      ),
    );
  }

  /// Shared: run the backend, return the response or null on error.
  Future<ScanResponse?> _runBackendAndReturn(ExtractedFields fields) async {
    setState(() {
      _submitting = true;
      _lastError = null;
    });
    try {
      final api = createApiService();
      final request = ScanRequest(
        fields: fields,
        evidence: widget.evidence,
        userRole: widget.role.name,
        userId: null,
      );
      return await api.submitScan(request);
    } catch (e) {
      if (!mounted) return null;
      setState(() => _lastError = ErrorMessages.friendly(e));
      return null;
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _buildErrorView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: AppColors.potentialViolation,
          ),
          const SizedBox(height: 16),
          const Text(
            'OCR failed',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              result.errorMessage ?? 'Unknown error',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Evidence card
// -----------------------------------------------------------------------------

class _EvidenceCard extends StatelessWidget {
  final Evidence evidence;

  const _EvidenceCard({required this.evidence});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row('Evidence ID', evidence.evidenceId),
            _row(
              'Timestamp (UTC)',
              evidence.capturedAtUtc.toIso8601String(),
            ),
            _row(
              'Location',
              evidence.hasLocation
                  ? '${evidence.locationString} '
                      '(±${(evidence.locationAccuracyMeters ?? 0).toStringAsFixed(0)} m)'
                  : 'location not available',
            ),
            _row(
              'SHA-256',
              evidence.sha256Hash,
              monospace: true,
              maxLines: 3,
            ),
            FutureBuilder<bool>(
              future: EvidenceService().verifyHash(evidence),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const SizedBox.shrink();
                }
                final bool ok = snap.data!;
                return Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 2),
                  child: Row(
                    children: [
                      Icon(
                        ok ? Icons.verified : Icons.error,
                        size: 16,
                        color: ok
                            ? AppColors.compliant
                            : AppColors.potentialViolation,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        ok
                            ? 'Hash verified on device'
                            : 'Hash mismatch — file changed',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: ok
                              ? AppColors.compliant
                              : AppColors.potentialViolation,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 4),
            const Text(
              'The SHA-256 hash proves whether the image has been modified '
              'since capture. It does not prevent modification — it makes '
              'modification detectable.',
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

  Widget _row(
    String label,
    String value, {
    bool monospace = false,
    int maxLines = 2,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textPrimary,
              fontFamily: monospace ? 'monospace' : null,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Extracted fields card
// -----------------------------------------------------------------------------

class _ExtractedFieldsCard extends StatelessWidget {
  final ExtractedFields fields;

  const _ExtractedFieldsCard({required this.fields});

  @override
  Widget build(BuildContext context) {
    final entries = <MapEntry<String, String?>>[
      MapEntry('Product Name', fields.productName),
      MapEntry('Manufacturer', fields.manufacturer),
      MapEntry('Country of Origin', fields.countryOfOrigin),
      MapEntry('Net Quantity', fields.netQuantity),
      MapEntry('MRP', fields.mrp),
      MapEntry('Mfg. Date', fields.mfgDate),
      MapEntry('Expiry / Use By', fields.expiryDate),
      MapEntry('Batch No.', fields.batchNumber),
      MapEntry('FSSAI Lic. No.', fields.fssaiNumber),
      MapEntry('Consumer Phone', fields.consumerCarePhone),
      MapEntry('Consumer Email', fields.consumerCareEmail),
      MapEntry('Ingredients', fields.ingredients),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${fields.filledFieldCount} of 12 fields detected',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            ...entries.map((e) {
              final value = e.value;
              final found = value != null && value.isNotEmpty;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 130,
                      child: Text(
                        e.key,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        found ? value : '— not detected',
                        style: TextStyle(
                          fontSize: 13,
                          color: found
                              ? AppColors.textPrimary
                              : AppColors.exempt,
                          fontStyle:
                              found ? FontStyle.normal : FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}