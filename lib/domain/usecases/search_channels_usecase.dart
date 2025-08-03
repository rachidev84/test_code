import '../entities/channel.dart';
import '../repositories/channel_repository.dart';

class SearchChannelsUseCase {
  final ChannelRepository repository;

  SearchChannelsUseCase({required this.repository});

  Future<List<Channel>> call(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }
    return await repository.searchChannels(query.trim());
  }
}
