import 'package:equatable/equatable.dart';

enum RecordingStatus {
  scheduled, // Scheduled but not started
  recording, // Currently recording
  completed, // Recording finished successfully
  failed, // Recording failed
  paused, // Recording paused
  cancelled, // Recording cancelled
}

class Recording extends Equatable {
  final String id;
  final String channelId;
  final String channelName;
  final String programTitle;
  final DateTime startTime;
  final DateTime endTime;
  final Duration actualDuration;
  final String filePath;
  final int fileSizeBytes;
  final RecordingStatus status;
  final bool uploadToCloud;
  final String? cloudUrl;
  final Map<String, dynamic> metadata;

  const Recording({
    required this.id,
    required this.channelId,
    required this.channelName,
    required this.programTitle,
    required this.startTime,
    required this.endTime,
    required this.actualDuration,
    required this.filePath,
    required this.fileSizeBytes,
    required this.status,
    this.uploadToCloud = false,
    this.cloudUrl,
    this.metadata = const {},
  });

  /// Creates a Recording from a Map (useful for JSON deserialization)
  factory Recording.fromMap(Map<String, dynamic> map) {
    return Recording(
      id: map['id'] as String,
      channelId: map['channelId'] as String,
      channelName: map['channelName'] as String,
      programTitle: map['programTitle'] as String,
      startTime: DateTime.parse(map['startTime'] as String),
      endTime: DateTime.parse(map['endTime'] as String),
      actualDuration: Duration(milliseconds: map['actualDuration'] as int),
      filePath: map['filePath'] as String,
      fileSizeBytes: map['fileSizeBytes'] as int,
      status: RecordingStatus.values.firstWhere(
        (e) => e.toString() == 'RecordingStatus.${map['status']}',
        orElse: () => RecordingStatus.scheduled,
      ),
      uploadToCloud: map['uploadToCloud'] as bool? ?? false,
      cloudUrl: map['cloudUrl'] as String?,
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
    );
  }

