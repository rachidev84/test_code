import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

class EpgProgram extends Equatable {
  final String id;
  final String channelId;
  final String title;
  final String? description;
  final String? category;
  final DateTime startTime;
  final DateTime endTime;
  final String? posterUrl;
  final String? backdropUrl;
  final bool hasArchive;
  final String? archiveUrl;
  final List<String> genres;
  final double? rating;
  final String? director;
  final List<String> actors;
  final bool isCurrentlyPlaying;
  final bool isReminderSet;

  const EpgProgram({
    required this.id,
    required this.channelId,
    required this.title,
    this.description,
    this.category,
    required this.startTime,
    required this.endTime,
    this.posterUrl,
    this.backdropUrl,
    this.hasArchive = false,
    this.archiveUrl,
    this.genres = const [],
    this.rating,
    this.director,
    this.actors = const [],
    this.isCurrentlyPlaying = false,
    this.isReminderSet = false,
  });

  /// Creates an EpgProgram from a Map (useful for JSON deserialization)
  factory EpgProgram.fromMap(Map<String, dynamic> map) {
    return EpgProgram(
      id: map['id'] as String,
      channelId: map['channelId'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      category: map['category'] as String?,
      startTime: DateTime.parse(map['startTime'] as String),
      endTime: DateTime.parse(map['endTime'] as String),
      posterUrl: map['posterUrl'] as String?,
      backdropUrl: map['backdropUrl'] as String?,
      hasArchive: map['hasArchive'] as bool? ?? false,
      archiveUrl: map['archiveUrl'] as String?,
      genres: List<String>.from(map['genres'] ?? []),
      rating: map['rating'] as double?,
      director: map['director'] as String?,
      actors: List<String>.from(map['actors'] ?? []),
      isCurrentlyPlaying: map['isCurrentlyPlaying'] as bool? ?? false,
      isReminderSet: map['isReminderSet'] as bool? ?? false,
    );
  }

  /// Converts EpgProgram to a Map (useful for JSON serialization)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'channelId': channelId,
      'title': title,
      'description': description,
      'category': category,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'posterUrl': posterUrl,
      'backdropUrl': backdropUrl,
      'hasArchive': hasArchive,
      'archiveUrl': archiveUrl,
      'genres': genres,
      'rating': rating,
      'director': director,
      'actors': actors,
      'isCurrentlyPlaying': isCurrentlyPlaying,
      'isReminderSet': isReminderSet,
    };
  }

  /// Creates a copy of this EpgProgram with the given fields replaced
  EpgProgram copyWith({
    String? id,
    String? channelId,
    String? title,
    String? description,
    String? category,
    DateTime? startTime,
    DateTime? endTime,
    String? posterUrl,
    String? backdropUrl,
    bool? hasArchive,
    String? archiveUrl,
    List<String>? genres,
    double? rating,
    String? director,
    List<String>? actors,
    bool? isCurrentlyPlaying,
    bool? isReminderSet,
  }) {
    return EpgProgram(
      id: id ?? this.id,
      channelId: channelId ?? this.channelId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      posterUrl: posterUrl ?? this.posterUrl,
      backdropUrl: backdropUrl ?? this.backdropUrl,
      hasArchive: hasArchive ?? this.hasArchive,
      archiveUrl: archiveUrl ?? this.archiveUrl,
      genres: genres ?? this.genres,
      rating: rating ?? this.rating,
      director: director ?? this.director,
      actors: actors ?? this.actors,
      isCurrentlyPlaying: isCurrentlyPlaying ?? this.isCurrentlyPlaying,
      isReminderSet: isReminderSet ?? this.isReminderSet,
    );
  }

  /// Gets the formatted time range (e.g., "12:00 - 13:00")
  String get timeRange {
    final timeFormat = DateFormat('HH:mm');
    return '${timeFormat.format(startTime)} - ${timeFormat.format(endTime)}';
  }

  /// Gets the duration of the program
  Duration get duration => endTime.difference(startTime);

  /// Gets the formatted duration (e.g., "1h 30m")
  String get formattedDuration {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;

    if (hours > 0) {
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    } else {
      return '${minutes}m';
    }
  }

  /// Checks if the program is currently airing
  bool get isCurrentlyAiring {
    final now = DateTime.now();
    return now.isAfter(startTime) && now.isBefore(endTime);
  }

  /// Checks if the program has already aired
  bool get hasAired => DateTime.now().isAfter(endTime);

  /// Checks if the program will air in the future
  bool get willAir => DateTime.now().isBefore(startTime);

  /// Gets the progress percentage if currently airing
  double? get progressPercentage {
    if (!isCurrentlyAiring) return null;

    final now = DateTime.now();
    final totalDuration = endTime.difference(startTime).inMilliseconds;
    final elapsed = now.difference(startTime).inMilliseconds;

    return (elapsed / totalDuration).clamp(0.0, 1.0);
  }

  /// Gets the time until the program starts
  Duration? get timeUntilStart {
    if (hasAired) return null;

    final now = DateTime.now();
    return startTime.difference(now);
  }

  /// Gets the time until the program ends
  Duration? get timeUntilEnd {
    if (hasAired) return null;

    final now = DateTime.now();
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
    } else {
      return '${duration.inMinutes}m';
    }
  }

  /// Checks if the program has a poster image
  bool get hasPoster => posterUrl != null && posterUrl!.isNotEmpty;

  /// Checks if the program has a backdrop image
  bool get hasBackdrop => backdropUrl != null && backdropUrl!.isNotEmpty;

  /// Gets the primary genre (first in the list)
  String? get primaryGenre => genres.isNotEmpty ? genres.first : null;

  /// Gets the formatted rating
  String? get formattedRating {
    if (rating == null) return null;
    return '${rating!.toStringAsFixed(1)}/10';
  }

  /// Gets the formatted actors list
  String get formattedActors {
    if (actors.isEmpty) return '';
    if (actors.length == 1) return actors.first;
    if (actors.length == 2) return '${actors.first} and ${actors.last}';
    return '${actors.take(2).join(', ')} and ${actors.length - 2} more';
  }

  /// Checks if the program is a movie (longer than 1 hour)
  bool get isMovie => duration.inHours >= 1;

  /// Checks if the program is a series episode
  bool get isSeriesEpisode =>
      category?.toLowerCase().contains('series') == true ||
      title.toLowerCase().contains('episode') ||
      title.toLowerCase().contains('season');

  /// Gets the episode number from title if available
  int? get episodeNumber {
    final episodeMatch = RegExp(
      r'episode\s*(\d+)',
      caseSensitive: false,
    ).firstMatch(title);
    if (episodeMatch != null) {
      return int.tryParse(episodeMatch.group(1)!);
    }
    return null;
  }

  /// Gets the season number from title if available
  int? get seasonNumber {
    final seasonMatch = RegExp(
      r'season\s*(\d+)',
      caseSensitive: false,
    ).firstMatch(title);
    if (seasonMatch != null) {
      return int.tryParse(seasonMatch.group(1)!);
    }
    return null;
  }

  /// Checks if the program is suitable for children
  bool get isSuitableForChildren {
    final adultKeywords = ['adult', 'mature', '18+', 'violence', 'explicit'];
    final titleLower = title.toLowerCase();
    final descLower = description?.toLowerCase() ?? '';

    return !adultKeywords.any(
      (keyword) => titleLower.contains(keyword) || descLower.contains(keyword),
    );
  }

  /// Gets the content rating based on category and description
  String get contentRating {
    if (category?.toLowerCase().contains('news') == true) {
      return 'G';
    }

    if (isSuitableForChildren) {
      return 'G';
    }

    if (category?.toLowerCase().contains('drama') == true ||
        category?.toLowerCase().contains('action') == true) {
      return 'PG-13';
    }

    return 'PG';
  }

  @override
  List<Object?> get props => [
    id,
    channelId,
    title,
    description,
    category,
    startTime,
    endTime,
    posterUrl,
    backdropUrl,
    hasArchive,
    archiveUrl,
    genres,
    rating,
    director,
    actors,
    isCurrentlyPlaying,
    isReminderSet,
  ];

  @override
  String toString() {
    return 'EpgProgram(id: $id, title: $title, channelId: $channelId, timeRange: $timeRange)';
  }
}
