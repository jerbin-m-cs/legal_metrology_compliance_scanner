/// The four compliance statuses returned by the backend.
enum ComplianceStatus {
  compliant,
  potentialViolation,
  review,
  exempt;

  /// Convert from a backend string like "POTENTIAL_VIOLATION".
  static ComplianceStatus fromString(String? s) {
    switch (s?.toUpperCase()) {
      case 'COMPLIANT':
        return ComplianceStatus.compliant;
      case 'POTENTIAL_VIOLATION':
        return ComplianceStatus.potentialViolation;
      case 'REVIEW':
        return ComplianceStatus.review;
      case 'EXEMPT':
        return ComplianceStatus.exempt;
      default:
        return ComplianceStatus.review;
    }
  }

  String get label {
    switch (this) {
      case ComplianceStatus.compliant:
        return 'COMPLIANT';
      case ComplianceStatus.potentialViolation:
        return 'POTENTIAL VIOLATION';
      case ComplianceStatus.review:
        return 'REVIEW';
      case ComplianceStatus.exempt:
        return 'EXEMPT';
    }
  }
}

/// A single potential violation reported by the backend rules engine.
class ViolationItem {
  final String code;         // e.g. "LM_COO_MISSING"
  final String description;  // human-readable
  final String? ruleReference; // optional Legal Metrology rule reference

  const ViolationItem({
    required this.code,
    required this.description,
    this.ruleReference,
  });

  factory ViolationItem.fromJson(Map<String, dynamic> json) {
    return ViolationItem(
      code: json['code'] as String? ?? 'UNKNOWN',
      description: json['description'] as String? ?? '',
      ruleReference: json['ruleReference'] as String?,
    );
  }
}

/// The response returned by the backend after evaluating a scan.
class ScanResponse {
  final ComplianceStatus status;
  final String applicability; // 'EXEMPT' | 'REVIEW' | 'APPLICABLE'
  final double? confidence;   // optional 0.0–1.0
  final List<ViolationItem> violations;
  final String? notes;

  const ScanResponse({
    required this.status,
    required this.applicability,
    required this.violations,
    this.confidence,
    this.notes,
  });

  factory ScanResponse.fromJson(Map<String, dynamic> json) {
    final rawViolations = json['violations'];
    final list = <ViolationItem>[];
    if (rawViolations is List) {
      for (final v in rawViolations) {
        if (v is Map<String, dynamic>) {
          list.add(ViolationItem.fromJson(v));
        }
      }
    }
    return ScanResponse(
      status: ComplianceStatus.fromString(json['status'] as String?),
      applicability: json['applicability'] as String? ?? 'UNKNOWN',
      confidence: (json['confidence'] as num?)?.toDouble(),
      violations: list,
      notes: json['notes'] as String?,
    );
  }
}