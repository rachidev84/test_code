class ApiConstants {
  // Base URLs
  static const String baseUrl = 'https://api.iptvplayer.com';
  static const String xtreamBaseUrl = 'http://your-xtream-server.com';

  // API Endpoints
  static const String loginEndpoint = '/api/login';
  static const String playlistEndpoint = '/api/playlist';
  static const String epgEndpoint = '/api/epg';
  static const String channelsEndpoint = '/api/channels';
  static const String recordingsEndpoint = '/api/recordings';
  static const String settingsEndpoint = '/api/settings';

  // Xtream Codes API Endpoints
  static const String xtreamLiveCategories =
      '/player_api.php?action=get_live_categories';
  static const String xtreamLiveStreams =
      '/player_api.php?action=get_live_streams';
  static const String xtreamVodCategories =
      '/player_api.php?action=get_vod_categories';
  static const String xtreamVodStreams =
      '/player_api.php?action=get_vod_streams';
  static const String xtreamSeriesCategories =
      '/player_api.php?action=get_series_categories';
  static const String xtreamSeries = '/player_api.php?action=get_series';
  static const String xtreamShortEpg = '/player_api.php?action=get_short_epg';
  static const String xtreamEpg = '/player_api.php?action=get_epg';

  // EPG Sources
  static const List<String> epgSources = [
    'http://epg.example.com/epg.xml',
    'http://another-epg.com/guide.xml',
    'http://iptv-epg.org/guide.xml',
  ];

  // HTTP Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'User-Agent': 'IPTV Player Pro/1.0',
  };

  static const Map<String, String> xtreamHeaders = {
    'Content-Type': 'application/x-www-form-urlencoded',
    'User-Agent': 'IPTV Player Pro/1.0',
  };

  // Request Timeouts
  static const int connectTimeout = 10000; // milliseconds
  static const int receiveTimeout = 30000; // milliseconds
  static const int sendTimeout = 10000; // milliseconds

  // Retry Configuration
  static const int maxRetries = 3;
  static const int retryDelay = 2000; // milliseconds

  // Rate Limiting
  static const int requestsPerMinute = 60;
  static const int requestsPerHour = 1000;

  // Cache Configuration
  static const int cacheExpiryMinutes = 30;
  static const int epgCacheExpiryHours = 6;
  static const int playlistCacheExpiryMinutes = 15;

  // Authentication
  static const String authTokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const int tokenExpiryHours = 24;

  // Error Codes
  static const int successCode = 200;
  static const int unauthorizedCode = 401;
  static const int forbiddenCode = 403;
  static const int notFoundCode = 404;
  static const int serverErrorCode = 500;
  static const int timeoutCode = 408;

  // M3U Playlist Tags
  static const String extm3uTag = '#EXTM3U';
  static const String extinfTag = '#EXTINF';
  static const String extgrpTag = '#EXTGRP';
  static const String extvlcoptTag = '#EXTVLCOPT';
  static const String extm3uVodTag = '#EXTM3U-VOD';

  // EPG XML Tags
  static const String tvTag = 'tv';
  static const String programmeTag = 'programme';
  static const String channelTag = 'channel';
  static const String titleTag = 'title';
  static const String descTag = 'desc';
  static const String categoryTag = 'category';

  // Video Quality Levels
  static const List<String> qualityLevels = [
    'auto',
    '4K',
    '1080p',
    '720p',
    '480p',
    '360p',
    '240p',
  ];

  // Supported Video Formats
  static const List<String> supportedFormats = [
    'm3u8',
    'mp4',
    'avi',
    'mkv',
    'mov',
    'wmv',
    'flv',
  ];

  // Supported Audio Formats
  static const List<String> supportedAudioFormats = [
    'aac',
    'mp3',
    'ac3',
    'dts',
    'wav',
    'ogg',
  ];

  // Supported Subtitle Formats
  static const List<String> supportedSubtitleFormats = [
    'srt',
    'vtt',
    'ass',
    'ssa',
  ];

  // Network Protocols
  static const List<String> supportedProtocols = [
    'http',
    'https',
    'rtsp',
    'rtmp',
    'udp',
    'tcp',
  ];

  // User Agent Strings
  static const String desktopUserAgent = 'IPTV Player Pro/1.0 (Desktop)';
  static const String mobileUserAgent = 'IPTV Player Pro/1.0 (Mobile)';
  static const String tvUserAgent = 'IPTV Player Pro/1.0 (TV)';

  // API Version
  static const String apiVersion = 'v1';
  static const String apiVersionHeader = 'X-API-Version';

  // Feature Flags
  static const String featureCatchup = 'catchup';
  static const String featureRecording = 'recording';
  static const String featureEpg = 'epg';
  static const String featureVpn = 'vpn';
  static const String featureCloud = 'cloud';

  // Analytics Events
  static const String eventStreamStart = 'stream_start';
  static const String eventStreamStop = 'stream_stop';
  static const String eventChannelSwitch = 'channel_switch';
  static const String eventRecordingStart = 'recording_start';
  static const String eventRecordingStop = 'recording_stop';
  static const String eventEpgView = 'epg_view';
  static const String eventSettingsChange = 'settings_change';

  // Performance Metrics
  static const String metricBufferTime = 'buffer_time';
  static const String metricLoadTime = 'load_time';
  static const String metricErrorRate = 'error_rate';
  static const String metricUptime = 'uptime';
  static const String metricBandwidth = 'bandwidth';

  // Security Headers
  static const String securityTokenHeader = 'X-Security-Token';
  static const String deviceIdHeader = 'X-Device-ID';
  static const String appVersionHeader = 'X-App-Version';
  static const String platformHeader = 'X-Platform';

  // Content Types
  static const String contentTypeJson = 'application/json';
  static const String contentTypeXml = 'application/xml';
  static const String contentTypeM3u = 'application/vnd.apple.mpegurl';
  static const String contentTypeMp4 = 'video/mp4';
  static const String contentTypeHls = 'application/x-mpegURL';

  // Compression
  static const String acceptEncoding = 'gzip, deflate, br';
  static const String contentEncoding = 'gzip';

  // CORS Headers
  static const String corsOrigin = '*';
  static const String corsMethods = 'GET, POST, PUT, DELETE, OPTIONS';
  static const String corsHeaders =
      'Content-Type, Authorization, X-API-Version';

  // Pagination
  static const int defaultPageSize = 50;
  static const int maxPageSize = 100;
  static const String pageParam = 'page';
  static const String sizeParam = 'size';

  // Sorting
  static const String sortParam = 'sort';
  static const String orderParam = 'order';
  static const String ascendingOrder = 'asc';
  static const String descendingOrder = 'desc';

  // Filtering
  static const String searchParam = 'search';
  static const String categoryParam = 'category';
  static const String languageParam = 'language';
  static const String qualityParam = 'quality';
  static const String statusParam = 'status';

  // Date Formats
  static const String dateFormat = 'yyyy-MM-dd';
  static const String timeFormat = 'HH:mm:ss';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';
  static const String isoDateFormat = 'yyyy-MM-ddTHH:mm:ssZ';

  // Time Zones
  static const String defaultTimeZone = 'UTC';
  static const String timeZoneParam = 'timezone';

  // Localization
  static const String langParam = 'lang';
  static const String defaultLanguage = 'en';
  static const List<String> supportedLanguages = [
    'en',
    'es',
    'fr',
    'de',
    'it',
    'pt',
    'ru',
    'ar',
    'zh',
    'ja',
    'ko',
  ];
}
