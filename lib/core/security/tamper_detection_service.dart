import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
// import 'api_encryption_service.dart';
import 'code_obfuscation_service.dart';

class TamperDetectionService {
  static const String _integrityKey = 'app_integrity_check';
  static const String _checksumKey = 'Code_Integrity_Checksum_2024';

  static bool _isInitialized = false;
  static String? _appChecksum;
  static String? _deviceFingerprint;
  // static DateTime? _lastIntegrityCheck;

  /// Initialize tamper detection
  static Future<void> initialize() async {
    if (_isInitialized) return;

    _deviceFingerprint = await _generateDeviceFingerprint();
    _appChecksum = await _calculateAppChecksum();
    _isInitialized = true;
  }

  /// Performs comprehensive integrity check
  static Future<TamperDetectionResult> performIntegrityCheck() async {
    if (!_isInitialized) {
      await initialize();
    }

    final results = <TamperDetectionIssue>[];

    // Check for debug mode
    if (await _isDebugMode()) {
      results.add(TamperDetectionIssue.debugMode);
    }

    // Check for emulator
    if (await _isEmulator()) {
      results.add(TamperDetectionIssue.emulator);
    }

    // Check for rooted/jailbroken device
    if (await _isDeviceCompromised()) {
      results.add(TamperDetectionIssue.deviceCompromised);
    }

    // Check for code modification
    if (await _isCodeModified()) {
      results.add(TamperDetectionIssue.codeModified);
    }

    // Check for app repackaging
    if (await _isAppRepackaged()) {
      results.add(TamperDetectionIssue.appRepackaged);
    }

    // Check for runtime manipulation
    if (await _isRuntimeManipulated()) {
      results.add(TamperDetectionIssue.runtimeManipulation);
    }

    // Check for network interception
    if (await _isNetworkIntercepted()) {
      results.add(TamperDetectionIssue.networkInterception);
    }

    // _lastIntegrityCheck = DateTime.now(); // This line is removed

    return TamperDetectionResult(
      issues: results,
      isCompromised: results.isNotEmpty,
      timestamp: DateTime.now(),
    );
  }

