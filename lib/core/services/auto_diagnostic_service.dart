import 'dart:async';
import 'dart:collection';
import 'network_diagnostic_service.dart';

enum DiagnosticTrigger {
  startup,
  networkIssue,
  buffering,
  bufferingEvents,
  streamFailure,
  channelSwitchFailure,
  periodicCheck,
  manualRequest,
  manual,
}

enum IssueSeverity { low, medium, high, critical }

class DiagnosticIssue {
  final String title;
  final String description;
  final IssueSeverity severity;
  final List<String> solutions;
  final Map<String, dynamic> metadata;

  DiagnosticIssue({
    required this.title,
    required this.description,
    required this.severity,
    required this.solutions,
    this.metadata = const {},
  });
}

class DiagnosticRecommendation {
  final String title;
  final String description;
  final List<String> steps;
  final bool requiresUserAction;
  final String? estimatedTime;

  DiagnosticRecommendation({
    required this.title,
    required this.description,
    required this.steps,
    this.requiresUserAction = false,
    this.estimatedTime,
  });
}

class AutoDiagnosticResult {
  final DateTime timestamp;
  final DiagnosticTrigger trigger;
  final NetworkDiagnosticResult networkResult;
  final List<DiagnosticIssue> issues;
  final List<DiagnosticRecommendation> recommendations;
  final bool isAutomatic;
  final String? summary;

  AutoDiagnosticResult({
    required this.timestamp,
    required this.trigger,
    required this.networkResult,
    required this.issues,
    required this.recommendations,
    required this.isAutomatic,
    this.summary,
  });
}

class AutoDiagnosticService {
  final NetworkDiagnosticService _networkService;
  // TODO: Replace with Isar-based performance monitoring
  // final PerformanceMonitorService _performanceService;

  // Configuration
  static const int _maxBufferingEvents = 3;
  static const Duration _bufferingTimeWindow = Duration(minutes: 5);
  static const Duration _periodicCheckInterval = Duration(hours: 2);
  static const int _maxChannelSwitchFailures = 2;

  final Queue<DateTime> _bufferingEvents = Queue<DateTime>();
  final Queue<DateTime> _streamFailures = Queue<DateTime>();
  final Queue<DateTime> _channelSwitchFailures = Queue<DateTime>();

  Timer? _periodicTimer;
  DateTime? _lastDiagnostic;
  bool _isDiagnosticRunning = false;

  // Callbacks for UI updates
  Function(String)? onProgressUpdate;
  Function(AutoDiagnosticResult)? onDiagnosticComplete;
  Function(String)? onError;

  AutoDiagnosticService({
    required NetworkDiagnosticService networkService,
    // required PerformanceMonitorService performanceService,
  }) : _networkService = networkService {
    _startPeriodicMonitoring();
  }

  /// Start periodic monitoring for automatic diagnostics
  void _startPeriodicMonitoring() {
    _periodicTimer = Timer.periodic(_periodicCheckInterval, (timer) {
      if (!_isDiagnosticRunning && _shouldRunPeriodicDiagnostic()) {
        _runDiagnostic(DiagnosticTrigger.periodicCheck);
      }
    });
  }

  /// Check if periodic diagnostic should run
  bool _shouldRunPeriodicDiagnostic() {
    if (_lastDiagnostic == null) return true;
    return DateTime.now().difference(_lastDiagnostic!) > _periodicCheckInterval;
  }

  /// Record buffering event and check if diagnostic should trigger
  void recordBufferingEvent() {
    final now = DateTime.now();
    _bufferingEvents.add(now);

    // Remove old events outside the time window
    while (_bufferingEvents.isNotEmpty &&
        now.difference(_bufferingEvents.first) > _bufferingTimeWindow) {
      _bufferingEvents.removeFirst();
    }

    // Check if diagnostic should trigger
    if (_bufferingEvents.length >= _maxBufferingEvents &&
        !_isDiagnosticRunning) {
      _runDiagnostic(DiagnosticTrigger.bufferingEvents);
    }
  }

