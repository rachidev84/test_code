import '../entities/playlist.dart';
import '../repositories/playlist_repository.dart';

class LoadPlaylistUseCase {
  final PlaylistRepository repository;

  LoadPlaylistUseCase({required this.repository});

  Future<List<Playlist>> call() async {
    return await repository.getPlaylists();
  }
}
