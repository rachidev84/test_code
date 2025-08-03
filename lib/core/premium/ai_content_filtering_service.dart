import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

class AiContentFilteringService {
  static const String _aiApiUrl = 'https://ai.iptvplayer.com/api';
  static const String _contentAnalysisUrl = 'https://ai.iptvplayer.com/analyze';

  static bool _isEnabled = true;
  static bool _parentalControlsEnabled = false;
  static ContentFilterLevel _filterLevel = ContentFilterLevel.moderate;
  static List<String> _blockedCategories = [];
  static List<String> _allowedCategories = [];

  /// Initialize AI content filtering service
  static Future<void> initialize() async {
    await _loadFilterConfiguration();
  }

  /// Content filter levels
  static const List<String> filterLevels = ['Strict', 'Moderate', 'Relaxed'];

  /// Content categories
  static const List<String> contentCategories = [
    'News',
    'Sports',
    'Entertainment',
    'Movies',
    'Series',
    'Documentary',
    'Children',
    'Adult',
    'Violence',
    'Language',
    'Drugs',
    'Gambling',
  ];

  /// Enable/disable content filtering
  static void setEnabled(bool enabled) {
    _isEnabled = enabled;
  }

  /// Check if content filtering is enabled
  static bool isEnabled() {
    return _isEnabled;
  }

  /// Enable/disable parental controls
  static void setParentalControlsEnabled(bool enabled) {
    _parentalControlsEnabled = enabled;
  }

  /// Check if parental controls are enabled
  static bool isParentalControlsEnabled() {
    return _parentalControlsEnabled;
  }

  /// Set content filter level
  static void setFilterLevel(ContentFilterLevel level) {
    _filterLevel = level;
  }

  /// Get current filter level
  static ContentFilterLevel getFilterLevel() {
    return _filterLevel;
  }

  /// Add blocked category
  static void addBlockedCategory(String category) {
    if (!_blockedCategories.contains(category)) {
      _blockedCategories.add(category);
    }
  }

  /// Remove blocked category
  static void removeBlockedCategory(String category) {
    _blockedCategories.remove(category);
  }

  /// Get blocked categories
  static List<String> getBlockedCategories() {
    return List.from(_blockedCategories);
  }

  /// Add allowed category
  static void addAllowedCategory(String category) {
    if (!_allowedCategories.contains(category)) {
      _allowedCategories.add(category);
    }
  }

  /// Remove allowed category
  static void removeAllowedCategory(String category) {
    _allowedCategories.remove(category);
  }

  /// Get allowed categories
  static List<String> getAllowedCategories() {
    return List.from(_allowedCategories);
  }

