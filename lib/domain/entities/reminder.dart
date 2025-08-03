import 'package:equatable/equatable.dart';

enum ReminderType {
  program, // EPG program
  manual, // User-defined
  favorite, // Favorite team/show
  recording, // Recording reminder
}

enum ReminderAction { notificationOnly, autoSwitch, recordProgram }

class Reminder extends Equatable {
  final String id;
  final String title;
  final String? channelId;
  final String? channelName;
  final DateTime scheduledTime;
  final ReminderType type;
  final ReminderAction action;
  final int minutesBefore;
  final Map<String, dynamic> metadata;
  final bool isActive;

  const Reminder({
    required this.id,
    required this.title,
    this.channelId,
    this.channelName,
    required this.scheduledTime,
    required this.type,
    this.action = ReminderAction.notificationOnly,
    this.minutesBefore = 5,
    this.metadata = const {},
    this.isActive = true,
  });

  /// Creates a Reminder from a Map (useful for JSON deserialization)
  factory Reminder.fromMap(Map<String, dynamic> map) {
    return Reminder(
      id: map['id'] as String,
      title: map['title'] as String,
      channelId: map['channelId'] as String?,
      channelName: map['channelName'] as String?,
      scheduledTime: DateTime.parse(map['scheduledTime'] as String),
      type: ReminderType.values.firstWhere(
        (e) => e.toString() == 'ReminderType.${map['type']}',
        orElse: () => ReminderType.program,
      ),
      action: ReminderAction.values.firstWhere(
        (e) => e.toString() == 'ReminderAction.${map['action']}',
        orElse: () => ReminderAction.notificationOnly,
      ),
      minutesBefore: map['minutesBefore'] as int? ?? 5,
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  /// Converts Reminder to a Map (useful for JSON serialization)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'channelId': channelId,
      'channelName': channelName,
      'scheduledTime': scheduledTime.toIso8601String(),
      'type': type.toString().split('.').last,
      'action': action.toString().split('.').last,
      'minutesBefore': minutesBefore,
      'metadata': metadata,
      'isActive': isActive,
    };
  }

