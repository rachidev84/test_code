import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import '../../domain/entities/channel.dart';

class M3UParserService {
  static const String _extinfPrefix = '#EXTINF:-1';
  static const String _tvgNamePattern = 'tvg-name="(.*?)"';
  static const String _tvgLogoPattern = 'tvg-logo="(.*?)"';
  static const String _groupTitlePattern = 'group-title="(.*?)"';

  /// Parse M3U playlist from URL
  Future<List<Channel>> parseM3UFromUrl(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return _parseM3UContent(response.body);
      } else {
        throw Exception('Failed to load playlist: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load playlist: $e');
    }
  }

  /// Parse M3U playlist from file
  Future<List<Channel>> parseM3UFromFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('File not found: $filePath');
      }
      
      final content = await file.readAsString();
      return _parseM3UContent(content);
    } catch (e) {
      throw Exception('Failed to parse file: $e');
    }
  }

  /// Parse M3U content string
  List<Channel> _parseM3UContent(String content) {
    final List<Channel> channels = [];
    final lines = content.split('\n');
    
    String? name;
    String? logo;
    String? groupTitle;
    String? streamUrl;

    for (String line in lines) {
      line = line.trim();
      
      if (line.startsWith(_extinfPrefix)) {
        // Parse EXTINF line
        final data = line.substring(_extinfPrefix.length).trim();
        
        // Extract tvg-name
        name = _extractValue(data, _tvgNamePattern);
        
        // Extract tvg-logo
        logo = _extractValue(data, _tvgLogoPattern);
        
        // Extract group-title
        groupTitle = _extractValue(data, _groupTitlePattern);
        
        // If no tvg-name found, try to extract from group-title pattern
        if (name == null || name.isEmpty) {
          final groupPattern = RegExp(r'group-title="([^"]*)",(.*?)$');
          final match = groupPattern.firstMatch(line);
          if (match != null) {
            name = match.group(2)?.trim() ?? '';
          }
        }
      } else if ((line.startsWith('http://') || line.startsWith('https://')) && 
                 name != null && logo != null && groupTitle != null) {
        // This is a stream URL line
        streamUrl = line;
        
        // Create channel object
        final channel = Channel(
          id: streamUrl.hashCode.toString(),
          name: name,
          streamUrl: streamUrl,
          logoUrl: logo,
          groupTitle: groupTitle,
          hasEpg: false,
          hasCatchup: false,
        );
        
        channels.add(channel);
        
        // Reset for next channel
        name = null;
        logo = null;
        groupTitle = null;
        streamUrl = null;
      }
    }
    
    return channels;
  }

  /// Extract value using regex pattern
  String? _extractValue(String data, String pattern) {
    try {
      final regex = RegExp(pattern);
      final match = regex.firstMatch(data);
      return match?.group(1);
    } catch (e) {
      return null;
    }
  }

  /// Validate M3U URL
  bool isValidM3UUrl(String url) {
    return url.startsWith('http://') || url.startsWith('https://');
  }

  /// Validate M3U file
  bool isValidM3UFile(String filePath) {
    final extension = path.extension(filePath).toLowerCase();
    return extension == '.m3u' || extension == '.m3u8';
  }
}
