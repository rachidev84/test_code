import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';

class VpnIntegrationService {
  static const String _vpnApiUrl = 'https://vpn.iptvplayer.com/api';
  static const String _vpnConfigUrl = 'https://vpn.iptvplayer.com/config';

  static bool _isConnected = false;
  static String? _currentServer;
  static String? _currentProtocol;
  // static Map<String, dynamic>? _vpnConfig;

  /// Initialize VPN service
  static Future<void> initialize() async {
    await _loadVpnConfiguration();
  }

  /// Available VPN protocols
  static const List<String> availableProtocols = [
    'OpenVPN',
    'WireGuard',
    'IKEv2',
  ];

  /// Available server locations
  static const List<String> availableLocations = [
    'United States',
    'United Kingdom',
    'Germany',
    'Netherlands',
    'Japan',
    'Singapore',
    'Australia',
    'Canada',
  ];

  /// Connect to VPN
  static Future<VpnConnectionResult> connect({
    required String server,
    required String protocol,
    String? username,
    String? password,
  }) async {
    try {
      // Validate server and protocol
      if (!availableLocations.contains(server)) {
        return VpnConnectionResult(
          success: false,
          error: 'Invalid server location: $server',
        );
      }

      if (!availableProtocols.contains(protocol)) {
        return VpnConnectionResult(
          success: false,
          error: 'Invalid protocol: $protocol',
        );
      }

      // Check current connectivity
      final connectivityResults = await Connectivity().checkConnectivity();
      if (connectivityResults.isEmpty ||
          connectivityResults.first == ConnectivityResult.none) {
        return VpnConnectionResult(
          success: false,
          error: 'No internet connection available',
        );
      }

      // Get VPN configuration
      final config = await _getVpnConfig(server, protocol);
      if (config == null) {
        return VpnConnectionResult(
          success: false,
          error: 'Failed to get VPN configuration',
        );
      }

      // Attempt connection
      final success = await _establishVpnConnection(config, username, password);

      if (success) {
        _isConnected = true;
        _currentServer = server;
        _currentProtocol = protocol;

        return VpnConnectionResult(
          success: true,
          server: server,
          protocol: protocol,
          ipAddress: await _getCurrentIpAddress(),
        );
      } else {
        return VpnConnectionResult(
          success: false,
          error: 'Failed to establish VPN connection',
        );
      }
    } catch (e) {
      return VpnConnectionResult(
        success: false,
        error: 'VPN connection failed: ${e.toString()}',
      );
    }
  }

  /// Disconnect from VPN
  static Future<bool> disconnect() async {
    try {
      if (!_isConnected) {
        return true;
      }

      final success = await _terminateVpnConnection();

      if (success) {
        _isConnected = false;
        _currentServer = null;
        _currentProtocol = null;
      }

      return success;
    } catch (e) {
      return false;
    }
  }

  /// Get current connection status
  static Future<VpnConnectionStatus> getConnectionStatus() async {
    try {
      if (!_isConnected) {
        return VpnConnectionStatus.disconnected;
      }

      // Check if VPN is still active
      final isActive = await _checkVpnConnection();

      if (isActive) {
        return VpnConnectionStatus.connected;
      } else {
        _isConnected = false;
        return VpnConnectionStatus.disconnected;
      }
    } catch (e) {
      return VpnConnectionStatus.error;
    }
  }

  /// Get current IP address
  static Future<String?> getCurrentIpAddress() async {
    try {
      return await _getCurrentIpAddress();
    } catch (e) {
      return null;
    }
  }

  /// Get server latency
  static Future<Map<String, int>> getServerLatency() async {
    try {
      final latencies = <String, int>{};

      for (final server in availableLocations) {
        final latency = await _pingServer(server);
        latencies[server] = latency;
      }

      return latencies;
    } catch (e) {
      return {};
    }
  }

  /// Get optimal server based on latency
  static Future<String?> getOptimalServer() async {
    try {
      final latencies = await getServerLatency();

      if (latencies.isEmpty) {
        return null;
      }

      // Find server with lowest latency
      String? optimalServer;
      int lowestLatency = 999999;

      latencies.forEach((server, latency) {
        if (latency < lowestLatency && latency > 0) {
          lowestLatency = latency;
          optimalServer = server;
        }
      });

      return optimalServer;
    } catch (e) {
      return null;
    }
  }

