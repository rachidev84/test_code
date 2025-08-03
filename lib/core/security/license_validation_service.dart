import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'api_encryption_service.dart';
import 'code_obfuscation_service.dart';

class LicenseValidationService {
  static const String _licenseServerUrl =
      'https://license.iptvplayer.com/validate';
  static const String _appId = 'com.iptvplayer.app';
  static const String _version = '1.0.0';

  static String? _deviceId;
  static String? _licenseKey;
  static bool _isValidated = false;
  static DateTime? _lastValidation;

  /// Initialize license validation
  static Future<void> initialize() async {
    _deviceId = await _generateDeviceId();
    _licenseKey = await _loadLicenseKey();
  }

  /// Validates the license key
  static Future<bool> validateLicense() async {
    if (_isValidated && _lastValidation != null) {
      // Check if validation is still recent (within 1 hour)
      final timeSinceValidation = DateTime.now().difference(_lastValidation!);
      if (timeSinceValidation.inHours < 1) {
        return true;
      }
    }

    try {
      if (_licenseKey == null || _deviceId == null) {
        return false;
      }

      // Local validation first
      if (!ApiEncryptionService.validateLicenseKey(_licenseKey!)) {
        return false;
      }

      // Online validation
      final isValid = await _validateWithServer();

      if (isValid) {
        _isValidated = true;
        _lastValidation = DateTime.now();
        await _saveValidationStatus();
      }

      return isValid;
    } catch (e) {
      // Fallback to local validation only
      return ApiEncryptionService.validateLicenseKey(_licenseKey ?? '');
    }
  }

  /// Sets a license key
  static Future<bool> setLicenseKey(String licenseKey) async {
    try {
      // Validate the license key format
      if (!ApiEncryptionService.validateLicenseKey(licenseKey)) {
        return false;
      }

      _licenseKey = licenseKey;
      await _saveLicenseKey(licenseKey);

      // Validate immediately
      return await validateLicense();
    } catch (e) {
      return false;
    }
  }

  /// Gets the current license status
  static Future<LicenseStatus> getLicenseStatus() async {
    if (_licenseKey == null) {
      return LicenseStatus.noLicense;
    }

    if (!_isValidated) {
      return LicenseStatus.notValidated;
    }

    if (await validateLicense()) {
      return LicenseStatus.valid;
    } else {
      return LicenseStatus.invalid;
    }
  }

  /// Checks if the app is in trial mode
  static Future<bool> isTrialMode() async {
    final status = await getLicenseStatus();
    return status == LicenseStatus.noLicense ||
        status == LicenseStatus.notValidated;
  }

  /// Gets trial days remaining
  static Future<int> getTrialDaysRemaining() async {
    final installDate = await _getInstallDate();
    final trialDays = 30; // 30-day trial
    final daysSinceInstall = DateTime.now().difference(installDate).inDays;

    return trialDays - daysSinceInstall;
  }

  /// Checks if trial has expired
  static Future<bool> isTrialExpired() async {
    final daysRemaining = await getTrialDaysRemaining();
    return daysRemaining <= 0;
  }

  /// Validates with license server
  static Future<bool> _validateWithServer() async {
    try {
      final httpClient = HttpClient();

      final request = await httpClient.postUrl(Uri.parse(_licenseServerUrl));
      request.headers.set('Content-Type', 'application/json');
      request.headers.set('User-Agent', 'IPTV Player/$_version');

      final requestData = {
        'appId': _appId,
        'deviceId': _deviceId,
        'licenseKey': _licenseKey,
        'version': _version,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'signature': _createValidationSignature(),
      };

      request.write(json.encode(requestData));
      final response = await request.close();

      if (response.statusCode == 200) {
        final responseData = await response.transform(utf8.decoder).join();
        final data = json.decode(responseData) as Map<String, dynamic>;

        return data['valid'] == true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Generates a unique device ID
  static Future<String> _generateDeviceId() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      String deviceId = '';

      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceId = androidInfo.id;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceId = iosInfo.identifierForVendor ?? '';
      } else if (Platform.isWindows) {
        final windowsInfo = await deviceInfo.windowsInfo;
        deviceId = windowsInfo.deviceId;
      } else if (Platform.isMacOS) {
        final macOsInfo = await deviceInfo.macOsInfo;
        deviceId = macOsInfo.systemGUID ?? '';
      } else if (Platform.isLinux) {
        final linuxInfo = await deviceInfo.linuxInfo;
        deviceId = linuxInfo.machineId ?? '';
      }

      // Create a hash of the device ID for security
      final bytes = utf8.encode(deviceId + _appId);
      final digest = sha256.convert(bytes);

      return base64.encode(digest.bytes).substring(0, 32);
    } catch (e) {
      // Fallback to a random device ID
      return CodeObfuscationService.generateDeviceFingerprint();
    }
  }