  /// Converts Recording to a Map (useful for JSON serialization)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'channelId': channelId,
      'channelName': channelName,
      'programTitle': programTitle,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'actualDuration': actualDuration.inMilliseconds,
      'filePath': filePath,
      'fileSizeBytes': fileSizeBytes,
      'status': status.toString().split('.').last,
      'uploadToCloud': uploadToCloud,
      'cloudUrl': cloudUrl,
      'metadata': metadata,
    };
  }

  /// Creates a copy of this Recording with the given fields replaced
  Recording copyWith({
    String? id,
    String? channelId,
    String? channelName,
    String? programTitle,
    DateTime? startTime,
    DateTime? endTime,
    Duration? actualDuration,
    String? filePath,
    int? fileSizeBytes,
    RecordingStatus? status,
    bool? uploadToCloud,
    String? cloudUrl,
    Map<String, dynamic>? metadata,
  }) {
    return Recording(
      id: id ?? this.id,
      channelId: channelId ?? this.channelId,
      channelName: channelName ?? this.channelName,
      programTitle: programTitle ?? this.programTitle,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      actualDuration: actualDuration ?? this.actualDuration,
      filePath: filePath ?? this.filePath,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      status: status ?? this.status,
      uploadToCloud: uploadToCloud ?? this.uploadToCloud,
      cloudUrl: cloudUrl ?? this.cloudUrl,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Gets the scheduled duration
  Duration get scheduledDuration => endTime.difference(startTime);

  /// Gets the formatted file size
  String get formattedFileSize {
    if (fileSizeBytes < 1024) {
      return '$fileSizeBytes B';
    } else if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    } else if (fileSizeBytes < 1024 * 1024 * 1024) {
      return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(fileSizeBytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  /// Gets the formatted scheduled duration
  String get formattedScheduledDuration {
    final hours = scheduledDuration.inHours;
    final minutes = scheduledDuration.inMinutes % 60;

    if (hours > 0) {
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    } else {
      return '${minutes}m';
    }
  }

  /// Gets the formatted actual duration
  String get formattedActualDuration {
    final hours = actualDuration.inHours;
    final minutes = actualDuration.inMinutes % 60;

    if (hours > 0) {
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    } else {
      return '${minutes}m';
    }
  }

  /// Checks if the recording is currently in progress
  bool get isRecording => status == RecordingStatus.recording;

  /// Checks if the recording is scheduled
  bool get isScheduled => status == RecordingStatus.scheduled;

  /// Checks if the recording is completed
  bool get isCompleted => status == RecordingStatus.completed;

  /// Checks if the recording failed
  bool get isFailed => status == RecordingStatus.failed;

  /// Checks if the recording is paused
  bool get isPaused => status == RecordingStatus.paused;

  /// Checks if the recording is cancelled
  bool get isCancelled => status == RecordingStatus.cancelled;

  /// Checks if the recording has started
  bool get hasStarted => status != RecordingStatus.scheduled;

  /// Checks if the recording has finished (completed, failed, or cancelled)
  bool get hasFinished =>
      status == RecordingStatus.completed ||
      status == RecordingStatus.failed ||
      status == RecordingStatus.cancelled;

  /// Checks if the recording file exists
  bool get hasFile => filePath.isNotEmpty && fileSizeBytes > 0;

  /// Checks if the recording is uploaded to cloud
  bool get isUploadedToCloud =>
      uploadToCloud && cloudUrl != null && cloudUrl!.isNotEmpty;

  /// Gets the time until recording starts
  Duration? get timeUntilStart {
    if (hasStarted) return null;

    final now = DateTime.now();
    if (now.isAfter(startTime)) return Duration.zero;

    return startTime.difference(now);
  }

  /// Gets the time until recording ends
  Duration? get timeUntilEnd {
    if (hasFinished) return null;

    final now = DateTime.now();
    if (now.isAfter(endTime)) return Duration.zero;

    return endTime.difference(now);
  }

  /// Gets the formatted time until start
  String? get formattedTimeUntilStart {
    final duration = timeUntilStart;
    if (duration == null) return null;

    if (duration.inDays > 0) {
      return '${duration.inDays}d ${duration.inHours % 24}h';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m';
    } else {
      return 'Now';
    }
  }

  /// Gets the formatted time until end
  String? get formattedTimeUntilEnd {
    final duration = timeUntilEnd;
    if (duration == null) return null;

    if (duration.inDays > 0) {
      return '${duration.inDays}d ${duration.inHours % 24}h';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m';
    } else {
      return 'Now';
    }
  }

  /// Gets the progress percentage if currently recording
  double? get progressPercentage {
    if (!isRecording) return null;

    final now = DateTime.now();
    final totalDuration = endTime.difference(startTime).inMilliseconds;
    final elapsed = now.difference(startTime).inMilliseconds;

    return (elapsed / totalDuration).clamp(0.0, 1.0);
  }

  /// Gets the status description
  String get statusDescription {
    switch (status) {
      case RecordingStatus.scheduled:
        return 'Scheduled';
      case RecordingStatus.recording:
        return 'Recording';
      case RecordingStatus.completed:
        return 'Completed';
      case RecordingStatus.failed:
        return 'Failed';
      case RecordingStatus.paused:
        return 'Paused';
      case RecordingStatus.cancelled:
        return 'Cancelled';
    }
  }

  /// Gets the status color (for UI)
  String get statusColor {
    switch (status) {
      case RecordingStatus.scheduled:
        return '#FF9800'; // Orange
      case RecordingStatus.recording:
        return '#F44336'; // Red
      case RecordingStatus.completed:
        return '#4CAF50'; // Green
      case RecordingStatus.failed:
        return '#F44336'; // Red
      case RecordingStatus.paused:
        return '#FF9800'; // Orange
      case RecordingStatus.cancelled:
        return '#9E9E9E'; // Grey
    }
  }

  /// Gets a metadata value
  dynamic getMetadata(String key) {
    return metadata[key];
  }

  /// Sets a metadata value
  Recording withMetadata(String key, dynamic value) {
    final newMetadata = Map<String, dynamic>.from(metadata);
    newMetadata[key] = value;
    return copyWith(metadata: newMetadata);
  }

  /// Removes a metadata value
  Recording withoutMetadata(String key) {
    final newMetadata = Map<String, dynamic>.from(metadata);
    newMetadata.remove(key);
    return copyWith(metadata: newMetadata);
  }

  /// Creates a recording for a program
  factory Recording.forProgram({
    required String programId,
    required String programTitle,
    required String channelId,
    required String channelName,
    required DateTime startTime,
    required DateTime endTime,
    String? filePath,
    bool uploadToCloud = false,
  }) {
    return Recording(
      id: 'recording_${programId}_${startTime.millisecondsSinceEpoch}',
      channelId: channelId,
      channelName: channelName,
      programTitle: programTitle,
      startTime: startTime,
      endTime: endTime,
      actualDuration: Duration.zero,
      filePath: filePath ?? '',
      fileSizeBytes: 0,
      status: RecordingStatus.scheduled,
      uploadToCloud: uploadToCloud,
      metadata: {
        'programId': programId,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
      },
    );
  }

  /// Creates a manual recording
  factory Recording.manual({
    required String channelId,
    required String channelName,
    required DateTime startTime,
    required Duration duration,
    String? filePath,
    bool uploadToCloud = false,
  }) {
    final endTime = startTime.add(duration);
    return Recording(
      id: 'manual_${startTime.millisecondsSinceEpoch}',
      channelId: channelId,
      channelName: channelName,
      programTitle: 'Manual Recording',
      startTime: startTime,
      endTime: endTime,
      actualDuration: Duration.zero,
      filePath: filePath ?? '',
      fileSizeBytes: 0,
      status: RecordingStatus.scheduled,
      uploadToCloud: uploadToCloud,
      metadata: {'type': 'manual', 'duration': duration.inMilliseconds},
    );
  }

  /// Starts the recording
  Recording startRecording() {
    return copyWith(
      status: RecordingStatus.recording,
      actualDuration: Duration.zero,
    );
  }

  /// Pauses the recording
  Recording pauseRecording() {
    return copyWith(status: RecordingStatus.paused);
  }

  /// Resumes the recording
  Recording resumeRecording() {
    return copyWith(status: RecordingStatus.recording);
  }

  /// Completes the recording
  Recording completeRecording({
    required Duration actualDuration,
    required String filePath,
    required int fileSizeBytes,
  }) {
    return copyWith(
      status: RecordingStatus.completed,
      actualDuration: actualDuration,
      filePath: filePath,
      fileSizeBytes: fileSizeBytes,
    );
  }

  /// Fails the recording
  Recording failRecording({String? errorMessage}) {
    return copyWith(
      status: RecordingStatus.failed,
      metadata: {
        ...metadata,
        'error': errorMessage ?? 'Unknown error',
        'failedAt': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Cancels the recording
  Recording cancelRecording({String? reason}) {
    return copyWith(
      status: RecordingStatus.cancelled,
      metadata: {
        ...metadata,
        'cancelledReason': reason ?? 'User cancelled',
        'cancelledAt': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Updates the cloud URL
  Recording withCloudUrl(String cloudUrl) {
    return copyWith(cloudUrl: cloudUrl);
  }

  @override
  List<Object?> get props => [
    id,
    channelId,
    channelName,
    programTitle,
    startTime,
    endTime,
    actualDuration,
    filePath,
    fileSizeBytes,
    status,
    uploadToCloud,
    cloudUrl,
    metadata,
  ];

  @override
  String toString() {
    return 'Recording(id: $id, title: $programTitle, channel: $channelName, status: $status)';
  }
}
