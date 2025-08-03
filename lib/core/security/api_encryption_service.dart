import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';

class ApiEncryptionService {
  static const String _masterKey = 'IPTV_Player_Master_Key_2024';
  static const String _ivKey = 'Advanced_IV_Key_2024';

  static late final Encrypter _encrypter;
  static late final IV _iv;

  /// Initialize encryption service
  static void initialize() {
    final key = Key.fromUtf8(_masterKey.padRight(32, '0').substring(0, 32));
    _iv = IV.fromUtf8(_ivKey.padRight(16, '0').substring(0, 16));
    _encrypter = Encrypter(AES(key, mode: AESMode.cbc));
  }

  /// Encrypts sensitive data (playlists, credentials)
  static String encryptData(String data) {
    try {
      final encrypted = _encrypter.encrypt(data, iv: _iv);
      return encrypted.base64;
    } catch (e) {
      return data; // Return original if encryption fails
    }
  }

  /// Decrypts sensitive data
  static String decryptData(String encryptedData) {
    try {
      final encrypted = Encrypted.fromBase64(encryptedData);
      return _encrypter.decrypt(encrypted, iv: _iv);
    } catch (e) {
      return encryptedData; // Return original if decryption fails
    }
  }

  /// Encrypts playlist URLs
  static String encryptPlaylistUrl(String url) {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final data = json.encode({
      'url': url,
      'timestamp': timestamp,
      'checksum': _generateChecksum(url + timestamp),
    });

    return encryptData(data);
  }

  /// Decrypts playlist URLs
  static String decryptPlaylistUrl(String encryptedUrl) {
    try {
      final decrypted = decryptData(encryptedUrl);
      final data = json.decode(decrypted) as Map<String, dynamic>;

      final url = data['url'] as String;
      final timestamp = data['timestamp'] as String;
      final checksum = data['checksum'] as String;

      // Verify checksum
      if (_generateChecksum(url + timestamp) == checksum) {
        return url;
      }

      return encryptedUrl;
    } catch (e) {
      return encryptedUrl;
    }
  }

  /// Encrypts Xtream Codes credentials
  static String encryptCredentials(String username, String password) {
    final data = json.encode({
      'username': username,
      'password': password,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'checksum': _generateChecksum(username + password),
    });

    return encryptData(data);
  }

  /// Decrypts Xtream Codes credentials
  static Map<String, String> decryptCredentials(String encryptedCredentials) {
    try {
      final decrypted = decryptData(encryptedCredentials);
      final data = json.decode(decrypted) as Map<String, dynamic>;

      final username = data['username'] as String;
      final password = data['password'] as String;
      final checksum = data['checksum'] as String;

      // Verify checksum
      if (_generateChecksum(username + password) == checksum) {
        return {'username': username, 'password': password};
      }

      return {};
    } catch (e) {
      return {};
    }
  }

  /// Encrypts EPG data
  static String encryptEpgData(String epgData) {
    final compressed = _compressData(epgData);
    return encryptData(compressed);
  }

  /// Decrypts EPG data
  static String decryptEpgData(String encryptedEpgData) {
    try {
      final decrypted = decryptData(encryptedEpgData);
      return _decompressData(decrypted);
    } catch (e) {
      return encryptedEpgData;
    }
  }

  /// Creates a secure API request signature
  static String createApiSignature(
    String endpoint,
    Map<String, dynamic> params,
  ) {
    final sortedParams = Map.fromEntries(
      params.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );

    final paramString = sortedParams.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');

    final data = '$endpoint?$paramString$_masterKey';
    final bytes = utf8.encode(data);
    final digest = sha256.convert(bytes);

    return base64.encode(digest.bytes);
  }

  /// Validates API response integrity
  static bool validateApiResponse(String response, String expectedSignature) {
    try {
      final data = json.decode(response);
      final actualSignature = createApiSignature('response', data);
      return actualSignature == expectedSignature;
    } catch (e) {
      return false;
    }
  }

  /// Encrypts sensitive configuration data
  static String encryptConfig(Map<String, dynamic> config) {
    final data = json.encode(config);
    return encryptData(data);
  }

  /// Decrypts sensitive configuration data
  static Map<String, dynamic> decryptConfig(String encryptedConfig) {
    try {
      final decrypted = decryptData(encryptedConfig);
      return json.decode(decrypted) as Map<String, dynamic>;
    } catch (e) {
      return {};
    }
  }

  /// Creates a secure session token
  static String createSessionToken(String userId, String deviceId) {
    final data = json.encode({
      'userId': userId,
      'deviceId': deviceId,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'expires': DateTime.now()
          .add(const Duration(hours: 24))
          .millisecondsSinceEpoch,
    });

    return encryptData(data);
  }

  /// Validates a session token
  static bool validateSessionToken(String token) {
    try {
      final decrypted = decryptData(token);
      final data = json.decode(decrypted) as Map<String, dynamic>;

      final expires = data['expires'] as int;
      final now = DateTime.now().millisecondsSinceEpoch;

      return now < expires;
    } catch (e) {
      return false;
    }
  }

  /// Extracts user ID from session token
  static String? getUserIdFromToken(String token) {
    try {
      final decrypted = decryptData(token);
      final data = json.decode(decrypted) as Map<String, dynamic>;
      return data['userId'] as String?;
    } catch (e) {
      return null;
    }
  }

  /// Creates a secure license key
  static String createLicenseKey(
    String userId,
    String deviceId,
    DateTime expiry,
  ) {
    final data = json.encode({
      'userId': userId,
      'deviceId': deviceId,
      'expiry': expiry.millisecondsSinceEpoch,
      'checksum': _generateChecksum(
        '$userId$deviceId${expiry.millisecondsSinceEpoch}',
      ),
    });

    return encryptData(data);
  }

  /// Validates a license key
  static bool validateLicenseKey(String licenseKey) {
    try {
      final decrypted = decryptData(licenseKey);
      final data = json.decode(decrypted) as Map<String, dynamic>;

      final expiry = data['expiry'] as int;
      final checksum = data['checksum'] as String;
      final userId = data['userId'] as String;
      final deviceId = data['deviceId'] as String;

      // Verify checksum
      if (_generateChecksum('$userId$deviceId$expiry') != checksum) {
        return false;
      }

      // Check expiry
      final now = DateTime.now().millisecondsSinceEpoch;
      return now < expiry;
    } catch (e) {
      return false;
    }
  }

  /// Helper method to generate checksums
  static String _generateChecksum(String data) {
    final bytes = utf8.encode(data + _masterKey);
    final digest = sha256.convert(bytes);
    return base64.encode(digest.bytes).substring(0, 16);
  }

  /// Simple data compression
  static String _compressData(String data) {
    // Simple compression by removing extra whitespace
    return data.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Simple data decompression
  static String _decompressData(String compressedData) {
    // For this simple implementation, return as-is
    return compressedData;
  }
}