  /// Record stream failure and check if diagnostic should trigger
  void recordStreamFailure() {
    final now = DateTime.now();
    _streamFailures.add(now);

    // Remove old events (keep last 10 minutes)
    while (_streamFailures.isNotEmpty &&
        now.difference(_streamFailures.first) > const Duration(minutes: 10)) {
      _streamFailures.removeFirst();
    }

    // Check if diagnostic should trigger
    if (_streamFailures.length >= 2 && !_isDiagnosticRunning) {
      _runDiagnostic(DiagnosticTrigger.streamFailure);
    }
  }

  /// Record channel switch failure and check if diagnostic should trigger
  void recordChannelSwitchFailure() {
    final now = DateTime.now();
    _channelSwitchFailures.add(now);

    // Remove old events (keep last 5 minutes)
    while (_channelSwitchFailures.isNotEmpty &&
        now.difference(_channelSwitchFailures.first) >
            const Duration(minutes: 5)) {
      _channelSwitchFailures.removeFirst();
    }

    // Check if diagnostic should trigger
    if (_channelSwitchFailures.length >= _maxChannelSwitchFailures &&
        !_isDiagnosticRunning) {
      _runDiagnostic(DiagnosticTrigger.channelSwitchFailure);
    }
  }

  /// Manually trigger diagnostic
  Future<AutoDiagnosticResult> runManualDiagnostic() async {
    return await _runDiagnostic(DiagnosticTrigger.manualRequest);
  }

  /// Run diagnostic with specified trigger
  Future<AutoDiagnosticResult> _runDiagnostic(DiagnosticTrigger trigger) async {
    if (_isDiagnosticRunning) {
      throw Exception('Diagnostic already in progress');
    }

    _isDiagnosticRunning = true;
    _lastDiagnostic = DateTime.now();

    try {
      onProgressUpdate?.call('Starting network diagnostics...');

      // Run network diagnostics
      final networkResult = await _networkService.performDiagnostics();

      onProgressUpdate?.call('Analyzing results...');

      // Analyze issues and generate recommendations
      final issues = _analyzeIssues(networkResult, trigger);
      final recommendations = _generateRecommendations(issues, networkResult);

      onProgressUpdate?.call('Generating summary...');

      // Create result
      final result = AutoDiagnosticResult(
        timestamp: DateTime.now(),
        trigger: trigger,
        networkResult: networkResult,
        issues: issues,
        recommendations: recommendations,
        isAutomatic: trigger != DiagnosticTrigger.manualRequest,
        summary: _generateSummary(issues, networkResult),
      );

      onProgressUpdate?.call('Diagnostic complete');
      onDiagnosticComplete?.call(result);

      return result;
    } catch (e) {
      onError?.call('Diagnostic failed: ${e.toString()}');
      rethrow;
    } finally {
      _isDiagnosticRunning = false;
    }
  }

