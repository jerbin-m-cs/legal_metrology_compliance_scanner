/// Immutable record of a single piece of evidence.
///
/// This is the metadata that is hashed and (later) sent to the backend.
/// The actual image file is kept separately; only its SHA-256 hash is here.
class Evidence {
  /// Unique identifier for this evidence record.
  /// Format: EV-<timestamp>-<short random suffix>.
  final String evidenceId;

  /// Absolute path to the captured image on disk.
  final String imagePath;

  /// SHA-256 hash of the image file bytes, as a hex string.
  final String sha256Hash;

  /// Latitude of the capture location, or null if not available.
  final double? latitude;

  /// Longitude of the capture location, or null if not available.
  final double? longitude;

  /// Accuracy of the GPS reading in meters, or null if not available.
  final double? locationAccuracyMeters;

  /// Timestamp of capture (device local time converted to ISO-8601 UTC).
  final DateTime capturedAtUtc;

  /// Free-form user reference (e.g., inspector ID, consumer ID).
  final String? userReference;

  /// Optional note attached to the evidence.
  final String? note;

  const Evidence({
    required this.evidenceId,
    required this.imagePath,
    required this.sha256Hash,
    required this.capturedAtUtc,
    this.latitude,
    this.longitude,
    this.locationAccuracyMeters,
    this.userReference,
    this.note,
  });

  /// Convenience: GPS available?
  bool get hasLocation => latitude != null && longitude != null;

  /// Human-friendly location string.
  String get locationString => hasLocation
      ? '${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}'
      : 'location not available';

  /// Sends to backend.
  Map<String, dynamic> toJson() => {
        'evidenceId': evidenceId,
        'imagePath': imagePath,
        'sha256Hash': sha256Hash,
        'latitude': latitude,
        'longitude': longitude,
        'locationAccuracyMeters': locationAccuracyMeters,
        'capturedAtUtc': capturedAtUtc.toIso8601String(),
        'userReference': userReference,
        'note': note,
      };
}