import 'dart:io' show File;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/evidence.dart';
import '../services/evidence_service.dart';
import '../services/ocr_service.dart';
import '../utils/app_colors.dart';
import '../widgets/primary_button.dart';
import 'ocr_result_screen.dart';
import '../models/scan_role.dart';
import '../utils/error_messages.dart';

/// Scan screen.
///
/// Phase 4: capture or pick an image.
/// Phase 5: run on-device ML Kit OCR and navigate to the OCR Result screen.
/// Phase 7: build an evidence record (ID, GPS, timestamp, SHA-256).
class ScanScreen extends StatefulWidget {
  final ScanRole role;

  const ScanScreen({super.key, this.role = ScanRole.consumer});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final ImagePicker _picker = ImagePicker();

  /// The image currently selected by the user.
  XFile? _image;

  /// True while the picker is open.
  bool _picking = false;

  /// True while evidence is being built (ID + GPS + hash).
  bool _capturingEvidence = false;

  /// True while ML Kit OCR is running.
  bool _processingOcr = false;

  /// Result of the last evidence build (kept for diagnostics).
  Evidence? _lastEvidence;

  @override
  Widget build(BuildContext context) {
    final bool busy = _picking || _capturingEvidence || _processingOcr;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Product'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),

              // --- Instruction ---
              const Text(
                'Capture the package label',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Fill the frame with the label. Make sure text is clear and '
                'well-lit. You can retake the photo before analysis.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 20),

              // --- Preview area ---
              Expanded(child: _buildPreview()),

              const SizedBox(height: 20),

              // --- Capture / Retake ---
              PrimaryButton(
                label: _image == null ? 'Capture Image' : 'Retake Image',
                icon: Icons.photo_camera,
                onPressed: busy ? null : _pickFromCamera,
                loading: _picking,
              ),
              const SizedBox(height: 10),

              // --- Gallery ---
              OutlinedButton.icon(
                onPressed: busy ? null : _pickFromGallery,
                icon: const Icon(Icons.image_outlined),
                label: const Text('Pick from Gallery'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              // --- Confirm button ---
              if (_image != null) ...[
                const SizedBox(height: 10),
                PrimaryButton(
                  label: 'Confirm and Continue',
                  icon: Icons.check,
                  loading: _capturingEvidence || _processingOcr,
                  onPressed: busy ? null : _confirmImage,
                ),
              ],

              const SizedBox(height: 12),

              Text(
                _capturingEvidence
                    ? 'Capturing evidence (GPS, timestamp, SHA-256)...'
                    : _processingOcr
                        ? 'Running OCR...'
                        : 'OCR + evidence capture run on-device.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Preview
  // ---------------------------------------------------------------------------

  Widget _buildPreview() {
    if (_image == null) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.exempt.withValues(alpha: 0.4),
            width: 1.5,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.photo_camera_outlined,
                size: 72,
                color: AppColors.textSecondary,
              ),
              SizedBox(height: 12),
              Text(
                'No image captured yet',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        color: Colors.black,
        child: kIsWeb
            ? Image.network(_image!.path, fit: BoxFit.contain)
            : Image.file(File(_image!.path), fit: BoxFit.contain),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Pickers
  // ---------------------------------------------------------------------------

  Future<void> _pickFromCamera() async {
    await _pickImage(ImageSource.camera);
  }

  Future<void> _pickFromGallery() async {
    await _pickImage(ImageSource.gallery);
  }

  Future<void> _pickImage(ImageSource source) async {
    setState(() => _picking = true);
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2000,
      );
      if (!mounted) return;
      if (picked != null) {
        setState(() {
          _image = picked;
          _lastEvidence = null;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ErrorMessages.friendly(e))),
      );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  // ---------------------------------------------------------------------------
  // Evidence + OCR
  // ---------------------------------------------------------------------------

  Future<void> _confirmImage() async {
    if (_image == null) return;

    setState(() {
      _capturingEvidence = true;
      _processingOcr = false;
    });

    try {
      // Step 1: Build evidence.
      final EvidenceService evidenceService = EvidenceService();
      final Evidence evidence = await evidenceService.createEvidence(
        imagePath: _image!.path,
        userReference: widget.role.name,
      );
      _lastEvidence = evidence;

      if (!mounted) return;
      setState(() {
        _capturingEvidence = false;
        _processingOcr = true;
      });

      // Step 2: OCR.
      final OcrService ocrService = OcrService();
      final result = await ocrService.recognizeText(_image!.path);

      if (!mounted) return;

      // Step 3: Navigate.
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OcrResultScreen(
            result: result,
            evidence: evidence,
            role: widget.role,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ErrorMessages.friendly(e))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _capturingEvidence = false;
          _processingOcr = false;
        });
      }
    }
  }
}