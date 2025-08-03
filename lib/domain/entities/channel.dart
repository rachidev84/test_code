import 'package:equatable/equatable.dart';

class Channel extends Equatable {
  final String id;
  final String name;
  final String streamUrl;
  final String? logoUrl;
  final String groupTitle;
  final String? tvgId;
  final String? tvgName;
  final String? tvgShift;
  final bool hasEpg;
  final bool hasCatchup;
  final int? catchupDays;
  final String? catchupSource;
  final Map<String, String> customAttributes;
  final DateTime? lastUpdated;

  const Channel({
    required this.id,
    required this.name,
    required this.streamUrl,
    this.logoUrl,
    required this.groupTitle,
    this.tvgId,
    this.tvgName,
    this.tvgShift,
    this.hasEpg = false,
    this.hasCatchup = false,
    this.catchupDays,
    this.catchupSource,
    this.customAttributes = const {},
    this.lastUpdated,
  });

  /// Creates a Channel from a Map (useful for JSON deserialization)
  factory Channel.fromMap(Map<String, dynamic> map) {
    return Channel(
      id: map['id'] as String,
      name: map['name'] as String,
      streamUrl: map['streamUrl'] as String,
      logoUrl: map['logoUrl'] as String?,
      groupTitle: map['groupTitle'] as String,
      tvgId: map['tvgId'] as String?,
      tvgName: map['tvgName'] as String?,
      tvgShift: map['tvgShift'] as String?,
      hasEpg: map['hasEpg'] as bool? ?? false,
      hasCatchup: map['hasCatchup'] as bool? ?? false,
      catchupDays: map['catchupDays'] as int?,
      catchupSource: map['catchupSource'] as String?,
      customAttributes: Map<String, String>.from(map['customAttributes'] ?? {}),
      lastUpdated: map['lastUpdated'] != null
          ? DateTime.parse(map['lastUpdated'] as String)
          : null,
    );
  }

  /// Converts Channel to a Map (useful for JSON serialization)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'streamUrl': streamUrl,
      'logoUrl': logoUrl,
      'groupTitle': groupTitle,
      'tvgId': tvgId,
      'tvgName': tvgName,
      'tvgShift': tvgShift,
      'hasEpg': hasEpg,
      'hasCatchup': hasCatchup,
      'catchupDays': catchupDays,
      'catchupSource': catchupSource,
      'customAttributes': customAttributes,
      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }

  /// Creates a copy of this Channel with the given fields replaced
  Channel copyWith({
    String? id,
    String? name,
    String? streamUrl,
    String? logoUrl,
    String? groupTitle,
    String? tvgId,
    String? tvgName,
    String? tvgShift,
    bool? hasEpg,
    bool? hasCatchup,
    int? catchupDays,
    String? catchupSource,
    Map<String, String>? customAttributes,
    DateTime? lastUpdated,
  }) {
    return Channel(
      id: id ?? this.id,
      name: name ?? this.name,
      streamUrl: streamUrl ?? this.streamUrl,
      logoUrl: logoUrl ?? this.logoUrl,
      groupTitle: groupTitle ?? this.groupTitle,
      tvgId: tvgId ?? this.tvgId,
      tvgName: tvgName ?? this.tvgName,
      tvgShift: tvgShift ?? this.tvgShift,
      hasEpg: hasEpg ?? this.hasEpg,
      hasCatchup: hasCatchup ?? this.hasCatchup,
      catchupDays: catchupDays ?? this.catchupDays,
      catchupSource: catchupSource ?? this.catchupSource,
      customAttributes: customAttributes ?? this.customAttributes,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  /// Checks if the channel has a valid stream URL
  bool get hasValidStreamUrl =>
      streamUrl.isNotEmpty && Uri.tryParse(streamUrl) != null;

  /// Checks if the channel has a logo
  bool get hasLogo => logoUrl != null && logoUrl!.isNotEmpty;

  /// Gets the display name (tvgName if available, otherwise name)
  String get displayName => tvgName ?? name;

  /// Gets the EPG ID for matching with EPG data
  String get epgId => tvgId ?? id;

  /// Checks if catchup is available and within the allowed days
  bool get isCatchupAvailable {
    if (!hasCatchup || catchupSource == null || catchupDays == null) {
      return false;
    }

    final now = DateTime.now();
    final cutoffDate = now.subtract(Duration(days: catchupDays!));
    return lastUpdated == null || lastUpdated!.isAfter(cutoffDate);
  }

  /// Gets the timezone offset in hours
  int get timezoneOffset {
    if (tvgShift == null) return 0;
    try {
      return int.parse(tvgShift!);
    } catch (e) {
      return 0;
    }
  }

  /// Gets a custom attribute value
  String? getCustomAttribute(String key) {
    return customAttributes[key];
  }

  /// Sets a custom attribute
  Channel withCustomAttribute(String key, String value) {
    final newAttributes = Map<String, String>.from(customAttributes);
    newAttributes[key] = value;
    return copyWith(customAttributes: newAttributes);
  }

  /// Removes a custom attribute
  Channel withoutCustomAttribute(String key) {
    final newAttributes = Map<String, String>.from(customAttributes);
    newAttributes.remove(key);
    return copyWith(customAttributes: newAttributes);
  }

  /// Generates a catchup URL for a specific time
  String? generateCatchupUrl(DateTime time) {
    if (!isCatchupAvailable || catchupSource == null) {
      return null;
    }

    final timestamp = time.millisecondsSinceEpoch ~/ 1000;
    final startTime =
        time.subtract(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000;
    final endTime =
        time.add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000;

    // Common catchup URL patterns
    String url = catchupSource!;

    if (url.contains('\${catchup-source}')) {
      url = url.replaceAll('\${catchup-source}', streamUrl);
    }

    if (url.contains('\${start}')) {
      url = url.replaceAll('\${start}', startTime.toString());
    }

    if (url.contains('\${end}')) {
      url = url.replaceAll('\${end}', endTime.toString());
    }

    if (url.contains('\${timestamp}')) {
      url = url.replaceAll('\${timestamp}', timestamp.toString());
    }

    if (url.contains('\${lutc}')) {
      url = url.replaceAll('\${lutc}', timestamp.toString());
    }

    return url;
  }

  @override
  List<Object?> get props => [
    id,
    name,
    streamUrl,
    logoUrl,
    groupTitle,
    tvgId,
    tvgName,
    tvgShift,
    hasEpg,
    hasCatchup,
    catchupDays,
    catchupSource,
    customAttributes,
    lastUpdated,
  ];

  @override
  String toString() {
    return 'Channel(id: $id, name: $name, groupTitle: $groupTitle, hasEpg: $hasEpg, hasCatchup: $hasCatchup)';
  }
}
