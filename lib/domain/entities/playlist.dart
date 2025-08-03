import 'package:equatable/equatable.dart';

enum PlaylistType {
  m3u, // M3U playlist format
  xtreamCodes, // Xtream Codes API
  custom, // Custom format
}

enum PlaylistStatus {
  active, // Playlist is active and working
  error, // Playlist has errors
  updating, // Playlist is being updated
  disabled, // Playlist is disabled
}

class Playlist extends Equatable {
  final String id;
  final String name;
  final String url;
  final PlaylistType type;
  final String? username;
  final String? password;
  final DateTime lastUpdated;
  final int channelCount;
  final int movieCount;
  final int seriesCount;
  final bool autoUpdate;
  final Duration updateInterval;
  final PlaylistStatus status;
  final Map<String, dynamic> metadata;

  const Playlist({
    required this.id,
    required this.name,
    required this.url,
    required this.type,
    this.username,
    this.password,
    required this.lastUpdated,
    this.channelCount = 0,
    this.movieCount = 0,
    this.seriesCount = 0,
    this.autoUpdate = true,
    this.updateInterval = const Duration(hours: 6),
    this.status = PlaylistStatus.active,
    this.metadata = const {},
  });

  /// Creates a Playlist from a Map (useful for JSON deserialization)
  factory Playlist.fromMap(Map<String, dynamic> map) {
    return Playlist(
      id: map['id'] as String,
      name: map['name'] as String,
      url: map['url'] as String,
      type: PlaylistType.values.firstWhere(
        (e) => e.toString() == 'PlaylistType.${map['type']}',
        orElse: () => PlaylistType.m3u,
      ),
      username: map['username'] as String?,
      password: map['password'] as String?,
      lastUpdated: DateTime.parse(map['lastUpdated'] as String),
      channelCount: map['channelCount'] as int? ?? 0,
      movieCount: map['movieCount'] as int? ?? 0,
      seriesCount: map['seriesCount'] as int? ?? 0,
      autoUpdate: map['autoUpdate'] as bool? ?? true,
      updateInterval: Duration(
        minutes: map['updateIntervalMinutes'] as int? ?? 360,
      ),
      status: PlaylistStatus.values.firstWhere(
        (e) => e.toString() == 'PlaylistStatus.${map['status']}',
        orElse: () => PlaylistStatus.active,
      ),
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
    );
  }

