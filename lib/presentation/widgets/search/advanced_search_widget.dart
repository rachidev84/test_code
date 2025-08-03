import 'package:flutter/material.dart';
import '../../../domain/entities/channel.dart';
import '../../../domain/usecases/search_channels_usecase.dart';
import '../../../domain/usecases/get_favorite_channels_usecase.dart';

class AdvancedSearchWidget extends StatefulWidget {
  final SearchChannelsUseCase searchUseCase;
  final GetFavoriteChannelsUseCase favoritesUseCase;
  final Function(Channel) onChannelSelected;
  final List<Channel>? initialChannels;

  const AdvancedSearchWidget({
    super.key,
    required this.searchUseCase,
    required this.favoritesUseCase,
    required this.onChannelSelected,
    this.initialChannels,
  });

  @override
  State<AdvancedSearchWidget> createState() => _AdvancedSearchWidgetState();
}

class _AdvancedSearchWidgetState extends State<AdvancedSearchWidget> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  List<Channel> _searchResults = [];
  List<Channel> _favoriteChannels = [];
  bool _isSearching = false;
  bool _showFavorites = false;
  String _selectedCategory = 'All';
  String _selectedGroup = 'All';

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    if (widget.initialChannels != null) {
      _searchResults = widget.initialChannels!;
    }
  }

  Future<void> _loadFavorites() async {
    try {
      final favorites = await widget.favoritesUseCase();
      setState(() {
        _favoriteChannels = favorites;
      });
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = widget.initialChannels ?? [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final results = await widget.searchUseCase(query);
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (e) {
      setState(() {
        _isSearching = false;
      });
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Search failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  List<Channel> get _filteredResults {
    List<Channel> results = _showFavorites ? _favoriteChannels : _searchResults;

    // Filter by category
    if (_selectedCategory != 'All') {
      results = results
          .where(
            (channel) => channel.groupTitle.toLowerCase().contains(
              _selectedCategory.toLowerCase(),
            ),
          )
          .toList();
    }

    // Filter by group
    if (_selectedGroup != 'All') {
      results = results
          .where((channel) => channel.groupTitle == _selectedGroup)
          .toList();
    }

    return results;
  }

  List<String> get _availableCategories {
    final channels = _showFavorites ? _favoriteChannels : _searchResults;
    final categories = channels.map((c) => c.groupTitle).toSet().toList();
    categories.sort();
    return ['All', ...categories];
  }

  List<String> get _availableGroups {
    final channels = _showFavorites ? _favoriteChannels : _searchResults;
    final groups = channels.map((c) => c.groupTitle).toSet().toList();
    groups.sort();
    return ['All', ...groups];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search Bar
        _buildSearchBar(),

        // Filter Controls
        _buildFilterControls(),

        // Results
        Expanded(child: _buildResults()),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        decoration: InputDecoration(
          hintText: 'Search channels...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _performSearch('');
                  },
                )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface,
        ),
        onChanged: (value) {
          _performSearch(value);
        },
      ),
    );
  }

  Widget _buildFilterControls() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Toggle Favorites
          Row(
            children: [
              Switch(
                value: _showFavorites,
                onChanged: (value) {
                  setState(() {
                    _showFavorites = value;
                  });
                },
              ),
              const Text('Show Favorites Only'),
              const Spacer(),
              if (_favoriteChannels.isNotEmpty)
                Text('${_favoriteChannels.length} favorites'),
            ],
          ),

          const SizedBox(height: 8),

          // Category Filter
          Row(
            children: [
              const Text('Category: '),
              Expanded(
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  isExpanded: true,
                  items: _availableCategories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value!;
                    });
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Group Filter
          Row(
            children: [
              const Text('Group: '),
              Expanded(
                child: DropdownButton<String>(
                  value: _selectedGroup,
                  isExpanded: true,
                  items: _availableGroups.map((group) {
                    return DropdownMenuItem(value: group, child: Text(group));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedGroup = value!;
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_filteredResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _showFavorites ? Icons.favorite_border : Icons.search_off,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              _showFavorites
                  ? 'No favorite channels found'
                  : 'No channels found',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              _showFavorites
                  ? 'Add channels to favorites to see them here'
                  : 'Try adjusting your search or filters',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredResults.length,
      itemBuilder: (context, index) {
        final channel = _filteredResults[index];
        return _buildChannelTile(channel);
      },
    );
  }

  Widget _buildChannelTile(Channel channel) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: channel.logoUrl != null
            ? Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: NetworkImage(channel.logoUrl!),
                    fit: BoxFit.cover,
                  ),
                ),
              )
            : Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.tv, color: Colors.grey),
              ),
        title: Text(
          channel.displayName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(channel.groupTitle),
            if (channel.hasEpg)
              const Text('EPG Available', style: TextStyle(fontSize: 12)),
            if (channel.hasCatchup)
              const Text('Catchup Available', style: TextStyle(fontSize: 12)),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          widget.onChannelSelected(channel);
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }
}