  /// Analyze network diagnostic results and identify issues
  List<DiagnosticIssue> _analyzeIssues(
    NetworkDiagnosticResult networkResult,
    DiagnosticTrigger trigger,
  ) {
    final issues = <DiagnosticIssue>[];

    // Check connectivity
    if (!networkResult.isConnected) {
      issues.add(
        DiagnosticIssue(
          title: 'No Internet Connection',
          description: 'Device is not connected to the internet',
          severity: IssueSeverity.critical,
          solutions: [
            'Check your Wi-Fi or mobile data connection',
            'Restart your router/modem',
            'Contact your internet service provider',
          ],
          metadata: {'type': 'connectivity'},
        ),
      );
      return issues; // No point checking other issues if no connection
    }

    // Check ping latency
    if (networkResult.pingLatency > 100) {
      issues.add(
        DiagnosticIssue(
          title: 'High Network Latency',
          description:
              'Network response time is ${networkResult.pingLatency}ms (recommended: <100ms)',
          severity: networkResult.pingLatency > 200
              ? IssueSeverity.high
              : IssueSeverity.medium,
          solutions: [
            'Try connecting to a different network',
            'Move closer to your Wi-Fi router',
            'Check for network congestion',
            'Consider using a wired connection',
          ],
          metadata: {
            'type': 'latency',
            'value': networkResult.pingLatency,
            'threshold': 100,
          },
        ),
      );
    }

    // Check download speed
    if (networkResult.downloadSpeed < 5.0) {
      issues.add(
        DiagnosticIssue(
          title: 'Slow Download Speed',
          description:
              'Download speed is ${networkResult.downloadSpeed.toStringAsFixed(1)} Mbps (recommended: >5 Mbps)',
          severity: networkResult.downloadSpeed < 2.0
              ? IssueSeverity.high
              : IssueSeverity.medium,
          solutions: [
            'Upgrade your internet plan',
            'Check for background downloads',
            'Try connecting to a different network',
            'Contact your ISP about speed issues',
          ],
          metadata: {
            'type': 'download_speed',
            'value': networkResult.downloadSpeed,
            'threshold': 5.0,
          },
        ),
      );
    }

    // Check upload speed
    if (networkResult.uploadSpeed < 1.0) {
      issues.add(
        DiagnosticIssue(
          title: 'Slow Upload Speed',
          description:
              'Upload speed is ${networkResult.uploadSpeed.toStringAsFixed(1)} Mbps (recommended: >1 Mbps)',
          severity: IssueSeverity.medium,
          solutions: [
            'Check your internet plan upload limits',
            'Close background applications',
            'Try connecting to a different network',
          ],
          metadata: {
            'type': 'upload_speed',
            'value': networkResult.uploadSpeed,
            'threshold': 1.0,
          },
        ),
      );
    }

    // Check HLS segment performance
    final failedHlsTests = networkResult.hlsResults
        .where((r) => !r.isSuccessful)
        .length;
    if (failedHlsTests > 0) {
      issues.add(
        DiagnosticIssue(
          title: 'Streaming Service Issues',
          description:
              '$failedHlsTests out of ${networkResult.hlsResults.length} streaming tests failed',
          severity: failedHlsTests == networkResult.hlsResults.length
              ? IssueSeverity.high
              : IssueSeverity.medium,
          solutions: [
            'Try a different streaming service',
            'Check if the service is experiencing issues',
            'Contact your IPTV provider',
            'Try again in a few minutes',
          ],
          metadata: {
            'type': 'hls_failure',
            'failed_tests': failedHlsTests,
            'total_tests': networkResult.hlsResults.length,
          },
        ),
      );
    }

    // Check DNS resolution
    final failedDnsTests = networkResult.dnsResults
        .where((r) => !r.isSuccessful)
        .length;
    if (failedDnsTests > 0) {
      issues.add(
        DiagnosticIssue(
          title: 'DNS Resolution Issues',
          description:
              '$failedDnsTests out of ${networkResult.dnsResults.length} DNS tests failed',
          severity: IssueSeverity.medium,
          solutions: [
            'Try changing your DNS servers to 1.1.1.1 or 8.8.8.8',
            'Restart your router',
            'Contact your ISP',
          ],
          metadata: {
            'type': 'dns_failure',
            'failed_tests': failedDnsTests,
            'total_tests': networkResult.dnsResults.length,
          },
        ),
      );
    }

    // Add trigger-specific issues
    if (trigger == DiagnosticTrigger.bufferingEvents) {
      issues.add(
        DiagnosticIssue(
          title: 'Frequent Buffering Detected',
          description:
              'Multiple buffering events detected within a short time period',
          severity: IssueSeverity.medium,
          solutions: [
            'Check your internet speed',
            'Try reducing video quality',
            'Close other applications using internet',
            'Restart the app',
          ],
          metadata: {
            'type': 'buffering',
            'event_count': _bufferingEvents.length,
          },
        ),
      );
    }

    return issues;
  }