  /// Converts Playlist to a Map (useful for JSON serialization)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'url': url,
      'type': type.toString().split('.').last,
      'username': username,
      'password': password,
      'lastUpdated': lastUpdated.toIso8601String(),
      'channelCount': channelCount,
      'movieCount': movieCount,
      'seriesCount': seriesCount,
      'autoUpdate': autoUpdate,
      'updateIntervalMinutes': updateInterval.inMinutes,
      'status': status.toString().split('.').last,
      'metadata': metadata,
    };
  }

  /// Creates a copy of this Playlist with the given fields replaced
  Playlist copyWith({
    String? id,
    String? name,
    String? url,
    PlaylistType? type,
    String? username,
    String? password,
    DateTime? lastUpdated,
    int? channelCount,
    int? movieCount,
    int? seriesCount,
    bool? autoUpdate,
    Duration? updateInterval,
    PlaylistStatus? status,
    Map<String, dynamic>? metadata,
  }) {
    return Playlist(
      id: id ?? this.id,
      name: name ?? this.name,
      url: url ?? this.url,
      type: type ?? this.type,
      username: username ?? this.username,
      password: password ?? this.password,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      channelCount: channelCount ?? this.channelCount,
      movieCount: movieCount ?? this.movieCount,
      seriesCount: seriesCount ?? this.seriesCount,
      autoUpdate: autoUpdate ?? this.autoUpdate,
      updateInterval: updateInterval ?? this.updateInterval,
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Gets the total content count
  int get totalContentCount => channelCount + movieCount + seriesCount;

  /// Checks if the playlist has channels
  bool get hasChannels => channelCount > 0;

  /// Checks if the playlist has movies
  bool get hasMovies => movieCount > 0;

  /// Checks if the playlist has series
  bool get hasSeries => seriesCount > 0;

  /// Checks if the playlist is active
  bool get isActive => status == PlaylistStatus.active;

  /// Checks if the playlist has errors
  bool get hasErrors => status == PlaylistStatus.error;

  /// Checks if the playlist is updating
  bool get isUpdating => status == PlaylistStatus.updating;

  /// Checks if the playlist is disabled
  bool get isDisabled => status == PlaylistStatus.disabled;

  /// Checks if the playlist needs authentication
  bool get requiresAuth => username != null && username!.isNotEmpty;

  /// Checks if the playlist URL is valid
  bool get hasValidUrl => url.isNotEmpty && Uri.tryParse(url) != null;

  /// Gets the time since last update
  Duration get timeSinceLastUpdate => DateTime.now().difference(lastUpdated);

  /// Gets the formatted time since last update
  String get formattedTimeSinceLastUpdate {
    final duration = timeSinceLastUpdate;

    if (duration.inDays > 0) {
      return '${duration.inDays} days ago';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} hours ago';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }

  /// Gets the formatted update interval
  String get formattedUpdateInterval {
    final hours = updateInterval.inHours;
    final minutes = updateInterval.inMinutes % 60;

    if (hours > 0) {
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    } else {
      return '${minutes}m';
    }
  }

  /// Checks if the playlist needs updating
  bool get needsUpdate {
    if (!autoUpdate) return false;

    final timeSinceUpdate = timeSinceLastUpdate;
    return timeSinceUpdate >= updateInterval;
  }

  /// Gets the time until next update
  Duration? get timeUntilNextUpdate {
    if (!autoUpdate) return null;

    final timeSinceUpdate = timeSinceLastUpdate;
    if (timeSinceUpdate >= updateInterval) return Duration.zero;

    return updateInterval - timeSinceUpdate;
  }

  /// Gets the formatted time until next update
  String? get formattedTimeUntilNextUpdate {
    final duration = timeUntilNextUpdate;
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

  /// Gets the status description
  String get statusDescription {
    switch (status) {
      case PlaylistStatus.active:
        return 'Active';
      case PlaylistStatus.error:
        return 'Error';
      case PlaylistStatus.updating:
        return 'Updating';
      case PlaylistStatus.disabled:
        return 'Disabled';
    }
  }

  /// Gets the status color (for UI)
  String get statusColor {
    switch (status) {
      case PlaylistStatus.active:
        return '#4CAF50'; // Green
      case PlaylistStatus.error:
        return '#F44336'; // Red
      case PlaylistStatus.updating:
        return '#2196F3'; // Blue
      case PlaylistStatus.disabled:
        return '#9E9E9E'; // Grey
    }
  }

  /// Gets the type description
  String get typeDescription {
    switch (type) {
      case PlaylistType.m3u:
        return 'M3U Playlist';
      case PlaylistType.xtreamCodes:
        return 'Xtream Codes';
      case PlaylistType.custom:
        return 'Custom';
    }
  }

  /// Gets a metadata value
  dynamic getMetadata(String key) {
    return metadata[key];
  }

  /// Sets a metadata value
  Playlist withMetadata(String key, dynamic value) {
    final newMetadata = Map<String, dynamic>.from(metadata);
    newMetadata[key] = value;
    return copyWith(metadata: newMetadata);
  }

  /// Removes a metadata value
  Playlist withoutMetadata(String key) {
    final newMetadata = Map<String, dynamic>.from(metadata);
    newMetadata.remove(key);
    return copyWith(metadata: newMetadata);
  }

  /// Creates an M3U playlist
  factory Playlist.m3u({
    required String name,
    required String url,
    String? username,
    String? password,
    bool autoUpdate = true,
    Duration updateInterval = const Duration(hours: 6),
  }) {
    return Playlist(
      id: 'm3u_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      url: url,
      type: PlaylistType.m3u,
      username: username,
      password: password,
      lastUpdated: DateTime.now(),
      autoUpdate: autoUpdate,
      updateInterval: updateInterval,
    );
  }

  /// Creates an Xtream Codes playlist
  factory Playlist.xtreamCodes({
    required String name,
    required String url,
    required String username,
    required String password,
    bool autoUpdate = true,
    Duration updateInterval = const Duration(hours: 6),
  }) {
    return Playlist(
      id: 'xtream_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      url: url,
      type: PlaylistType.xtreamCodes,
      username: username,
      password: password,
      lastUpdated: DateTime.now(),
      autoUpdate: autoUpdate,
      updateInterval: updateInterval,
    );
  }

  /// Creates a custom playlist
  factory Playlist.custom({
    required String name,
    required String url,
    String? username,
    String? password,
    bool autoUpdate = true,
    Duration updateInterval = const Duration(hours: 6),
  }) {
    return Playlist(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      url: url,
      type: PlaylistType.custom,
      username: username,
      password: password,
      lastUpdated: DateTime.now(),
      autoUpdate: autoUpdate,
      updateInterval: updateInterval,
    );
  }

  /// Updates the playlist with new content counts
  Playlist withContentCounts({
    int? channelCount,
    int? movieCount,
    int? seriesCount,
  }) {
    return copyWith(
      channelCount: channelCount ?? this.channelCount,
      movieCount: movieCount ?? this.movieCount,
      seriesCount: seriesCount ?? this.seriesCount,
      lastUpdated: DateTime.now(),
    );
  }

  /// Marks the playlist as updating
  Playlist markAsUpdating() {
    return copyWith(status: PlaylistStatus.updating);
  }

  /// Marks the playlist as active
  Playlist markAsActive() {
    return copyWith(status: PlaylistStatus.active, lastUpdated: DateTime.now());
  }

  /// Marks the playlist as having errors
  Playlist markAsError() {
    return copyWith(status: PlaylistStatus.error);
  }

  /// Disables the playlist
  Playlist disable() {
    return copyWith(status: PlaylistStatus.disabled);
  }

  /// Enables the playlist
  Playlist enable() {
    return copyWith(status: PlaylistStatus.active);
  }

  @override
  List<Object?> get props => [
    id,
    name,
    url,
    type,
    username,
    password,
    lastUpdated,
    channelCount,
    movieCount,
    seriesCount,
    autoUpdate,
    updateInterval,
    status,
    metadata,
  ];

  @override
  String toString() {
    return 'Playlist(id: $id, name: $name, type: $type, status: $status, channels: $channelCount)';
  }
}
