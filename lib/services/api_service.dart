import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/scan_request.dart';
import '../models/scan_response.dart';

/// Abstract API contract. Both the mock and the real implementation satisfy it.
abstract class ApiService {
  /// Submit a scan (fields + evidence) and receive a compliance evaluation.
  Future<ScanResponse> submitScan(ScanRequest request);
}

/// Factory that returns the correct implementation based on `ApiConfig.useMock`.
ApiService createApiService() {
  return ApiConfig.useMock ? MockApiService() : RealApiService();
}

// -----------------------------------------------------------------------------
// Mock implementation — always available, no network required.
// -----------------------------------------------------------------------------

class MockApiService implements ApiService {
  final Random _rng = Random();

  @override
  Future<ScanResponse> submitScan(ScanRequest request) async {
    // Simulate network latency so the UI spinner is visible.
    await Future.delayed(const Duration(milliseconds: 800));

    // Simple rule-based mock decisions so the demo feels realistic.
    final fields = request.fields;
    final violations = <ViolationItem>[];

    if (fields.countryOfOrigin == null || fields.countryOfOrigin!.isEmpty) {
      violations.add(const ViolationItem(
        code: 'LM_COO_MISSING',
        description:
            'Country of Origin is not declared on the package label.',
        ruleReference: 'LM (PC) Rules, Rule 6',
      ));
    }

    if (fields.mrp == null || fields.mrp!.isEmpty) {
      violations.add(const ViolationItem(
        code: 'LM_MRP_MISSING',
        description:
            'Maximum Retail Price is not declared or not detected.',
        ruleReference: 'LM (PC) Rules, Rule 18',
      ));
    }

    if (fields.consumerCarePhone == null &&
        fields.consumerCareEmail == null) {
      violations.add(const ViolationItem(
        code: 'LM_CONSUMER_CARE_MISSING',
        description:
            'Consumer care contact (phone or email) is missing.',
        ruleReference: 'LM (PC) Rules, Rule 6(2)',
      ));
    }

    // Decide status based on the violations found.
    final ComplianceStatus status = violations.isEmpty
        ? ComplianceStatus.compliant
        : violations.length <= 1
            ? ComplianceStatus.review
            : ComplianceStatus.potentialViolation;

    return ScanResponse(
      status: status,
      applicability: 'APPLICABLE',
      confidence: 0.75 + _rng.nextDouble() * 0.2,
      violations: violations,
      notes: 'Mock response — no real legal evaluation performed.',
    );
  }
}

// -----------------------------------------------------------------------------
// Real implementation — hits the FastAPI backend.
// -----------------------------------------------------------------------------

class RealApiService implements ApiService {
  final http.Client _client;

  RealApiService({http.Client? client}) : _client = client ?? http.Client();

  @override
  Future<ScanResponse> submitScan(ScanRequest request) async {
    final Uri uri = Uri.parse('${ApiConfig.baseUrl}/scan/upload');

    try {
      final response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(request.toJson()),
          )
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          'Backend returned ${response.statusCode}: ${response.body}',
        );
      }

      final Map<String, dynamic> body =
          jsonDecode(response.body) as Map<String, dynamic>;
      return ScanResponse.fromJson(body);
    } on TimeoutException {
      throw ApiException('Request timed out after '
          '${ApiConfig.requestTimeout.inSeconds}s.');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e');
    }
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}