  /// Creates a copy of this Reminder with the given fields replaced
  Reminder copyWith({
    String? id,
    String? title,
    String? channelId,
    String? channelName,
    DateTime? scheduledTime,
    ReminderType? type,
    ReminderAction? action,
    int? minutesBefore,
    Map<String, dynamic>? metadata,
    bool? isActive,
  }) {
    return Reminder(
      id: id ?? this.id,
      title: title ?? this.title,
      channelId: channelId ?? this.channelId,
      channelName: channelName ?? this.channelName,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      type: type ?? this.type,
      action: action ?? this.action,
      minutesBefore: minutesBefore ?? this.minutesBefore,
      metadata: metadata ?? this.metadata,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Gets the notification time (scheduled time minus minutes before)
  DateTime get notificationTime =>
      scheduledTime.subtract(Duration(minutes: minutesBefore));

  /// Checks if the reminder should be triggered now
  bool get shouldTrigger {
    if (!isActive) return false;

    final now = DateTime.now();
    final notificationTime = this.notificationTime;

    // Trigger if we're within 1 minute of the notification time
    return now.isAfter(notificationTime.subtract(const Duration(minutes: 1))) &&
        now.isBefore(notificationTime.add(const Duration(minutes: 1)));
  }

  /// Checks if the reminder has already been triggered
  bool get hasBeenTriggered {
    final now = DateTime.now();
    return now.isAfter(notificationTime.add(const Duration(minutes: 1)));
  }

  /// Checks if the reminder is overdue (past scheduled time)
  bool get isOverdue {
    final now = DateTime.now();
    return now.isAfter(scheduledTime);
  }

  /// Gets the time until the reminder should be triggered
  Duration? get timeUntilNotification {
    if (!isActive || hasBeenTriggered) return null;

    final now = DateTime.now();
    final notificationTime = this.notificationTime;

    if (now.isAfter(notificationTime)) return Duration.zero;

    return notificationTime.difference(now);
  }

  /// Gets the time until the scheduled event
  Duration? get timeUntilScheduled {
    if (!isActive) return null;

    final now = DateTime.now();
    if (now.isAfter(scheduledTime)) return Duration.zero;

    return scheduledTime.difference(now);
  }

  /// Gets the formatted time until notification
  String? get formattedTimeUntilNotification {
    final duration = timeUntilNotification;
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

  /// Gets the formatted time until scheduled event
  String? get formattedTimeUntilScheduled {
    final duration = timeUntilScheduled;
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

  /// Gets the display title for the reminder
  String get displayTitle {
    switch (type) {
      case ReminderType.program:
        return 'Program: $title';
      case ReminderType.manual:
        return title;
      case ReminderType.favorite:
        return 'Favorite: $title';
      case ReminderType.recording:
        return 'Recording: $title';
    }
  }

  /// Gets the action description
  String get actionDescription {
    switch (action) {
      case ReminderAction.notificationOnly:
        return 'Show notification';
      case ReminderAction.autoSwitch:
        return 'Switch to channel';
      case ReminderAction.recordProgram:
        return 'Record program';
    }
  }

  /// Checks if this is a program reminder
  bool get isProgramReminder => type == ReminderType.program;

  /// Checks if this is a manual reminder
  bool get isManualReminder => type == ReminderType.manual;

  /// Checks if this is a favorite reminder
  bool get isFavoriteReminder => type == ReminderType.favorite;

  /// Checks if this is a recording reminder
  bool get isRecordingReminder => type == ReminderType.recording;

  /// Gets a metadata value
  dynamic getMetadata(String key) {
    return metadata[key];
  }

  /// Sets a metadata value
  Reminder withMetadata(String key, dynamic value) {
    final newMetadata = Map<String, dynamic>.from(metadata);
    newMetadata[key] = value;
    return copyWith(metadata: newMetadata);
  }

  /// Removes a metadata value
  Reminder withoutMetadata(String key) {
    final newMetadata = Map<String, dynamic>.from(metadata);
    newMetadata.remove(key);
    return copyWith(metadata: newMetadata);
  }

  /// Creates a reminder for a program
  factory Reminder.forProgram({
    required String programId,
    required String programTitle,
    required String channelId,
    required String channelName,
    required DateTime startTime,
    ReminderAction action = ReminderAction.notificationOnly,
    int minutesBefore = 5,
  }) {
    return Reminder(
      id: 'program_${programId}_${startTime.millisecondsSinceEpoch}',
      title: programTitle,
      channelId: channelId,
      channelName: channelName,
      scheduledTime: startTime,
      type: ReminderType.program,
      action: action,
      minutesBefore: minutesBefore,
      metadata: {
        'programId': programId,
        'startTime': startTime.toIso8601String(),
      },
    );
  }

  /// Creates a manual reminder
  factory Reminder.manual({
    required String title,
    required DateTime scheduledTime,
    String? channelId,
    String? channelName,
    ReminderAction action = ReminderAction.notificationOnly,
    int minutesBefore = 5,
  }) {
    return Reminder(
      id: 'manual_${scheduledTime.millisecondsSinceEpoch}',
      title: title,
      channelId: channelId,
      channelName: channelName,
      scheduledTime: scheduledTime,
      type: ReminderType.manual,
      action: action,
      minutesBefore: minutesBefore,
    );
  }

  /// Creates a favorite reminder
  factory Reminder.forFavorite({
    required String favoriteName,
    required String channelId,
    required String channelName,
    required DateTime scheduledTime,
    ReminderAction action = ReminderAction.autoSwitch,
    int minutesBefore = 5,
  }) {
    return Reminder(
      id: 'favorite_${favoriteName}_${scheduledTime.millisecondsSinceEpoch}',
      title: favoriteName,
      channelId: channelId,
      channelName: channelName,
      scheduledTime: scheduledTime,
      type: ReminderType.favorite,
      action: action,
      minutesBefore: minutesBefore,
      metadata: {'favoriteName': favoriteName},
    );
  }

  /// Creates a recording reminder
  factory Reminder.forRecording({
    required String programId,
    required String programTitle,
    required String channelId,
    required String channelName,
    required DateTime startTime,
    int minutesBefore = 5,
  }) {
    return Reminder(
      id: 'recording_${programId}_${startTime.millisecondsSinceEpoch}',
      title: programTitle,
      channelId: channelId,
      channelName: channelName,
      scheduledTime: startTime,
      type: ReminderType.recording,
      action: ReminderAction.recordProgram,
      minutesBefore: minutesBefore,
      metadata: {
        'programId': programId,
        'startTime': startTime.toIso8601String(),
      },
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    channelId,
    channelName,
    scheduledTime,
    type,
    action,
    minutesBefore,
    metadata,
    isActive,
  ];

  @override
  String toString() {
    return 'Reminder(id: $id, title: $title, type: $type, scheduledTime: $scheduledTime, isActive: $isActive)';
  }
}
