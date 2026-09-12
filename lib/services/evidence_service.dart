import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:geolocator/geolocator.dart';

import '../models/evidence.dart';

/// Builds and hashes evidence records for scanned package images.
///
/// Flow:
///   1. Generate a unique Evidence ID
///   2. Compute SHA-256 of the image bytes
///   3. Read device GPS (if permission granted)
///   4. Read device timestamp in UTC
///   5. Assemble an Evidence object
class EvidenceService {
  final Random _random = Random.secure();

  /// Creates an evidence record for [imagePath].
  ///
  /// [userReference] is optional (inspector ID, consumer ID).
  /// If [attachLocation] is true, GPS is read (may be null on failure).
  Future<Evidence> createEvidence({
    required String imagePath,
    String? userReference,
    String? note,
    bool attachLocation = true,
  }) async {
    // 1. Evidence ID.
    final String evidenceId = _generateEvidenceId();

    // 2. SHA-256 of the image bytes.
    final String hash = await _sha256OfFile(imagePath);

    // 3. GPS (best-effort — never blocks evidence creation).
    double? lat;
    double? lon;
    double? accuracy;
    if (attachLocation) {
      try {
        final pos = await _readPosition();
        if (pos != null) {
          lat = pos.latitude;
          lon = pos.longitude;
          accuracy = pos.accuracy;
        }
      } catch (_) {
        // ignore — evidence still valid without GPS
      }
    }

    // 4. Timestamp.
    final DateTime capturedAtUtc = DateTime.now().toUtc();

    return Evidence(
      evidenceId: evidenceId,
      imagePath: imagePath,
      sha256Hash: hash,
      latitude: lat,
      longitude: lon,
      locationAccuracyMeters: accuracy,
      capturedAtUtc: capturedAtUtc,
      userReference: userReference,
      note: note,
    );
  }

    /// Re-reads the image file and recomputes its SHA-256 hash.
  ///
  /// If the recomputed hash matches the one stored in [evidence], the file
  /// has not been modified since capture. This proves the evidence chain
  /// is intact on the device.
  Future<bool> verifyHash(Evidence evidence) async {
    try {
      final String recomputed = await _sha256OfFile(evidence.imagePath);
      return recomputed == evidence.sha256Hash;
    } catch (_) {
      // File missing or unreadable — treat as failed verification.
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  /// EV-20260912-142530-7a3f
  String _generateEvidenceId() {
    final now = DateTime.now().toUtc();
    final stamp =
        '${now.year.toString().padLeft(4, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}-'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
    final suffix =
        _random.nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return 'EV-$stamp-$suffix';
  }

  /// Streams the file and computes SHA-256. Uses a chunk size that keeps
  /// memory usage flat even for large images.
  Future<String> _sha256OfFile(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      throw FileSystemException('Image file not found', path);
    }
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }

  /// Reads device GPS with proper permission handling.
  Future<Position?> _readPosition() async {
    // Is location service enabled?
    final bool serviceEnabled =
        await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    // Permission state.
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    // Best effort: try to get a recent position first (fast), then
    // fall back to a fresh read.
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) return last;
    } catch (_) {
      // ignore
    }

    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium,
      timeLimit: const Duration(seconds: 15),
    );
  }
}