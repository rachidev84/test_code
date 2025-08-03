import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/playlist/playlist_bloc.dart';
import '../../domain/entities/channel.dart';
import '../../domain/entities/playlist.dart';

class ChannelsPage extends StatefulWidget {
  const ChannelsPage({super.key});

  @override
  State<ChannelsPage> createState() => _ChannelsPageState();
}

class _ChannelsPageState extends State<ChannelsPage> {
  List<Channel> _allChannels = [];
  List<Channel> _filteredChannels = [];
  String _selectedPlaylistId = '';
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredChannels = _allChannels;
      } else {
        _filteredChannels = _allChannels
            .where((channel) => channel.name.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Channels'),
        backgroundColor: Colors.blue[900],
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddPlaylistDialog(context),
          ),
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchController.clear();
                  _filteredChannels = _allChannels;
                }
              });
            },
          ),
        ],
      ),
      body: BlocBuilder<PlaylistBloc, PlaylistState>(
        builder: (context, state) {
          if (state is PlaylistLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is PlaylistError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load playlists',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    style: TextStyle(color: Colors.grey[400]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<PlaylistBloc>().add(LoadPlaylists());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is PlaylistLoaded) {
            if (state.playlists.isEmpty) {
              return _buildEmptyPlaylistState();
            }

            // Update channels when playlist changes
            if (_selectedPlaylistId.isEmpty) {
              _selectedPlaylistId = state.playlists.first.id;
              _updateChannelsFromPlaylist();
            }

            return _buildChannelsContent(state);
          }

          return _buildEmptyState();
        },
      ),
    );
  }

  Widget _buildEmptyPlaylistState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.playlist_add, size: 80, color: Colors.blue[300]),
          const SizedBox(height: 24),
          Text(
            'No Playlists Available',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Add a playlist to start watching channels',
            style: TextStyle(fontSize: 16, color: Colors.blue[200]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              // Navigate to playlists tab
              DefaultTabController.of(context)?.animateTo(1);
            },
            icon: const Icon(Icons.playlist_add),
            label: const Text('Add Playlist'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChannelsContent(PlaylistLoaded state) {
    return Column(
      children: [
        // Playlist selector
        Container(
          padding: const EdgeInsets.all(16),
          child: DropdownButtonFormField<String>(
            value: _selectedPlaylistId,
            decoration: InputDecoration(
              labelText: 'Select Playlist',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.white.withOpacity(0.1),
            ),
            dropdownColor: Colors.grey[900],
            style: const TextStyle(color: Colors.white),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedPlaylistId = newValue;
                  _updateChannelsFromPlaylist();
                });
              }
            },
            items: state.playlists.map<DropdownMenuItem<String>>((playlist) {
              return DropdownMenuItem<String>(
                value: playlist.id,
                child: Text(
                  '${playlist.name} (${playlist.channelCount} channels)',
                  style: const TextStyle(color: Colors.white),
                ),
              );
            }).toList(),
          ),
        ),

        // Search bar
        if (_showSearch)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search channels...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
              ),
            ),
          ),

        // Channels list
        Expanded(
          child: _filteredChannels.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.tv_off, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No channels found',
                        style: TextStyle(fontSize: 18, color: Colors.grey[400]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _filteredChannels.length,
                  itemBuilder: (context, index) {
                    final channel = _filteredChannels[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      color: Colors.white.withOpacity(0.1),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue[700],
                          child: Icon(Icons.tv, color: Colors.white, size: 20),
                        ),
                        title: Text(
                          channel.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          channel.groupTitle,
                          style: TextStyle(color: Colors.blue[200]),
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.play_arrow,
                            color: Colors.white,
                          ),
                          onPressed: () => _playChannel(channel),
                        ),
                        onTap: () => _playChannel(channel),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.tv, size: 80, color: Colors.blue[300]),
          const SizedBox(height: 24),
          Text(
            'Channels',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Select a playlist to view channels',
            style: TextStyle(fontSize: 16, color: Colors.blue[200]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _updateChannelsFromPlaylist() {
    // For now, we'll use mock data since the playlist doesn't contain channels directly
    // In a real implementation, you would load channels from the selected playlist
    setState(() {
      _allChannels = [
        Channel(
          id: '1',
          name: 'BBC One',
          streamUrl: 'http://example.com/bbc1.m3u8',
          groupTitle: 'News',
        ),
        Channel(
          id: '2',
          name: 'Sky Sports',
          streamUrl: 'http://example.com/skysports.m3u8',
          groupTitle: 'Sports',
        ),
        Channel(
          id: '3',
          name: 'MTV',
          streamUrl: 'http://example.com/mtv.m3u8',
          groupTitle: 'Music',
        ),
      ];
      _filteredChannels = _allChannels;
    });
  }

  void _playChannel(Channel channel) {
    // TODO: Implement video player integration
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Playing: ${channel.name}'),
        backgroundColor: Colors.blue[600],
      ),
    );
  }

  void _showAddPlaylistDialog(BuildContext context) {
    final nameController = TextEditingController();
    final urlController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Playlist'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Playlist Name',
                hintText: 'Enter playlist name',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: urlController,
              decoration: const InputDecoration(
                labelText: 'M3U URL',
                hintText: 'Enter M3U playlist URL',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  urlController.text.isNotEmpty) {
                final playlist = Playlist.m3u(
                  name: nameController.text,
                  url: urlController.text,
                );
                context.read<PlaylistBloc>().add(AddPlaylist(playlist));
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
