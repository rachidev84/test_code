import '../entities/channel.dart';
import '../repositories/channel_repository.dart';

class GetFavoriteChannelsUseCase {
  final ChannelRepository repository;

  GetFavoriteChannelsUseCase({required this.repository});

  Future<List<Channel>> call() async {
    return await repository.getFavoriteChannels();
  }
}
