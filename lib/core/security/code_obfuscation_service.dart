import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

class CodeObfuscationService {
  static const String _salt = 'IPTV_Player_Security_2024';
  static const String _key = 'Advanced_Anti_Reskin_Protection';

  // Obfuscated string storage
  static final Map<String, String> _obfuscatedStrings = {};

  /// Obfuscates a string to prevent easy reverse engineering
  static String obfuscateString(String input) {
    if (_obfuscatedStrings.containsKey(input)) {
      return _obfuscatedStrings[input]!;
    }

    final bytes = utf8.encode(input + _salt);
    final digest = sha256.convert(bytes);
    final obfuscated = base64.encode(digest.bytes);

    _obfuscatedStrings[input] = obfuscated;
    return obfuscated;
  }

  /// Deobfuscates a string (for runtime use)
  static String deobfuscateString(String obfuscated) {
    try {
      final bytes = base64.decode(obfuscated);
      final digest = sha256.convert(bytes);
      final original = utf8.decode(digest.bytes);

      // Remove salt
      if (original.endsWith(_salt)) {
        return original.substring(0, original.length - _salt.length);
      }
      return original;
    } catch (e) {
      return obfuscated; // Return original if deobfuscation fails
    }
  }

  /// Generates a device fingerprint for license validation
  static String generateDeviceFingerprint() {
    final random = Random.secure();
    final components = [
      DateTime.now().millisecondsSinceEpoch.toString(),
      random.nextInt(1000000).toString(),
      _salt,
      _key,
    ];

    final fingerprint = components.join('_');
    final bytes = utf8.encode(fingerprint);
    final digest = sha256.convert(bytes);

    return base64.encode(digest.bytes).substring(0, 32);
  }

  /// Creates an obfuscated API key
  static String obfuscateApiKey(String apiKey) {
    final combined = apiKey + _key + _salt;
    final bytes = utf8.encode(combined);
    final digest = sha256.convert(bytes);

    return base64.encode(digest.bytes);
  }

  /// Validates an obfuscated API key
  static bool validateApiKey(String obfuscatedKey, String originalKey) {
    final expected = obfuscateApiKey(originalKey);
    return obfuscatedKey == expected;
  }

  /// Obfuscates sensitive URLs (playlists, streams)
  static String obfuscateUrl(String url) {
    final encoded = base64.encode(utf8.encode(url));
    final reversed = encoded.split('').reversed.join('');
    final salted = reversed + _salt;

    final bytes = utf8.encode(salted);
    final digest = sha256.convert(bytes);

    return base64.encode(digest.bytes);
  }

  /// Deobfuscates URLs for runtime use
  static String deobfuscateUrl(String obfuscatedUrl) {
    try {
      final bytes = base64.decode(obfuscatedUrl);
      final digest = sha256.convert(bytes);
      final salted = utf8.decode(digest.bytes);

      if (salted.endsWith(_salt)) {
        final reversed = salted.substring(0, salted.length - _salt.length);
        final encoded = reversed.split('').reversed.join('');
        return utf8.decode(base64.decode(encoded));
      }
      return obfuscatedUrl;
    } catch (e) {
      return obfuscatedUrl; // Return original if deobfuscation fails
    }
  }

  /// Creates a checksum for code integrity verification
  static String generateCodeChecksum(String code) {
    final combined = code + _salt + _key;
    final bytes = utf8.encode(combined);
    final digest = sha256.convert(bytes);

    return base64.encode(digest.bytes);
  }

  /// Verifies code integrity
  static bool verifyCodeIntegrity(String code, String expectedChecksum) {
    final actualChecksum = generateCodeChecksum(code);
    return actualChecksum == expectedChecksum;
  }

  /// Obfuscates class names and method names
  static String obfuscateIdentifier(String identifier) {
    final random = Random.secure();
    final prefix = String.fromCharCodes(
      List.generate(3, (_) => random.nextInt(26) + 97),
    );

    final combined = prefix + identifier + _salt;
    final bytes = utf8.encode(combined);
    final digest = sha256.convert(bytes);

    return prefix + base64.encode(digest.bytes).substring(0, 8);
  }

  /// Creates a secure random token
  static String generateSecureToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));

    return base64.encode(bytes);
  }

  /// Validates a secure token
  static bool validateSecureToken(String token) {
    try {
      final bytes = base64.decode(token);
      return bytes.length == 32;
    } catch (e) {
      return false;
    }
  }
}
