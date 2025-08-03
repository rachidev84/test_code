import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkDiagnosticResult {
  final bool isConnected;
  final int pingLatency; // milliseconds
  final double downloadSpeed; // Mbps
  final double uploadSpeed; // Mbps
  final List<HlsSegmentResult> hlsResults;
  final List<DnsTestResult> dnsResults;
  final DateTime timestamp;
  final String? error;

  NetworkDiagnosticResult({
    required this.isConnected,
    required this.pingLatency,
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.hlsResults,
    required this.dnsResults,
    required this.timestamp,
    this.error,
  });
}

class HlsSegmentResult {
  final String url;
  final int responseTime; // milliseconds
  final int segmentSize; // bytes
  final bool isSuccessful;
  final String? error;

  HlsSegmentResult({
    required this.url,
    required this.responseTime,
    required this.segmentSize,
    required this.isSuccessful,
    this.error,
  });
}

class DnsTestResult {
  final String domain;
  final List<String> resolvedIps;
  final int resolutionTime; // milliseconds
  final bool isSuccessful;
  final String? error;

  DnsTestResult({
    required this.domain,
    required this.resolvedIps,
    required this.resolutionTime,
    required this.isSuccessful,
    this.error,
  });
}

class NetworkDiagnosticService {
  static const String _pingHost = '1.1.1.1';
  static const int _pingPort = 80;
  static const int _pingTimeout = 5000; // 5 seconds
  static const int _bandwidthTestSize = 1024 * 1024; // 1MB
  static const String _speedTestUrl = 'https://httpbin.org/bytes/';

  // Test domains for DNS resolution
  static const List<String> _testDomains = [
    'google.com',
    'cloudflare.com',
    'amazon.com',
    'netflix.com',
    'youtube.com',
  ];

  // HLS test segments (real public streams)
  static const List<String> _hlsTestUrls = [
    'https://demo.unified-streaming.com/k8s/features/stable/video/tears-of-steel/tears-of-steel.ism/.m3u8',
    'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8',
  ];

  final Dio _dio;
  final Connectivity _connectivity;

  NetworkDiagnosticService({Dio? dio, Connectivity? connectivity})
    : _dio = dio ?? Dio(),
      _connectivity = connectivity ?? Connectivity();

  /// Perform comprehensive network diagnostics
  Future<NetworkDiagnosticResult> performDiagnostics() async {
    final timestamp = DateTime.now();

    try {
      // Check basic connectivity
      final isConnected = await _checkConnectivity();

      if (!isConnected) {
        return NetworkDiagnosticResult(
          isConnected: false,
          pingLatency: -1,
          downloadSpeed: 0.0,
          uploadSpeed: 0.0,
          hlsResults: [],
          dnsResults: [],
          timestamp: timestamp,
          error: 'No internet connection detected',
        );
      }

      // Run all diagnostic tests in parallel
      final results = await Future.wait([
        _measurePing(),
        _measureDownloadSpeed(),
        _measureUploadSpeed(),
        _testHlsSegments(),
        _testDnsResolution(),
      ]);

      return NetworkDiagnosticResult(
        isConnected: true,
        pingLatency: results[0] as int,
        downloadSpeed: results[1] as double,
        uploadSpeed: results[2] as double,
        hlsResults: results[3] as List<HlsSegmentResult>,
        dnsResults: results[4] as List<DnsTestResult>,
        timestamp: timestamp,
      );
    } catch (e) {
      return NetworkDiagnosticResult(
        isConnected: false,
        pingLatency: -1,
        downloadSpeed: 0.0,
        uploadSpeed: 0.0,
        hlsResults: [],
        dnsResults: [],
        timestamp: timestamp,
        error: e.toString(),
      );
    }
  }

