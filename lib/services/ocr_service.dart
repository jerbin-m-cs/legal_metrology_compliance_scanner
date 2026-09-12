import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Service that runs on-device OCR using Google ML Kit Text Recognition V2.
///
/// This service only works on Android and iOS. It does NOT work on Flutter Web.
/// All processing happens on the device; no internet connection is required.
class OcrService {
  /// Runs OCR on the image at [imagePath] and returns the recognized text.
  ///
  /// Also returns structured data (blocks, lines) via [OcrResult].
  Future<OcrResult> recognizeText(String imagePath) async {
    // Create a recognizer for Latin script (English + most Indian packaging text).
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

    try {
      // ML Kit needs an InputImage. We build it from the file path.
      final inputImage = InputImage.fromFilePath(imagePath);

      // Run OCR. This is the only line that actually calls ML Kit.
      final RecognizedText recognizedText =
          await textRecognizer.processImage(inputImage);

      // Extract the full concatenated text.
      final String fullText = recognizedText.text;

      // Extract structured blocks for later field extraction (Phase 6).
      final List<OcrBlock> blocks = recognizedText.blocks
          .map((block) => OcrBlock(
                text: block.text,
                lines: block.lines.map((line) => line.text).toList(),
              ))
          .toList();

      return OcrResult(
        fullText: fullText,
        blocks: blocks,
        success: true,
        errorMessage: null,
      );
    } catch (e) {
      return OcrResult(
        fullText: '',
        blocks: const [],
        success: false,
        errorMessage: e.toString(),
      );
    } finally {
      // Always close the recognizer to free native resources.
      await textRecognizer.close();
    }
  }
}

/// Result of an OCR operation.
class OcrResult {
  /// All recognized text, joined with newlines.
  final String fullText;

  /// Structured blocks (paragraphs) with their lines.
  final List<OcrBlock> blocks;

  /// True if OCR succeeded.
  final bool success;

  /// Error message if [success] is false.
  final String? errorMessage;

  const OcrResult({
    required this.fullText,
    required this.blocks,
    required this.success,
    this.errorMessage,
  });
}

/// A block of text recognized by ML Kit (roughly a paragraph or section).
class OcrBlock {
  final String text;
  final List<String> lines;

  const OcrBlock({required this.text, required this.lines});
}