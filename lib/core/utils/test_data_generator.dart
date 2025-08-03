import '../../domain/entities/playlist.dart';
import '../../domain/entities/channel.dart';
import '../../domain/entities/epg_program.dart';
import '../../domain/entities/reminder.dart';

class TestDataGenerator {
  /// Generate sample playlists for testing
  static List<Playlist> generateSamplePlaylists() {
    return [
      Playlist(
        id: '1',
        name: 'Sample M3U Playlist',
        url: 'https://example.com/playlist.m3u',
        type: PlaylistType.m3u,
        status: PlaylistStatus.active,
        channelCount: 150,
        movieCount: 500,
        seriesCount: 200,
        lastUpdated: DateTime.now().subtract(const Duration(days: 7)),
        autoUpdate: true,
      ),
      Playlist(
        id: '2',
        name: 'Sample Xtream Playlist',
        url: 'http://server:port/username/password',
        type: PlaylistType.xtreamCodes,
        status: PlaylistStatus.active,
        channelCount: 300,
        movieCount: 1000,
        seriesCount: 500,
        lastUpdated: DateTime.now().subtract(const Duration(days: 3)),
        autoUpdate: true,
      ),
    ];
  }

  /// Generate sample channels for testing
  static List<Channel> generateSampleChannels(String playlistId) {
    return [
      Channel(
        id: '1',
        name: 'BBC One',
        streamUrl: 'http://example.com/bbc1.m3u8',
        logoUrl: 'https://example.com/bbc1.png',
        groupTitle: 'UK Channels',
        tvgId: 'bbc1.uk',
        tvgName: 'BBC One',
        hasEpg: true,
        hasCatchup: true,
        catchupDays: 7,
        catchupSource:
            'http://example.com/catchup/{catchup-source}?start={start}&end={end}',
        lastUpdated: DateTime.now(),
      ),
      Channel(
        id: '2',
        name: 'Sky Sports 1',
        streamUrl: 'http://example.com/skysports1.m3u8',
        logoUrl: 'https://example.com/skysports1.png',
        groupTitle: 'Sports',
        tvgId: 'skysports1.uk',
        tvgName: 'Sky Sports 1',
        hasEpg: true,
        hasCatchup: false,
        lastUpdated: DateTime.now(),
      ),
      Channel(
        id: '3',
        name: 'Movie Channel',
        streamUrl: 'http://example.com/movies.m3u8',
        logoUrl: 'https://example.com/movies.png',
        groupTitle: 'Movies',
        tvgId: 'movies.uk',
        tvgName: 'Movie Channel',
        hasEpg: true,
        hasCatchup: true,
        catchupDays: 3,
        lastUpdated: DateTime.now(),
      ),
    ];
  }

  /// Generate sample EPG programs for testing
  static List<EpgProgram> generateSampleEpgPrograms(String channelId) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return [
      EpgProgram(
        id: '1',
        channelId: channelId,
        title: 'Morning News',
        description: 'Latest news and current affairs',
        category: 'News',
        startTime: today.add(const Duration(hours: 6)),
        endTime: today.add(const Duration(hours: 7)),
        posterUrl: 'https://example.com/news.jpg',
        hasArchive: true,
        isCurrentlyPlaying: false,
        genres: ['News', 'Current Affairs'],
        rating: 4.5,
      ),
      EpgProgram(
        id: '2',
        channelId: channelId,
        title: 'Sports Highlights',
        description: 'Best moments from today\'s sports',
        category: 'Sports',
        startTime: today.add(const Duration(hours: 7)),
        endTime: today.add(const Duration(hours: 8)),
        posterUrl: 'https://example.com/sports.jpg',
        hasArchive: true,
        isCurrentlyPlaying: true,
        genres: ['Sports'],
        rating: 4.2,
      ),
      EpgProgram(
        id: '3',
        channelId: channelId,
        title: 'Evening Movie',
        description: 'Blockbuster movie premiere',
        category: 'Movies',
        startTime: today.add(const Duration(hours: 20)),
        endTime: today.add(const Duration(hours: 22)),
        posterUrl: 'https://example.com/movie.jpg',
        hasArchive: false,
        isCurrentlyPlaying: false,
        genres: ['Action', 'Adventure'],
        rating: 4.8,
        director: 'John Smith',
        actors: ['Actor 1', 'Actor 2', 'Actor 3'],
      ),
    ];
  }

  /// Generate sample reminders for testing
  static List<Reminder> generateSampleReminders() {
    final now = DateTime.now();

    return [
      Reminder.forProgram(
        programId: '1',
        programTitle: 'Morning News',
        channelId: '1',
        channelName: 'BBC One',
        startTime: now.add(const Duration(hours: 1)),
        action: ReminderAction.notificationOnly,
        minutesBefore: 5,
      ),
      Reminder.manual(
        title: 'Watch Sports',
        scheduledTime: now.add(const Duration(hours: 2)),
        channelId: '2',
        channelName: 'Sky Sports 1',
        action: ReminderAction.autoSwitch,
        minutesBefore: 10,
      ),
      Reminder.forFavorite(
        favoriteName: 'Movie Night',
        channelId: '3',
        channelName: 'Movie Channel',
        scheduledTime: now.add(const Duration(hours: 3)),
        action: ReminderAction.notificationOnly,
        minutesBefore: 15,
      ),
    ];
  }

  /// Generate sample M3U content for testing
  static String generateSampleM3UContent() {
    return '''#EXTM3U
#EXTINF:-1 tvg-id="bbc1.uk" tvg-name="BBC One" tvg-logo="https://example.com/bbc1.png" group-title="UK Channels",BBC One
http://example.com/bbc1.m3u8

#EXTINF:-1 tvg-id="skysports1.uk" tvg-name="Sky Sports 1" tvg-logo="https://example.com/skysports1.png" group-title="Sports",Sky Sports 1
http://example.com/skysports1.m3u8

#EXTINF:-1 tvg-id="movies.uk" tvg-name="Movie Channel" tvg-logo="https://example.com/movies.png" group-title="Movies",Movie Channel
http://example.com/movies.m3u8
''';
  }
}