  /// Check basic internet connectivity
  Future<bool> _checkConnectivity() async {
    try {
      final connectivityResults = await _connectivity.checkConnectivity();
      if (connectivityResults.isEmpty ||
          connectivityResults.first == ConnectivityResult.none) {
        return false;
      }

      // Additional test with actual HTTP request
      final response = await http
          .get(
            Uri.parse('https://httpbin.org/status/200'),
            headers: {'User-Agent': 'IPTV-Player-Diagnostics'},
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Measure real ping latency to Cloudflare DNS
  Future<int> _measurePing() async {
    final stopwatch = Stopwatch();
    int totalLatency = 0;
    int successfulPings = 0;
    const int pingCount = 3;

    for (int i = 0; i < pingCount; i++) {
      try {
        stopwatch.start();

        final socket = await Socket.connect(
          _pingHost,
          _pingPort,
        ).timeout(Duration(milliseconds: _pingTimeout));

        stopwatch.stop();
        socket.destroy();

        totalLatency += stopwatch.elapsedMilliseconds;
        successfulPings++;
        stopwatch.reset();

        // Small delay between pings
        await Future.delayed(const Duration(milliseconds: 100));
      } catch (e) {
        // Ping failed, continue to next attempt
        continue;
      }
    }

    return successfulPings > 0 ? totalLatency ~/ successfulPings : -1;
  }

  /// Measure real download speed
  Future<double> _measureDownloadSpeed() async {
    try {
      final stopwatch = Stopwatch();
      int totalBytes = 0;
      const int testCount = 2;

      for (int i = 0; i < testCount; i++) {
        stopwatch.start();

        final response = await _dio
            .get(
              '$_speedTestUrl$_bandwidthTestSize',
              options: Options(
                responseType: ResponseType.bytes,
                headers: {'User-Agent': 'IPTV-Player-Diagnostics'},
              ),
            )
            .timeout(const Duration(seconds: 30));

        stopwatch.stop();

        if (response.data is Uint8List) {
          totalBytes += (response.data as Uint8List).length;
        }

        stopwatch.reset();
      }

      final double totalTimeSeconds = stopwatch.elapsedMilliseconds / 1000.0;
      final totalMbps = (totalBytes * 8) / (1024 * 1024 * totalTimeSeconds);

      return totalMbps.isFinite ? totalMbps : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  /// Measure real upload speed
  Future<double> _measureUploadSpeed() async {
    try {
      final stopwatch = Stopwatch();
      const int testSize = 512 * 1024; // 512KB
      const int testCount = 2;
      int totalBytes = 0;

      // Generate test data
      final testData = Uint8List.fromList(
        List.generate(testSize, (index) => Random().nextInt(256)),
      );

      for (int i = 0; i < testCount; i++) {
        stopwatch.start();

        final response = await _dio
            .post(
              'https://httpbin.org/post',
              data: testData,
              options: Options(
                headers: {
                  'Content-Type': 'application/octet-stream',
                  'User-Agent': 'IPTV-Player-Diagnostics',
                },
              ),
            )
            .timeout(const Duration(seconds: 30));

        stopwatch.stop();

        if (response.statusCode == 200) {
          totalBytes += testSize;
        }

        stopwatch.reset();
      }

      final double totalTimeSeconds = stopwatch.elapsedMilliseconds / 1000.0;
      final totalMbps = (totalBytes * 8) / (1024 * 1024 * totalTimeSeconds);

      return totalMbps.isFinite ? totalMbps : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  /// Test real HLS segment download and analysis
  Future<List<HlsSegmentResult>> _testHlsSegments() async {
    final List<HlsSegmentResult> results = [];

    for (final url in _hlsTestUrls) {
      try {
        final stopwatch = Stopwatch();
        stopwatch.start();

        // Download the M3U8 playlist
        final response = await _dio
            .get(
              url,
              options: Options(
                headers: {'User-Agent': 'IPTV-Player-Diagnostics'},
              ),
            )
            .timeout(const Duration(seconds: 15));

        stopwatch.stop();

        if (response.statusCode == 200 && response.data is String) {
          final playlist = response.data as String;
          final lines = playlist.split('\n');

          // Find segment URLs in the playlist
          final segmentUrls = <String>[];
          for (final line in lines) {
            if (line.trim().isNotEmpty && !line.startsWith('#')) {
              if (line.startsWith('http')) {
                segmentUrls.add(line);
              } else {
                // Relative URL, construct absolute URL
                final baseUrl = url.substring(0, url.lastIndexOf('/') + 1);
                segmentUrls.add('$baseUrl$line');
              }
            }
          }

          // Test first few segments
          int testedSegments = 0;
          int totalSegmentSize = 0;
          int totalResponseTime = 0;

          for (final segmentUrl in segmentUrls.take(3)) {
            try {
              final segmentStopwatch = Stopwatch();
              segmentStopwatch.start();

              final segmentResponse = await _dio
                  .get(
                    segmentUrl,
                    options: Options(
                      responseType: ResponseType.bytes,
                      headers: {'User-Agent': 'IPTV-Player-Diagnostics'},
                    ),
                  )
                  .timeout(const Duration(seconds: 10));

              segmentStopwatch.stop();

              if (segmentResponse.data is Uint8List) {
                totalSegmentSize += (segmentResponse.data as Uint8List).length;
                totalResponseTime += segmentStopwatch.elapsedMilliseconds;
                testedSegments++;
              }
            } catch (e) {
              // Individual segment failed, continue
            }
          }

          results.add(
            HlsSegmentResult(
              url: url,
              responseTime: testedSegments > 0
                  ? totalResponseTime ~/ testedSegments
                  : -1,
              segmentSize: testedSegments > 0
                  ? totalSegmentSize ~/ testedSegments
                  : 0,
              isSuccessful: testedSegments > 0,
            ),
          );
        } else {
          results.add(
            HlsSegmentResult(
              url: url,
              responseTime: -1,
              segmentSize: 0,
              isSuccessful: false,
              error: 'Failed to download playlist',
            ),
          );
        }
      } catch (e) {
        results.add(
          HlsSegmentResult(
            url: url,
            responseTime: -1,
            segmentSize: 0,
            isSuccessful: false,
            error: e.toString(),
          ),
        );
      }
    }

    return results;
  }

  /// Test real DNS resolution for various domains
  Future<List<DnsTestResult>> _testDnsResolution() async {
    final List<DnsTestResult> results = [];

    for (final domain in _testDomains) {
      try {
        final stopwatch = Stopwatch();
        stopwatch.start();

        final addresses = await InternetAddress.lookup(
          domain,
        ).timeout(const Duration(seconds: 10));

        stopwatch.stop();

        results.add(
          DnsTestResult(
            domain: domain,
            resolvedIps: addresses.map((addr) => addr.address).toList(),
            resolutionTime: stopwatch.elapsedMilliseconds,
            isSuccessful: addresses.isNotEmpty,
          ),
        );
      } catch (e) {
        results.add(
          DnsTestResult(
            domain: domain,
            resolvedIps: [],
            resolutionTime: -1,
            isSuccessful: false,
            error: e.toString(),
          ),
        );
      }
    }

    return results;
  }

  /// Quick connectivity check
  Future<bool> isConnected() async {
    return await _checkConnectivity();
  }

  /// Get current network type
  Future<String> getNetworkType() async {
    try {
      final connectivityResults = await _connectivity.checkConnectivity();
      if (connectivityResults.isEmpty) {
        return 'None';
      }

      final connectivityResult = connectivityResults.first;
      switch (connectivityResult) {
        case ConnectivityResult.wifi:
          return 'WiFi';
        case ConnectivityResult.mobile:
          return 'Mobile';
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
}
