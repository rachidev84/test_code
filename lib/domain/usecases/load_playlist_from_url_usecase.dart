import '../entities/playlist.dart';
import '../repositories/playlist_repository.dart';

class LoadPlaylistFromUrlUseCase {
  final PlaylistRepository repository;

  LoadPlaylistFromUrlUseCase({required this.repository});

  Future<Playlist> call(String url, String name, PlaylistType type) async {
    switch (type) {
      case PlaylistType.m3u:
        return await repository.loadM3UPlaylist(url, name);
      case PlaylistType.xtreamCodes:
        // For Xtream Codes, we need to extract server, username, password from URL
        final parts = _parseXtreamUrl(url);
        return await repository.loadXtreamPlaylist(
          serverUrl: parts['serverUrl']!,
          username: parts['username']!,
          password: parts['password']!,
          name: name,
        );
      case PlaylistType.custom:
        throw UnimplementedError('Custom playlist loading not implemented yet');
    }
  }

  Map<String, String> _parseXtreamUrl(String url) {
    // Expected format: http://server:port/username/password
    final uri = Uri.parse(url);
    final pathSegments = uri.pathSegments;

    if (pathSegments.length >= 2) {
      final serverUrl = '${uri.scheme}://${uri.host}:${uri.port}';
      final username = pathSegments[0];
      final password = pathSegments[1];

      return {
        'serverUrl': serverUrl,
        'username': username,
        'password': password,
      };
    }

    throw Exception('Invalid Xtream Codes URL format');
  }
}
