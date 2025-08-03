import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/entities/channel.dart';
import '../../domain/entities/epg_program.dart';

class XtreamCodesService {
  final String baseUrl;
  final String username;
  final String password;

  XtreamCodesService({
    required this.baseUrl,
    required this.username,
    required this.password,
  });

  /// Get the API URL with authentication
  String get _apiUrl => '$baseUrl/player_api.php';

  /// Get the live categories
  Future<List<Map<String, dynamic>>> getLiveCategories() async {
    try {
      final url = '$_apiUrl?username=$username&password=$password&action=get_live_categories';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load live categories: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load live categories: $e');
    }
  }

  /// Get live streams
  Future<List<Map<String, dynamic>>> getLiveStreams() async {
    try {
      final url = '$_apiUrl?username=$username&password=$password&action=get_live_streams';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load live streams: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load live streams: $e');
    }
  }

  /// Get live streams by category
  Future<List<Map<String, dynamic>>> getLiveStreamsByCategory(String categoryId) async {
    try {
      final url = '$_apiUrl?username=$username&password=$password&action=get_live_streams&category_id=$categoryId';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load live streams: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load live streams: $e');
    }
  }

  /// Get movie categories
  Future<List<Map<String, dynamic>>> getMovieCategories() async {
    try {
      final url = '$_apiUrl?username=$username&password=$password&action=get_vod_categories';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load movie categories: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load movie categories: $e');
    }
  }

  /// Get movies
  Future<List<Map<String, dynamic>>> getMovies() async {
    try {
      final url = '$_apiUrl?username=$username&password=$password&action=get_vod_streams';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load movies: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load movies: $e');
    }
  }

  /// Get movies by category
  Future<List<Map<String, dynamic>>> getMoviesByCategory(String categoryId) async {
    try {
      final url = '$_apiUrl?username=$username&password=$password&action=get_vod_streams&category_id=$categoryId';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load movies: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load movies: $e');
    }
  }

  /// Get series categories
  Future<List<Map<String, dynamic>>> getSeriesCategories() async {
    try {
      final url = '$_apiUrl?username=$username&password=$password&action=get_series_categories';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load series categories: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load series categories: $e');
    }
  }

  /// Get series
  Future<List<Map<String, dynamic>>> getSeries() async {
    try {
      final url = '$_apiUrl?username=$username&password=$password&action=get_series';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load series: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load series: $e');
    }
  }

  /// Get series by category
  Future<List<Map<String, dynamic>>> getSeriesByCategory(String categoryId) async {
    try {
      final url = '$_apiUrl?username=$username&password=$password&action=get_series&category_id=$categoryId';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load series: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load series: $e');
    }
  }

  /// Get series info
  Future<Map<String, dynamic>> getSeriesInfo(String seriesId) async {
    try {
      final url = '$_apiUrl?username=$username&password=$password&action=get_series_info&series_id=$seriesId';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to load series info: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load series info: $e');
    }
  }

  /// Get EPG data for a channel
  Future<List<EpgProgram>> getEpgData(String streamId, {DateTime? date}) async {
    try {
      final dateParam = date ?? DateTime.now();
      final dateStr = '${dateParam.year}-${dateParam.month.toString().padLeft(2, '0')}-${dateParam.day.toString().padLeft(2, '0')}';
      
      final url = '$_apiUrl?username=$username&password=$password&action=get_epg&stream_id=$streamId&date=$dateStr';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> epgListings = data['epg_listings'] ?? [];
        
        return epgListings.map((item) => EpgProgram(
          id: item['id']?.toString() ?? '',
          title: item['title'] ?? '',
          description: item['description'] ?? '',
          startTime: DateTime.tryParse(item['start'] ?? '') ?? DateTime.now(),
          endTime: DateTime.tryParse(item['end'] ?? '') ?? DateTime.now(),
          channelId: streamId,
        )).toList();
      } else {
        throw Exception('Failed to load EPG data: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load EPG data: $e');
    }
  }

  /// Get user info
  Future<Map<String, dynamic>> getUserInfo() async {
    try {
      final url = '$_apiUrl?username=$username&password=$password&action=user_info';
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to load user info: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load user info: $e');
    }
  }

  /// Convert live stream data to Channel entities
  List<Channel> convertLiveStreamsToChannels(List<Map<String, dynamic>> streams) {
    return streams.map((stream) => Channel(
      id: stream['stream_id']?.toString() ?? '',
      name: stream['name'] ?? '',
      streamUrl: _buildStreamUrl(stream['stream_id']?.toString() ?? ''),
      logoUrl: stream['stream_icon'] ?? '',
      groupTitle: stream['category_name'] ?? 'Uncategorized',
      tvgId: stream['epg_channel_id']?.toString(),
      tvgName: stream['name'],
      hasEpg: stream['epg_channel_id'] != null,
      hasCatchup: stream['tv_archive'] == 1,
      catchupDays: stream['catchup_days'] ?? 0,
      catchupSource: stream['catchup_source'],
      lastUpdated: DateTime.now(),
    )).toList();
  }

  /// Build stream URL for playback
  String _buildStreamUrl(String streamId) {
    return '$baseUrl/$username/$password/$streamId';
  }

  /// Validate credentials
  Future<bool> validateCredentials() async {
    try {
      final userInfo = await getUserInfo();
      return userInfo['user_info'] != null;
    } catch (e) {
      return false;
    }
  }
}
