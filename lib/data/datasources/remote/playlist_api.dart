import 'package:dio/dio.dart';
import '../../../domain/entities/playlist.dart';

abstract class PlaylistApi {
  Future<List<Playlist>> getPlaylists();
  Future<Playlist> createPlaylist(Playlist playlist);
  Future<void> deletePlaylist(String id);
}

class PlaylistApiImpl implements PlaylistApi {
  final Dio dio;

  PlaylistApiImpl({required this.dio});

  @override
  Future<List<Playlist>> getPlaylists() async {
    // TODO: Implement API call
    throw UnimplementedError();
  }

  @override
  Future<Playlist> createPlaylist(Playlist playlist) async {
    // TODO: Implement API call
    throw UnimplementedError();
  }

  @override
  Future<void> deletePlaylist(String id) async {
    // TODO: Implement API call
    throw UnimplementedError();
  }
}
