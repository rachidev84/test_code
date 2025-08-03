import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

class NetworkDiagnosticResult {
  final bool isConnected;
  final double pingMs;
  final double downloadSpeedMbps;
  final double uploadSpeedMbps;
  final int packetLoss;
  final String connectionType;
  final List<String> issues;
  final List<String> recommendations;
  final DateTime timestamp;

  NetworkDiagnosticResult({
    required this.isConnected,
    required this.pingMs,
    required this.downloadSpeedMbps,
    required this.uploadSpeedMbps,
    required this.packetLoss,
    required this.connectionType,
    required this.issues,
    required this.recommendations,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'isConnected': isConnected,
      'pingMs': pingMs,
      'downloadSpeedMbps': downloadSpeedMbps,
      'uploadSpeedMbps': uploadSpeedMbps,
      'packetLoss': packetLoss,
      'connectionType': connectionType,
      'issues': issues,
      'recommendations': recommendations,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory NetworkDiagnosticResult.fromMap(Map<String, dynamic> map) {
    return NetworkDiagnosticResult(
      isConnected: map['isConnected'] as bool,
      pingMs: map['pingMs'] as double,
      downloadSpeedMbps: map['downloadSpeedMbps'] as double,
      uploadSpeedMbps: map['uploadSpeedMbps'] as double,
      packetLoss: map['packetLoss'] as int,
      connectionType: map['connectionType'] as String,
      issues: List<String>.from(map['issues']),
      recommendations: List<String>.from(map['recommendations']),
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }
}

class NetworkDiagnosticService {
  final Dio _dio;
  final Connectivity _connectivity;

  // Test URLs for real diagnostics
  static const String _pingHost = '1.1.1.1'; // Cloudflare DNS
  static const String _speedTestUrl =
      'https://httpbin.org/bytes/1048576'; // 1MB test file
  // static const String _streamTestUrl =
  //     'https://httpbin.org/stream/10'; // Streaming test

  NetworkDiagnosticService({
    required Dio dio,
    required Connectivity connectivity,
  }) : _dio = dio,
       _connectivity = connectivity;

  /// Perform comprehensive network diagnostics
  Future<NetworkDiagnosticResult> performDiagnostics() async {
    final timestamp = DateTime.now();
    final issues = <String>[];
    final recommendations = <String>[];

    try {
      // 1. Check basic connectivity
      final isConnected = await _checkBasicConnectivity();
      if (!isConnected) {
        issues.add('No internet connection detected');
        recommendations.add('Check your Wi-Fi or mobile data connection');
        recommendations.add('Restart your router if using Wi-Fi');
        return NetworkDiagnosticResult(
          isConnected: false,
          pingMs: 0,
          downloadSpeedMbps: 0,
          uploadSpeedMbps: 0,
          packetLoss: 100,
          connectionType: 'None',
          issues: issues,
          recommendations: recommendations,
          timestamp: timestamp,
        );
      }

      // 2. Get connection type
      final connectionType = await _getConnectionType();

      // 3. Measure ping to 1.1.1.1
      final pingMs = await _measurePing(_pingHost);

      // 4. Test packet loss
      final packetLoss = await _testPacketLoss(_pingHost);

      // 5. Measure download speed
      final downloadSpeedMbps = await _measureDownloadSpeed();

      // 6. Measure upload speed
      final uploadSpeedMbps = await _measureUploadSpeed();

      // 7. Analyze results and generate recommendations
      _analyzeResults(
        pingMs: pingMs,
        downloadSpeedMbps: downloadSpeedMbps,
        uploadSpeedMbps: uploadSpeedMbps,
        packetLoss: packetLoss,
        connectionType: connectionType,
        issues: issues,
        recommendations: recommendations,
      );

      return NetworkDiagnosticResult(
        isConnected: true,
        pingMs: pingMs,
        downloadSpeedMbps: downloadSpeedMbps,
        uploadSpeedMbps: uploadSpeedMbps,
        packetLoss: packetLoss,
        connectionType: connectionType,
        issues: issues,
        recommendations: recommendations,
        timestamp: timestamp,
      );
    } catch (e) {
      issues.add('Diagnostic failed: ${e.toString()}');
      recommendations.add('Try running diagnostics again');
      recommendations.add('Check if your device has proper internet access');

      return NetworkDiagnosticResult(
        isConnected: false,
        pingMs: 0,
        downloadSpeedMbps: 0,
        uploadSpeedMbps: 0,
        packetLoss: 100,
        connectionType: 'Unknown',
        issues: issues,
        recommendations: recommendations,
        timestamp: timestamp,
      );
    }
  }

  /// Check basic internet connectivity
  Future<bool> _checkBasicConnectivity() async {
    try {
      final connectivityResults = await _connectivity.checkConnectivity();
      if (connectivityResults.isEmpty ||
          connectivityResults.first == ConnectivityResult.none) {
        return false;
      }

      // Test actual internet connectivity by pinging 1.1.1.1
      final result = await InternetAddress.lookup(_pingHost);
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Get current connection type
  Future<String> _getConnectionType() async {
    try {
      final connectivityResults = await _connectivity.checkConnectivity();
      if (connectivityResults.isEmpty) {
        return 'Unknown';
      }

      final connectivityResult = connectivityResults.first;
      switch (connectivityResult) {
        case ConnectivityResult.wifi:
          return 'Wi-Fi';
        case ConnectivityResult.mobile:
          return 'Mobile Data';
        case ConnectivityResult.ethernet:
          return 'Ethernet';
        case ConnectivityResult.vpn:
          return 'VPN';
        case ConnectivityResult.bluetooth:
          return 'Bluetooth';
        case ConnectivityResult.other:
          return 'Other';
        case ConnectivityResult.none:
          return 'None';
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  /// Measure ping to specified host
  Future<double> _measurePing(String host) async {
    final pings = <double>[];
    const int pingCount = 5;

    for (int i = 0; i < pingCount; i++) {
      try {
        final stopwatch = Stopwatch()..start();
        final socket = await Socket.connect(
          host,
          80,
          timeout: const Duration(seconds: 5),
        );
        stopwatch.stop();
        socket.destroy();

        final pingMs = stopwatch.elapsedMicroseconds / 1000.0;
        pings.add(pingMs);

        // Small delay between pings
        await Future.delayed(const Duration(milliseconds: 200));
      } catch (e) {
        pings.add(5000.0); // 5 seconds timeout
      }
    }

    // Calculate average ping, excluding timeouts
    final validPings = pings.where((ping) => ping < 5000.0).toList();
    if (validPings.isEmpty) {
      return 5000.0; // All pings failed
    }

    return validPings.reduce((a, b) => a + b) / validPings.length;
  }

  /// Test packet loss percentage
  Future<int> _testPacketLoss(String host) async {
    const int packetCount = 20;
    int successfulPackets = 0;

    for (int i = 0; i < packetCount; i++) {
      try {
        final socket = await Socket.connect(
          host,
          80,
          timeout: const Duration(seconds: 2),
        );
        socket.destroy();
        successfulPackets++;
      } catch (e) {
        // Packet lost
      }

      // Small delay between packets
      await Future.delayed(const Duration(milliseconds: 100));
    }

    final packetLoss = ((packetCount - successfulPackets) / packetCount * 100)
        .round();
    return packetLoss;
  }

  /// Measure download speed in Mbps
  Future<double> _measureDownloadSpeed() async {
    try {
      final stopwatch = Stopwatch()..start();

      final response = await _dio.get(
        _speedTestUrl,
        options: Options(
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      stopwatch.stop();

      if (response.data is List<int>) {
        final bytesDownloaded = response.data.length;
        final secondsElapsed = stopwatch.elapsedMicroseconds / 1000000.0;
        final bitsPerSecond = (bytesDownloaded * 8) / secondsElapsed;
        final mbps = bitsPerSecond / 1000000.0;

        return mbps;
      }

      return 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  /// Measure upload speed in Mbps
  Future<double> _measureUploadSpeed() async {
    try {
      // Create a 1MB test payload
      final testData = List<int>.generate(1048576, (i) => i % 256);

      final stopwatch = Stopwatch()..start();

      await _dio.post(
        'https://httpbin.org/post',
        data: testData,
        options: Options(sendTimeout: const Duration(seconds: 30)),
      );

      stopwatch.stop();

      final bytesUploaded = testData.length;
      final secondsElapsed = stopwatch.elapsedMicroseconds / 1000000.0;
      final bitsPerSecond = (bytesUploaded * 8) / secondsElapsed;
      final mbps = bitsPerSecond / 1000000.0;

      return mbps;
    } catch (e) {
      return 0.0;
    }
  }

  /// Analyze diagnostic results and generate recommendations
  void _analyzeResults({
    required double pingMs,
    required double downloadSpeedMbps,
    required double uploadSpeedMbps,
    required int packetLoss,
    required String connectionType,
    required List<String> issues,
    required List<String> recommendations,
  }) {
    // Analyze ping
    if (pingMs > 100) {
      issues.add('High latency (${pingMs.toStringAsFixed(1)}ms)');
      if (connectionType == 'Wi-Fi') {
        recommendations.add('Move closer to your Wi-Fi router');
        recommendations.add('Check for Wi-Fi interference from other devices');
      } else if (connectionType == 'Mobile Data') {
        recommendations.add('Try switching to Wi-Fi for better performance');
        recommendations.add('Check your mobile signal strength');
      }
    }

    // Analyze download speed
    if (downloadSpeedMbps < 5.0) {
      issues.add(
        'Slow download speed (${downloadSpeedMbps.toStringAsFixed(1)} Mbps)',
      );
      recommendations.add('Contact your ISP to check your plan speed');
      recommendations.add('Try restarting your router');
    }

    // Analyze upload speed
    if (uploadSpeedMbps < 1.0) {
      issues.add(
        'Slow upload speed (${uploadSpeedMbps.toStringAsFixed(1)} Mbps)',
      );
      recommendations.add('Upload speed may affect streaming quality');
    }

    // Analyze packet loss
    if (packetLoss > 5) {
      issues.add('High packet loss ($packetLoss%)');
      recommendations.add('Check your network cables and connections');
      recommendations.add('Try switching to a different network');
    }

    // Connection type specific recommendations
    if (connectionType == 'Wi-Fi') {
      if (pingMs > 50 || packetLoss > 2) {
        recommendations.add('Consider using a wired Ethernet connection');
      }
    } else if (connectionType == 'Mobile Data') {
      if (downloadSpeedMbps < 10.0) {
        recommendations.add('Check if you have good 4G/5G coverage');
        recommendations.add('Consider upgrading your mobile data plan');
      }
    }

    // General recommendations for IPTV
    if (downloadSpeedMbps < 10.0) {
      recommendations.add('Your connection may struggle with HD streams');
      recommendations.add('Consider using lower quality streams');
    }

    if (pingMs > 200) {
      recommendations.add('High latency may cause buffering issues');
      recommendations.add(
        'Try using a different DNS server (8.8.8.8 or 1.1.1.1)',
      );
    }

    // If no issues found, add positive feedback
    if (issues.isEmpty) {
      recommendations.add(
        'Your network connection looks good for IPTV streaming!',
      );
    }
  }

  /// Quick connectivity check
  Future<bool> isConnected() async {
    return await _checkBasicConnectivity();
  }

  /// Get current connection type
  Future<String> getConnectionType() async {
    return await _getConnectionType();
  }

  /// Quick ping test
  Future<double> quickPing() async {
    return await _measurePing(_pingHost);
  }
}