  /// Test VPN connection
  static Future<VpnTestResult> testConnection() async {
    try {
      if (!_isConnected) {
        return VpnTestResult(success: false, error: 'VPN not connected');
      }

      final originalIp = await _getOriginalIpAddress();
      final currentIp = await _getCurrentIpAddress();

      if (originalIp == null || currentIp == null) {
        return VpnTestResult(
          success: false,
          error: 'Failed to get IP addresses',
        );
      }

      final ipChanged = originalIp != currentIp;
      final speed = await _testConnectionSpeed();
      final latency = await _testConnectionLatency();

      return VpnTestResult(
        success: true,
        ipChanged: ipChanged,
        originalIp: originalIp,
        currentIp: currentIp,
        speed: speed,
        latency: latency,
      );
    } catch (e) {
      return VpnTestResult(
        success: false,
        error: 'Connection test failed: ${e.toString()}',
      );
    }
  }

  /// Get VPN statistics
  static Future<VpnStatistics> getStatistics() async {
    try {
      if (!_isConnected) {
        return VpnStatistics(
          isConnected: false,
          bytesReceived: 0,
          bytesSent: 0,
          connectionTime: Duration.zero,
        );
      }

      final stats = await _getVpnStatistics();

      return VpnStatistics(
        isConnected: true,
        bytesReceived: stats['bytesReceived'] ?? 0,
        bytesSent: stats['bytesSent'] ?? 0,
        connectionTime: Duration(seconds: stats['connectionTime'] ?? 0),
      );
    } catch (e) {
      return VpnStatistics(
        isConnected: false,
        bytesReceived: 0,
        bytesSent: 0,
        connectionTime: Duration.zero,
      );
    }
  }

  /// Load VPN configuration
  static Future<void> _loadVpnConfiguration() async {
    try {
      final response = await http.get(Uri.parse(_vpnConfigUrl));

      if (response.statusCode == 200) {
        // _vpnConfig = json.decode(response.body); // Removed unused field
      }
    } catch (e) {
      // Use default configuration
      // _vpnConfig = { // Removed unused field
      //   'servers': availableLocations,
      //   'protocols': availableProtocols,
      //   'defaultServer': 'United States',
      //   'defaultProtocol': 'OpenVPN',
      // };
    }
  }

