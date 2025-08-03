import 'dart:async';
import 'dart:developer' as developer;

class PerformanceMonitorService {
  static final PerformanceMonitorService _instance =
      PerformanceMonitorService._internal();
  factory PerformanceMonitorService() => _instance;
  PerformanceMonitorService._internal();

  final List<PerformanceEvent> _events = [];
  final StreamController<PerformanceEvent> _eventController =
      StreamController<PerformanceEvent>.broadcast();
  
  // Performance tracking
  final Map<String, Stopwatch> _activeTimers = {};
  final Map<String, List<int>> _performanceMetrics = {};
  
  // Memory tracking
  int _lastMemoryUsage = 0;
  DateTime _lastMemoryCheck = DateTime.now();

  Stream<PerformanceEvent> get eventStream => _eventController.stream;

  void recordEvent(PerformanceEvent event) {
    _events.add(event);
    _eventController.add(event);

    if (_events.length > 1000) {
      _events.removeRange(0, _events.length - 1000);
    }
  }

  void recordStreamStart(String channelId, String channelName) {
    recordEvent(
      PerformanceEvent(
        type: EventType.streamStart,
        channelId: channelId,
        channelName: channelName,
        timestamp: DateTime.now(),
      ),
    );
  }

  void recordStreamStop(String channelId, String channelName, int durationMs) {
    recordEvent(
      PerformanceEvent(
        type: EventType.streamStop,
        channelId: channelId,
        channelName: channelName,
        timestamp: DateTime.now(),
        duration: durationMs,
      ),
    );
  }

  void recordBuffering(String channelId, String channelName, int durationMs) {
    recordEvent(
      PerformanceEvent(
        type: EventType.buffering,
        channelId: channelId,
        channelName: channelName,
        timestamp: DateTime.now(),
        duration: durationMs,
      ),
    );
  }

  void recordError(String channelId, String channelName, String errorMessage) {
    recordEvent(
      PerformanceEvent(
        type: EventType.error,
        channelId: channelId,
        channelName: channelName,
        timestamp: DateTime.now(),
        errorMessage: errorMessage,
      ),
    );
  }

  /// Start performance timing for a specific operation
  void startTimer(String operationName) {
    _activeTimers[operationName] = Stopwatch()..start();
    developer.log('Timer started: $operationName', name: 'PerformanceMonitor');
  }

  /// Stop performance timing and record the duration
  void stopTimer(String operationName) {
    final timer = _activeTimers[operationName];
    if (timer != null) {
      timer.stop();
      final duration = timer.elapsedMilliseconds;
      
      // Store metric for analysis
      _performanceMetrics.putIfAbsent(operationName, () => []).add(duration);
      
      // Keep only last 100 measurements
      final metrics = _performanceMetrics[operationName]!;
      if (metrics.length > 100) {
        metrics.removeRange(0, metrics.length - 100);
      }
      
      recordEvent(
        PerformanceEvent(
          type: EventType.performance,
          timestamp: DateTime.now(),
          duration: duration,
          errorMessage: operationName,
        ),
      );
      
      _activeTimers.remove(operationName);
      developer.log('Timer stopped: $operationName - ${duration}ms', name: 'PerformanceMonitor');
    }
  }

  /// Get performance statistics for an operation
  PerformanceStats getPerformanceStats(String operationName) {
    final metrics = _performanceMetrics[operationName];
    if (metrics == null || metrics.isEmpty) {
      return PerformanceStats(
        operationName: operationName,
        averageTime: 0,
        minTime: 0,
        maxTime: 0,
        totalCalls: 0,
      );
    }

    final sorted = List<int>.from(metrics)..sort();
    final average = metrics.reduce((a, b) => a + b) / metrics.length;
    
    return PerformanceStats(
      operationName: operationName,
      averageTime: average.round(),
      minTime: sorted.first,
      maxTime: sorted.last,
      totalCalls: metrics.length,
    );
  }

  /// Get all performance statistics
  List<PerformanceStats> getAllPerformanceStats() {
    return _performanceMetrics.keys
        .map(getPerformanceStats)
        .toList()
      ..sort((a, b) => b.averageTime.compareTo(a.averageTime));
  }

  /// Check memory usage
  void checkMemoryUsage() {
    final now = DateTime.now();
    if (now.difference(_lastMemoryCheck).inMinutes >= 5) {
      // In a real app, you would use platform-specific memory checking
      // For now, we'll simulate memory tracking
      _lastMemoryUsage = _events.length * 100; // Rough estimate
      _lastMemoryCheck = now;
      
      recordEvent(
        PerformanceEvent(
          type: EventType.memoryUsage,
          timestamp: now,
          duration: _lastMemoryUsage,
        ),
      );
    }
  }

  /// Get memory usage information
  MemoryInfo getMemoryInfo() {
    return MemoryInfo(
      estimatedUsage: _lastMemoryUsage,
      eventCount: _events.length,
      lastCheck: _lastMemoryCheck,
    );
  }

  /// Optimize performance by cleaning old data
  void optimize() {
    // Remove old events if we have too many
    if (_events.length > 500) {
      final cutoff = DateTime.now().subtract(const Duration(hours: 24));
      _events.removeWhere((event) => event.timestamp.isBefore(cutoff));
    }
    
    // Clean up old performance metrics
    _performanceMetrics.forEach((key, metrics) {
      if (metrics.length > 50) {
        metrics.removeRange(0, metrics.length - 50);
      }
    });
    
    developer.log('Performance optimization completed', name: 'PerformanceMonitor');
  }

  List<PerformanceEvent> getEvents({int? limit}) {
    if (limit != null) {
      return _events.take(limit).toList();
    }
    return List.from(_events);
  }

  List<PerformanceEvent> getEventsByType(EventType type) {
    return _events.where((event) => event.type == type).toList();
  }

  List<PerformanceEvent> getEventsForChannel(String channelId) {
    return _events.where((event) => event.channelId == channelId).toList();
  }

  void clearEvents() {
    _events.clear();
    _performanceMetrics.clear();
    _activeTimers.clear();
  }

  void dispose() {
    _eventController.close();
    clearEvents();
  }
}

class PerformanceEvent {
  final EventType type;
  final String? channelId;
  final String? channelName;
  final DateTime timestamp;
  final int? duration;
  final double? networkSpeed;
  final int? pingMs;
  final String? errorMessage;

  PerformanceEvent({
    required this.type,
    this.channelId,
    this.channelName,
    required this.timestamp,
    this.duration,
    this.networkSpeed,
    this.pingMs,
    this.errorMessage,
  });
}

class PerformanceStats {
  final String operationName;
  final int averageTime;
  final int minTime;
  final int maxTime;
  final int totalCalls;

  PerformanceStats({
    required this.operationName,
    required this.averageTime,
    required this.minTime,
    required this.maxTime,
    required this.totalCalls,
  });

  @override
  String toString() {
    return '$operationName: avg=${averageTime}ms, min=${minTime}ms, max=${maxTime}ms, calls=$totalCalls';
  }
}

class MemoryInfo {
  final int estimatedUsage;
  final int eventCount;
  final DateTime lastCheck;

  MemoryInfo({
    required this.estimatedUsage,
    required this.eventCount,
    required this.lastCheck,
  });
}

enum EventType {
  streamStart,
  streamStop,
  buffering,
  error,
  qualityChange,
  networkChange,
  channelSwitch,
  performance,
  memoryUsage,
}