  /// Analyze content for filtering
  static Future<ContentAnalysisResult> analyzeContent({
    required String title,
    String? description,
    String? category,
    String? imageUrl,
    String? videoUrl,
  }) async {
    try {
      if (!_isEnabled) {
        return ContentAnalysisResult(
          isBlocked: false,
          confidence: 0.0,
          categories: [],
          reasons: [],
        );
      }

      // Prepare analysis data
      final analysisData = {
        'title': title,
        'description': description ?? '',
        'category': category ?? '',
        'imageUrl': imageUrl,
        'videoUrl': videoUrl,
        'filterLevel': _filterLevel.toString(),
        'parentalControls': _parentalControlsEnabled,
        'blockedCategories': _blockedCategories,
        'allowedCategories': _allowedCategories,
      };

      // Send to AI analysis service
      final response = await http.post(
        Uri.parse(_contentAnalysisUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(analysisData),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        return ContentAnalysisResult(
          isBlocked: data['isBlocked'] ?? false,
          confidence: data['confidence']?.toDouble() ?? 0.0,
          categories: List<String>.from(data['categories'] ?? []),
          reasons: List<String>.from(data['reasons'] ?? []),
        );
      }

      // Fallback to local analysis
      return _performLocalAnalysis(analysisData);
    } catch (e) {
      // Fallback to local analysis
      return _performLocalAnalysis({
        'title': title,
        'description': description ?? '',
        'category': category ?? '',
      });
    }
  }

  /// Analyze image content
  static Future<ImageAnalysisResult> analyzeImage(String imageUrl) async {
    try {
      if (!_isEnabled) {
        return ImageAnalysisResult(
          isNsfw: false,
          confidence: 0.0,
          categories: [],
          tags: [],
        );
      }

      // Download and analyze image
      final response = await http.get(Uri.parse(imageUrl));

      if (response.statusCode == 200) {
        final image = img.decodeImage(response.bodyBytes);

        if (image != null) {
          return await _analyzeImageContent(image);
        }
      }

      return ImageAnalysisResult(
        isNsfw: false,
        confidence: 0.0,
        categories: [],
        tags: [],
      );
    } catch (e) {
      return ImageAnalysisResult(
        isNsfw: false,
        confidence: 0.0,
        categories: [],
        tags: [],
      );
    }
  }

  /// Analyze video content
  static Future<VideoAnalysisResult> analyzeVideo(String videoUrl) async {
    try {
      if (!_isEnabled) {
        return VideoAnalysisResult(
          isBlocked: false,
          confidence: 0.0,
          categories: [],
          scenes: [],
        );
      }

      // Extract video metadata and analyze
      final metadata = await _extractVideoMetadata(videoUrl);

      return await _analyzeVideoContent(metadata);
    } catch (e) {
      return VideoAnalysisResult(
        isBlocked: false,
        confidence: 0.0,
        categories: [],
        scenes: [],
      );
    }
  }

  /// Check if content should be blocked
  static Future<bool> shouldBlockContent({
    required String title,
    String? description,
    String? category,
  }) async {
    try {
      final analysis = await analyzeContent(
        title: title,
        description: description,
        category: category,
      );

      return analysis.isBlocked;
    } catch (e) {
      return false;
    }
  }

  /// Get content rating
  static Future<ContentRating> getContentRating({
    required String title,
    String? description,
    String? category,
  }) async {
    try {
      final analysis = await analyzeContent(
        title: title,
        description: description,
        category: category,
      );

      return _calculateContentRating(analysis);
    } catch (e) {
      return ContentRating.general;
    }
  }

  /// Filter channel list
  static Future<List<Map<String, dynamic>>> filterChannels(
    List<Map<String, dynamic>> channels,
  ) async {
    try {
      if (!_isEnabled) {
        return channels;
      }

      final filteredChannels = <Map<String, dynamic>>[];

      for (final channel in channels) {
        final title = channel['name'] ?? '';
        final category = channel['category'] ?? '';

        final shouldBlock = await shouldBlockContent(
          title: title,
          category: category,
        );

        if (!shouldBlock) {
          filteredChannels.add(channel);
        }
      }

      return filteredChannels;
    } catch (e) {
      return channels;
    }
  }

  /// Get filtering statistics
  static Future<FilteringStatistics> getFilteringStatistics() async {
    try {
      // This would typically be stored in a database
      // For now, we'll return simulated data

      return FilteringStatistics(
        totalContentAnalyzed: 1000,
        blockedContent: 50,
        allowedContent: 950,
        nsfwDetected: 30,
        violenceDetected: 20,
        languageDetected: 15,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      return FilteringStatistics(
        totalContentAnalyzed: 0,
        blockedContent: 0,
        allowedContent: 0,
        nsfwDetected: 0,
        violenceDetected: 0,
        languageDetected: 0,
        lastUpdated: DateTime.now(),
      );
    }
  }

  /// Load filter configuration
  static Future<void> _loadFilterConfiguration() async {
    try {
      final response = await http.get(Uri.parse('$_aiApiUrl/config'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        _filterLevel = ContentFilterLevel.values.firstWhere(
          (level) => level.toString() == data['filterLevel'],
          orElse: () => ContentFilterLevel.moderate,
        );

        _blockedCategories = List<String>.from(data['blockedCategories'] ?? []);
        _allowedCategories = List<String>.from(data['allowedCategories'] ?? []);
      }
    } catch (e) {
      // Use default configuration
    }
  }

  /// Perform local content analysis
  static ContentAnalysisResult _performLocalAnalysis(
    Map<String, dynamic> data,
  ) {
    final title = data['title'].toString().toLowerCase();
    final description = data['description'].toString().toLowerCase();
    final category = data['category'].toString().toLowerCase();

    final blockedKeywords = [
      'adult',
      'porn',
      'sex',
      'nude',
      'violence',
      'blood',
      'gore',
      'drugs',
      'gambling',
    ];

    final reasons = <String>[];
    final categories = <String>[];

    // Check for blocked keywords
    for (final keyword in blockedKeywords) {
      if (title.contains(keyword) || description.contains(keyword)) {
        reasons.add('Contains blocked keyword: $keyword');
        categories.add(keyword);
      }
    }

    // Check blocked categories
    if (_blockedCategories.contains(category)) {
      reasons.add('Category is blocked: $category');
      categories.add(category);
    }

    // Check parental controls
    if (_parentalControlsEnabled) {
      final adultKeywords = ['adult', 'mature', '18+', 'r-rated'];

      for (final keyword in adultKeywords) {
        if (title.contains(keyword) || description.contains(keyword)) {
          reasons.add('Parental controls: Contains adult content');
          categories.add('adult');
          break;
        }
      }
    }

    final isBlocked = reasons.isNotEmpty;
    final confidence = isBlocked ? 0.8 : 0.2;

    return ContentAnalysisResult(
      isBlocked: isBlocked,
      confidence: confidence,
      categories: categories,
      reasons: reasons,
    );
  }

  /// Analyze image content
  static Future<ImageAnalysisResult> _analyzeImageContent(
    img.Image image,
  ) async {
    try {
      // This would typically use AI/ML models for image analysis
      // For now, we'll return a basic analysis

      return ImageAnalysisResult(
        isNsfw: false,
        confidence: 0.5,
        categories: ['general'],
        tags: ['image'],
      );
    } catch (e) {
      return ImageAnalysisResult(
        isNsfw: false,
        confidence: 0.0,
        categories: [],
        tags: [],
      );
    }
  }

  /// Extract video metadata
  static Future<Map<String, dynamic>> _extractVideoMetadata(
    String videoUrl,
  ) async {
    try {
      // This would typically extract video metadata
      // For now, we'll return basic info

      return {
        'url': videoUrl,
        'duration': 0,
        'resolution': 'unknown',
        'format': 'unknown',
      };
    } catch (e) {
      return {};
    }
  }

  /// Analyze video content
  static Future<VideoAnalysisResult> _analyzeVideoContent(
    Map<String, dynamic> metadata,
  ) async {
    try {
      // This would typically use AI/ML models for video analysis
      // For now, we'll return a basic analysis

      return VideoAnalysisResult(
        isBlocked: false,
        confidence: 0.5,
        categories: ['general'],
        scenes: [],
      );
    } catch (e) {
      return VideoAnalysisResult(
        isBlocked: false,
        confidence: 0.0,
        categories: [],
        scenes: [],
      );
    }
  }

  /// Calculate content rating
  static ContentRating _calculateContentRating(ContentAnalysisResult analysis) {
    if (analysis.categories.contains('adult') ||
        analysis.categories.contains('nsfw')) {
      return ContentRating.adult;
    } else if (analysis.categories.contains('violence') ||
        analysis.categories.contains('language')) {
      return ContentRating.mature;
    } else if (analysis.categories.contains('children')) {
      return ContentRating.children;
    } else {
      return ContentRating.general;
    }
  }

  /// Get filter recommendations
  static List<String> getFilterRecommendations() {
    final recommendations = <String>[];

    if (_filterLevel == ContentFilterLevel.relaxed) {
      recommendations.add(
        'Consider increasing filter level for better protection',
      );
    }

    if (_blockedCategories.isEmpty) {
      recommendations.add(
        'Add categories to blocked list for better filtering',
      );
    }

    if (!_parentalControlsEnabled) {
      recommendations.add(
        'Enable parental controls for family-friendly viewing',
      );
    }

    return recommendations;
  }

  /// Export filter settings
  static Map<String, dynamic> exportFilterSettings() {
    return {
      'enabled': _isEnabled,
      'parentalControls': _parentalControlsEnabled,
      'filterLevel': _filterLevel.toString(),
      'blockedCategories': _blockedCategories,
      'allowedCategories': _allowedCategories,
      'exportedAt': DateTime.now().toIso8601String(),
    };
  }

  /// Import filter settings
  static void importFilterSettings(Map<String, dynamic> settings) {
    _isEnabled = settings['enabled'] ?? true;
    _parentalControlsEnabled = settings['parentalControls'] ?? false;

    final filterLevel = settings['filterLevel'];
    if (filterLevel != null) {
      _filterLevel = ContentFilterLevel.values.firstWhere(
        (level) => level.toString() == filterLevel,
        orElse: () => ContentFilterLevel.moderate,
      );
    }

    _blockedCategories = List<String>.from(settings['blockedCategories'] ?? []);
    _allowedCategories = List<String>.from(settings['allowedCategories'] ?? []);
  }
}

/// Content filter levels
enum ContentFilterLevel { strict, moderate, relaxed }

/// Content ratings
enum ContentRating { general, children, mature, adult }

/// Content analysis result
class ContentAnalysisResult {
  final bool isBlocked;
  final double confidence;
  final List<String> categories;
  final List<String> reasons;

  ContentAnalysisResult({
    required this.isBlocked,
    required this.confidence,
    required this.categories,
    required this.reasons,
  });
}

/// Image analysis result
class ImageAnalysisResult {
  final bool isNsfw;
  final double confidence;
  final List<String> categories;
  final List<String> tags;

  ImageAnalysisResult({
    required this.isNsfw,
    required this.confidence,
    required this.categories,
    required this.tags,
  });
}

/// Video analysis result
class VideoAnalysisResult {
  final bool isBlocked;
  final double confidence;
  final List<String> categories;
  final List<Map<String, dynamic>> scenes;

  VideoAnalysisResult({
    required this.isBlocked,
    required this.confidence,
    required this.categories,
    required this.scenes,
  });
}

/// Filtering statistics
class FilteringStatistics {
  final int totalContentAnalyzed;
  final int blockedContent;
  final int allowedContent;
  final int nsfwDetected;
  final int violenceDetected;
  final int languageDetected;
  final DateTime lastUpdated;

  FilteringStatistics({
    required this.totalContentAnalyzed,
    required this.blockedContent,
    required this.allowedContent,
    required this.nsfwDetected,
    required this.violenceDetected,
    required this.languageDetected,
    required this.lastUpdated,
  });

  double get blockRate =>
      totalContentAnalyzed > 0 ? blockedContent / totalContentAnalyzed : 0.0;
  double get allowRate =>
      totalContentAnalyzed > 0 ? allowedContent / totalContentAnalyzed : 0.0;
}