  /// Generate actionable recommendations based on issues
  List<DiagnosticRecommendation> _generateRecommendations(
    List<DiagnosticIssue> issues,
    NetworkDiagnosticResult networkResult,
  ) {
    final recommendations = <DiagnosticRecommendation>[];

    if (issues.isEmpty) {
      recommendations.add(
        DiagnosticRecommendation(
          title: 'Network Performance is Good',
          description:
              'Your network connection appears to be working well for IPTV streaming',
          steps: [
            'Continue using the app normally',
            'Monitor for any performance changes',
            'Contact support if issues persist',
          ],
          requiresUserAction: false,
        ),
      );
      return recommendations;
    }

    // Sort issues by severity
    final sortedIssues = List<DiagnosticIssue>.from(issues)
      ..sort((a, b) => b.severity.index.compareTo(a.severity.index));

    // Generate recommendations for each issue
    for (final issue in sortedIssues) {
      recommendations.add(
        DiagnosticRecommendation(
          title: 'Fix: ${issue.title}',
          description: issue.description,
          steps: issue.solutions,
          requiresUserAction: true,
          estimatedTime: _estimateFixTime(issue.severity),
        ),
      );
    }

    // Add general recommendations
    if (networkResult.downloadSpeed < 10.0) {
      recommendations.add(
        DiagnosticRecommendation(
          title: 'Optimize for Better Performance',
          description:
              'Consider these steps to improve your streaming experience',
          steps: [
            'Use a wired connection if possible',
            'Position your device closer to the router',
            'Close unnecessary background applications',
            'Consider upgrading your internet plan',
          ],
          requiresUserAction: true,
          estimatedTime: '5-10 minutes',
        ),
      );
    }

    return recommendations;
  }

  /// Estimate time to fix an issue based on severity
  String? _estimateFixTime(IssueSeverity severity) {
    switch (severity) {
      case IssueSeverity.low:
        return '2-5 minutes';
      case IssueSeverity.medium:
        return '5-15 minutes';
      case IssueSeverity.high:
        return '15-30 minutes';
      case IssueSeverity.critical:
        return '30+ minutes';
    }
  }

  /// Generate a summary of the diagnostic results
  String _generateSummary(
    List<DiagnosticIssue> issues,
    NetworkDiagnosticResult networkResult,
  ) {
    if (issues.isEmpty) {
      return 'Your network connection is working well for IPTV streaming. No issues detected.';
    }

    final criticalIssues = issues
        .where((i) => i.severity == IssueSeverity.critical)
        .length;
    final highIssues = issues
        .where((i) => i.severity == IssueSeverity.high)
        .length;
    final mediumIssues = issues
        .where((i) => i.severity == IssueSeverity.medium)
        .length;

    if (criticalIssues > 0) {
      return 'Critical network issues detected. Immediate action required to restore streaming functionality.';
    } else if (highIssues > 0) {
      return 'Significant network issues found. Recommended to address these for optimal streaming experience.';
    } else if (mediumIssues > 0) {
      return 'Some network issues detected. Consider addressing these for better performance.';
    } else {
      return 'Minor network issues detected. Streaming should work but may experience occasional problems.';
    }
  }

  /// Get current diagnostic status
  bool get isDiagnosticRunning => _isDiagnosticRunning;

  /// Get last diagnostic timestamp
  DateTime? get lastDiagnostic => _lastDiagnostic;

  /// Get buffering event count
  int get bufferingEventCount => _bufferingEvents.length;

  /// Get stream failure count
  int get streamFailureCount => _streamFailures.length;

  /// Get channel switch failure count
  int get channelSwitchFailureCount => _channelSwitchFailures.length;

  /// Dispose resources
  void dispose() {
    _periodicTimer?.cancel();
    _bufferingEvents.clear();
    _streamFailures.clear();
    _channelSwitchFailures.clear();
  }
}
