import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

/// Verification Service - Handles code generation and verification
///
/// This service creates verification codes for documents
/// and provides public verification endpoints
class VerificationService {
  /// Generate verification code
  ///
  /// Creates a unique verification code for a document
  /// Format: XXXX-XXXX (alphanumeric)
  static String generateVerificationCode({
    required String documentId,
    required String documentType,
    required DateTime createdAt,
  }) {
    // Create hash from document data
    final data =
        '$documentId:$documentType:${createdAt.millisecondsSinceEpoch}';
    final bytes = utf8.encode(data);
    final hash = sha256.convert(bytes);

    // Convert to alphanumeric string
    final hashStr = hash.toString();
    final code = _hashToCode(hashStr);

    return _formatCode(code);
  }

  /// Generate short verification hash
  ///
  /// Creates a short hash for QR codes or quick verification
  static String generateShortHash({
    required String documentId,
    required String secret,
  }) {
    final data = '$documentId:$secret';
    final bytes = utf8.encode(data);
    final hash = sha256.convert(bytes);

    // Return first 12 characters
    return hash.toString().substring(0, 12).toUpperCase();
  }

  /// Verify document by code
  ///
  /// Checks if verification code is valid for document
  static bool verifyByCode({
    required String documentId,
    required String verificationCode,
    required String documentType,
    required DateTime createdAt,
  }) {
    final expectedCode = generateVerificationCode(
      documentId: documentId,
      documentType: documentType,
      createdAt: createdAt,
    );

    return verificationCode.toUpperCase() == expectedCode;
  }

  /// Convert hash to readable code
  static String _hashToCode(String hash) {
    // Use only first 16 characters of hash
    final truncated = hash.substring(0, 16);

    // Map to alphanumeric characters
    final code = StringBuffer();
    for (int i = 0; i < truncated.length; i += 2) {
      final hexByte = truncated.substring(i, i + 2);
      final byteValue = int.parse(hexByte, radix: 16);

      // Map to alphanumeric (0-9, A-Z)
      final charIndex = byteValue % 36;
      if (charIndex < 10) {
        code.write(String.fromCharCode(48 + charIndex)); // 0-9
      } else {
        code.write(String.fromCharCode(65 + charIndex - 10)); // A-Z
      }
    }

    return code.toString();
  }

  /// Format code as XXXX-XXXX
  static String _formatCode(String code) {
    if (code.length >= 8) {
      return '${code.substring(0, 4)}-${code.substring(4, 8)}';
    }
    return code;
  }

  /// Generate verification metadata
  static Map<String, dynamic> generateVerificationMetadata({
    required String documentId,
    required String documentType,
    required DateTime createdAt,
  }) {
    final code = generateVerificationCode(
      documentId: documentId,
      documentType: documentType,
      createdAt: createdAt,
    );

    return {
      'verification_code': code,
      'document_id': documentId,
      'document_type': documentType,
      'created_at': createdAt.toIso8601String(),
      'verification_url': '/verify/$code',
    };
  }
}
