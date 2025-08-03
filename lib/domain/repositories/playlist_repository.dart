import '../entities/playlist.dart';

abstract class PlaylistRepository {
  Future<List<Playlist>> getPlaylists();
  Future<Playlist> createPlaylist(Playlist playlist);
  Future<void> deletePlaylist(String id);
  Future<Playlist> loadM3UPlaylist(String url, String name);
  Future<Playlist> loadXtreamPlaylist({
    required String serverUrl,
    required String username,
    required String password,
    required String name,
  });
}