  /// Get VPN configuration for specific server and protocol
  static Future<Map<String, dynamic>?> _getVpnConfig(
    String server,
    String protocol,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$_vpnApiUrl/config?server=$server&protocol=$protocol'),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// Establish VPN connection
  static Future<bool> _establishVpnConnection(
    Map<String, dynamic> config,
    String? username,
    String? password,
  ) async {
    try {
      // This would typically use platform-specific VPN APIs
      // For now, we'll simulate a successful connection

      // Simulate connection delay
      await Future.delayed(const Duration(seconds: 2));

      // Simulate connection success
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Terminate VPN connection
  static Future<bool> _terminateVpnConnection() async {
    try {
      // This would typically use platform-specific VPN APIs
      // For now, we'll simulate a successful disconnection

      // Simulate disconnection delay
      await Future.delayed(const Duration(seconds: 1));

      // Simulate disconnection success
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Check if VPN connection is active
  static Future<bool> _checkVpnConnection() async {
    try {
      // This would typically check platform-specific VPN status
      // For now, we'll return the stored connection status
      return _isConnected;
    } catch (e) {
      return false;
    }
  }

  /// Get current IP address
  static Future<String?> _getCurrentIpAddress() async {
    try {
      final response = await http.get(Uri.parse('https://api.ipify.org'));

      if (response.statusCode == 200) {
        return response.body;
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get original IP address (before VPN)
  static Future<String?> _getOriginalIpAddress() async {
    try {
      // This would typically be stored when the app starts
      // For now, we'll get it from the same service
      return await _getCurrentIpAddress();
    } catch (e) {
      return null;
    }
  }

  /// Ping server to measure latency
  static Future<int> _pingServer(String server) async {
    try {
      final stopwatch = Stopwatch()..start();

      final response = await http
          .get(
            Uri.parse('https://$server.vpn.iptvplayer.com/ping'),
            headers: {'Connection': 'close'},
          )
          .timeout(const Duration(seconds: 5));

      stopwatch.stop();

      if (response.statusCode == 200) {
        return stopwatch.elapsedMilliseconds;
      }

      return -1;
    } catch (e) {
      return -1;
    }
  }

  /// Test connection speed
  static Future<double> _testConnectionSpeed() async {
    try {
      final stopwatch = Stopwatch()..start();

      final response = await http
          .get(Uri.parse('https://speedtest.iptvplayer.com/test'))
          .timeout(const Duration(seconds: 10));

      stopwatch.stop();

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['speed'] ?? 0.0;
      }

      return 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  /// Test connection latency
  static Future<int> _testConnectionLatency() async {
    try {
      final stopwatch = Stopwatch()..start();

      final response = await http
          .get(Uri.parse('https://latency.iptvplayer.com/test'))
          .timeout(const Duration(seconds: 5));

      stopwatch.stop();

      if (response.statusCode == 200) {
        return stopwatch.elapsedMilliseconds;
      }

      return -1;
    } catch (e) {
      return -1;
    }
  }

  /// Get VPN statistics
  static Future<Map<String, dynamic>> _getVpnStatistics() async {
    try {
      // This would typically get statistics from platform-specific VPN APIs
      // For now, we'll return simulated data

      return {
        'bytesReceived': 1024 * 1024 * 50, // 50 MB
        'bytesSent': 1024 * 1024 * 10, // 10 MB
        'connectionTime': 3600, // 1 hour
      };
    } catch (e) {
      return {};
    }
  }

  /// Get current connection info
  static VpnConnectionInfo? getCurrentConnectionInfo() {
    if (!_isConnected) {
      return null;
    }

    return VpnConnectionInfo(
      server: _currentServer!,
      protocol: _currentProtocol!,
      isConnected: true,
    );
  }

  /// Check if VPN is supported on current platform
  static bool isVpnSupported() {
    return Platform.isAndroid ||
        Platform.isIOS ||
        Platform.isWindows ||
        Platform.isMacOS;
  }

  /// Get recommended protocol for current platform
  static String getRecommendedProtocol() {
    if (Platform.isAndroid) {
      return 'OpenVPN';
    } else if (Platform.isIOS) {
      return 'IKEv2';
    } else if (Platform.isWindows) {
      return 'OpenVPN';
    } else if (Platform.isMacOS) {
      return 'IKEv2';
    } else {
      return 'OpenVPN';
    }
  }
}

/// VPN connection result
class VpnConnectionResult {
  final bool success;
  final String? server;
  final String? protocol;
  final String? ipAddress;
  final String? error;

  VpnConnectionResult({
    required this.success,
    this.server,
    this.protocol,
    this.ipAddress,
    this.error,
  });
}

/// VPN connection status
enum VpnConnectionStatus {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error,
}

/// VPN connection info
class VpnConnectionInfo {
  final String server;
  final String protocol;
  final bool isConnected;

  VpnConnectionInfo({
    required this.server,
    required this.protocol,
    required this.isConnected,
  });
}

/// VPN test result
class VpnTestResult {
  final bool success;
  final bool? ipChanged;
  final String? originalIp;
  final String? currentIp;
  final double? speed;
  final int? latency;
  final String? error;

  VpnTestResult({
    required this.success,
    this.ipChanged,
    this.originalIp,
    this.currentIp,
    this.speed,
    this.latency,
    this.error,
  });
}

/// VPN statistics
class VpnStatistics {
  final bool isConnected;
  final int bytesReceived;
  final int bytesSent;
  final Duration connectionTime;

  VpnStatistics({
    required this.isConnected,
    required this.bytesReceived,
    required this.bytesSent,
    required this.connectionTime,
  });

  double get totalDataUsage =>
      (bytesReceived + bytesSent) / (1024 * 1024); // MB
  String get formattedConnectionTime {
    final hours = connectionTime.inHours;
    final minutes = connectionTime.inMinutes % 60;
    final seconds = connectionTime.inSeconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }
}
