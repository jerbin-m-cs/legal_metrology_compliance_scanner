import 'evidence.dart';
import 'extracted_fields.dart';

/// The request body sent to the backend when a scan is submitted.
///
/// Combines:
///   - Extracted fields from OCR (Part A)
///   - Evidence metadata (Part A)
///   - Raw OCR text for auditing
class ScanRequest {
  final ExtractedFields fields;
  final Evidence evidence;
  final String? userRole; // 'consumer' or 'inspector'
  final String? userId;

  const ScanRequest({
    required this.fields,
    required this.evidence,
    this.userRole,
    this.userId,
  });

  Map<String, dynamic> toJson() => {
        'evidenceId': evidence.evidenceId,
        'sha256Hash': evidence.sha256Hash,
        'capturedAtUtc': evidence.capturedAtUtc.toIso8601String(),
        'latitude': evidence.latitude,
        'longitude': evidence.longitude,
        'locationAccuracyMeters': evidence.locationAccuracyMeters,
        'userRole': userRole,
        'userId': userId,
        'rawText': fields.rawText,
        'extractedFields': {
          'productName': fields.productName,
          'manufacturer': fields.manufacturer,
          'countryOfOrigin': fields.countryOfOrigin,
          'netQuantity': fields.netQuantity,
          'mrp': fields.mrp,
          'mfgDate': fields.mfgDate,
          'expiryDate': fields.expiryDate,
          'batchNumber': fields.batchNumber,
          'fssaiNumber': fields.fssaiNumber,
          'consumerCarePhone': fields.consumerCarePhone,
          'consumerCareEmail': fields.consumerCareEmail,
          'ingredients': fields.ingredients,
        },
      };
}