  /// Checks if the app is running in debug mode
  static Future<bool> _isDebugMode() async {
    try {
      // Check for debug flags
      final debugFlags = [
        '--debug',
        '--profile',
        '--trace-startup',
        '--enable-software-rendering',
      ];

      for (final flag in debugFlags) {
        if (Platform.resolvedExecutable.contains(flag)) {
          return true;
        }
      }

      // Check for debug environment variables
      final debugEnvVars = [
        'FLUTTER_DEBUG',
        'DART_VM_OPTIONS',
        'FLUTTER_ANALYZE',
      ];

      for (final envVar in debugEnvVars) {
        if (Platform.environment.containsKey(envVar)) {
          return true;
        }
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Checks if running on emulator
  static Future<bool> _isEmulator() async {
    try {
      final deviceInfo = DeviceInfoPlugin();

      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;

        // Check for emulator indicators
        final emulatorIndicators = [
          'goldfish',
          'ranchu',
          'generic',
          'sdk',
          'google_sdk',
          'vbox86p',
          'vbox86tp',
        ];

        for (final indicator in emulatorIndicators) {
          if (androidInfo.model.toLowerCase().contains(indicator) ||
              androidInfo.brand.toLowerCase().contains(indicator) ||
              androidInfo.product.toLowerCase().contains(indicator)) {
            return true;
          }
        }

        // Check for emulator-specific files
        final emulatorFiles = [
          '/sys/qemu_trace',
          '/system/bin/qemu-props',
          '/dev/socket/qemud',
          '/dev/qemu_pipe',
        ];

        for (final file in emulatorFiles) {
          if (await File(file).exists()) {
            return true;
          }
        }
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;

        // Check for iOS Simulator
        if (iosInfo.name.toLowerCase().contains('simulator') ||
            iosInfo.model.toLowerCase().contains('simulator')) {
          return true;
        }
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Checks if device is compromised (rooted/jailbroken)
  static Future<bool> _isDeviceCompromised() async {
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
      // Check for su binary
      final suResult = await Process.run('which', ['su']);
      if (suResult.exitCode == 0) {
        return true;
      }

      // Check for common root apps
      final rootApps = [
        '/system/app/Superuser.apk',
        '/system/xbin/su',
        '/system/bin/su',
        '/sbin/su',
        '/system/su',
        '/system/bin/.ext/.su',
        '/system/etc/init.d/99SuperSUDaemon',
        '/dev/com.koushikdutta.superuser.daemon/',
      ];

      for (final app in rootApps) {
        if (await File(app).exists()) {
          return true;
        }
      }

      // Check for writable system partition
      final systemResult = await Process.run('mount', []);
      if (systemResult.exitCode == 0) {
        final output = systemResult.stdout.toString();
        if (output.contains('/system') && output.contains('rw,')) {
          return true;
        }
      }

      return false;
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
        '/private/var/lib/cydia',
        '/private/var/mobile/Library/SBSettings/Themes',
        '/Library/MobileSubstrate/DynamicLibraries/Veency.plist',
        '/Library/MobileSubstrate/DynamicLibraries/LiveClock.plist',
        '/System/Library/LaunchDaemons/com.ikey.bbot.plist',
        '/System/Library/LaunchDaemons/com.saurik.Cydia.Startup.plist',
      ];

      for (final file in jailbreakFiles) {
        if (await File(file).exists()) {
          return true;
        }
      }

      // Check for writable system directories
      final writableDirs = [
        '/private/var/stash',
        '/private/var/mobile/Library/Caches',
      ];

      for (final dir in writableDirs) {
        try {
          final testFile = File('$dir/test_write');
          await testFile.writeAsString('test');
          await testFile.delete();
          return true; // If we can write, likely jailbroken
        } catch (e) {
          // Continue checking
        }
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Checks if code has been modified
  static Future<bool> _isCodeModified() async {
    try {
      final currentChecksum = await _calculateAppChecksum();
      return currentChecksum != _appChecksum;
    } catch (e) {
      return true; // Assume modified if we can't verify
    }
  }

  /// Checks if app has been repackaged
  static Future<bool> _isAppRepackaged() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();

      // Check for expected package name
      if (packageInfo.packageName != 'com.iptvplayer.app') {
        return true;
      }

      // Check for expected version
      if (packageInfo.version != '1.0.0') {
        return true;
      }

      // Check for expected build number
      if (packageInfo.buildNumber != '1') {
        return true;
      }

      return false;
    } catch (e) {
      return true; // Assume repackaged if we can't verify
    }
  }

  /// Checks for runtime manipulation
  static Future<bool> _isRuntimeManipulated() async {
    try {
      // Check for common debugging tools
      final debugTools = ['frida', 'xposed', 'substrate', 'cydia', 'flex'];

      for (final tool in debugTools) {
        if (Platform.environment.values.any(
          (value) => value.toLowerCase().contains(tool),
        )) {
          return true;
        }
      }

      // Check for suspicious environment variables
      final suspiciousVars = [
        'DYLD_INSERT_LIBRARIES',
        'DYLD_FRAMEWORK_PATH',
        'DYLD_LIBRARY_PATH',
      ];

      for (final envVar in suspiciousVars) {
        if (Platform.environment.containsKey(envVar)) {
          return true;
        }
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Checks for network interception
  static Future<bool> _isNetworkIntercepted() async {
    try {
      // Check for proxy settings
      final proxyVars = [
        'HTTP_PROXY',
        'HTTPS_PROXY',
        'http_proxy',
        'https_proxy',
      ];

      for (final proxyVar in proxyVars) {
        if (Platform.environment.containsKey(proxyVar)) {
          return true;
        }
      }

      // Check for VPN indicators
      final vpnIndicators = ['tun0', 'tap0', 'ppp0'];

      try {
        final result = await Process.run('ifconfig', []);
        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          for (final indicator in vpnIndicators) {
            if (output.contains(indicator)) {
              return true;
            }
          }
        }
      } catch (e) {
        // Ignore ifconfig errors
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Generates device fingerprint
  static Future<String> _generateDeviceFingerprint() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      final components = <String>[];

      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        components.addAll([
          androidInfo.brand,
          androidInfo.model,
          androidInfo.id,
          androidInfo.version.release,
        ]);
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        components.addAll([
          iosInfo.name,
          iosInfo.model,
          iosInfo.systemName,
          iosInfo.systemVersion,
        ]);
      }

      final fingerprint = components.join('_') + _integrityKey;
      final bytes = utf8.encode(fingerprint);
      final digest = sha256.convert(bytes);

      return base64.encode(digest.bytes).substring(0, 32);
    } catch (e) {
      return CodeObfuscationService.generateDeviceFingerprint();
    }
  }

  /// Calculates app checksum
  static Future<String> _calculateAppChecksum() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final components = [
        packageInfo.packageName,
        packageInfo.version,
        packageInfo.buildNumber,
        _checksumKey,
      ];

      final checksum = components.join('_');
      final bytes = utf8.encode(checksum);
      final digest = sha256.convert(bytes);

      return base64.encode(digest.bytes);
    } catch (e) {
      return '';
    }
  }

  /// Gets tamper detection status
  static Future<TamperDetectionStatus> getStatus() async {
    final result = await performIntegrityCheck();

    if (result.isCompromised) {
      return TamperDetectionStatus.compromised;
    } else if (await _isDebugMode()) {
      return TamperDetectionStatus.debugMode;
    } else {
      return TamperDetectionStatus.secure;
    }
  }

  /// Logs tamper detection event
  static Future<void> logTamperEvent(TamperDetectionIssue issue) async {
    final event = {
      'issue': issue.toString(),
      'timestamp': DateTime.now().toIso8601String(),
      'deviceFingerprint': _deviceFingerprint,
      'appChecksum': _appChecksum,
    };

    // This would typically send to a security monitoring service
    debugPrint('TAMPER_DETECTED: ${json.encode(event)}');
  }
}

/// Tamper detection issues
enum TamperDetectionIssue {
  debugMode,
  emulator,
  deviceCompromised,
  codeModified,
  appRepackaged,
  runtimeManipulation,
  networkInterception,
}

/// Tamper detection status
enum TamperDetectionStatus { secure, debugMode, compromised }

/// Tamper detection result
class TamperDetectionResult {
  final List<TamperDetectionIssue> issues;
  final bool isCompromised;
  final DateTime timestamp;

  TamperDetectionResult({
    required this.issues,
    required this.isCompromised,
    required this.timestamp,
  });

  bool get hasIssues => issues.isNotEmpty;
  int get issueCount => issues.length;
}