  /// Gets the app install date
  static Future<DateTime> _getInstallDate() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final buildDate = DateTime.parse(packageInfo.buildNumber);
      return buildDate;
    } catch (e) {
      // Fallback to a default date
      return DateTime.now().subtract(const Duration(days: 15));
    }
  }

  /// Creates a validation signature
  static String _createValidationSignature() {
    final data =
        '$_appId$_deviceId$_licenseKey$_version${DateTime.now().millisecondsSinceEpoch}';
    final bytes = utf8.encode(data);
    final digest = sha256.convert(bytes);

    return base64.encode(digest.bytes);
  }

  /// Loads the license key from storage
  static Future<String?> _loadLicenseKey() async {
    // This would typically load from secure storage
    // For now, return null to indicate no license
    return null;
  }

  /// Saves the license key to storage
  static Future<void> _saveLicenseKey(String licenseKey) async {
    // This would typically save to secure storage
    // Implementation depends on the storage solution used
  }

  /// Saves validation status
  static Future<void> _saveValidationStatus() async {
    // This would typically save to secure storage
    // Implementation depends on the storage solution used
  }

  /// Checks if the device is rooted/jailbroken
  static Future<bool> isDeviceCompromised() async {
    try {
      if (Platform.isAndroid) {
        return await _isAndroidRooted();
      } else if (Platform.isIOS) {
        return await _isIOSJailbroken();
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Checks if Android device is rooted
  static Future<bool> _isAndroidRooted() async {
    try {
      final result = await Process.run('which', ['su']);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  /// Checks if iOS device is jailbroken
  static Future<bool> _isIOSJailbroken() async {
    try {
      // Check for common jailbreak files
      final jailbreakFiles = [
        '/Applications/Cydia.app',
        '/Library/MobileSubstrate/MobileSubstrate.dylib',
        '/bin/bash',
        '/usr/sbin/sshd',
        '/etc/apt',
        '/private/var/lib/apt/',
      ];

      for (final file in jailbreakFiles) {
        if (await File(file).exists()) {
          return true;
        }
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Gets license information
  static Future<LicenseInfo?> getLicenseInfo() async {
    if (_licenseKey == null) {
      return null;
    }

    try {
      final decrypted = ApiEncryptionService.decryptData(_licenseKey!);
      final data = json.decode(decrypted) as Map<String, dynamic>;

      return LicenseInfo(
        userId: data['userId'] as String?,
        deviceId: data['deviceId'] as String?,
        expiry: DateTime.fromMillisecondsSinceEpoch(data['expiry'] as int),
        isValid: await validateLicense(),
      );
    } catch (e) {
      return null;
    }
  }
}

/// License status enumeration
enum LicenseStatus { noLicense, notValidated, valid, invalid, expired }

/// License information model
class LicenseInfo {
  final String? userId;
  final String? deviceId;
  final DateTime expiry;
  final bool isValid;

  LicenseInfo({
    this.userId,
    this.deviceId,
    required this.expiry,
    required this.isValid,
  });

  bool get isExpired => DateTime.now().isAfter(expiry);
  int get daysUntilExpiry => expiry.difference(DateTime.now()).inDays;
}
