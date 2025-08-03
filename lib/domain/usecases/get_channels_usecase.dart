import '../entities/channel.dart';
import '../repositories/channel_repository.dart';

class GetChannelsUseCase {
  final ChannelRepository repository;

  GetChannelsUseCase({required this.repository});

  Future<List<Channel>> call(String playlistId) async {
    return await repository.getChannelsByPlaylist(playlistId);
  }
}
