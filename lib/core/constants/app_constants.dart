class AppConstants {
  // App Information
  static const String appName = 'IPTV Player Pro';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';

  // API Configuration
  static const int apiTimeoutSeconds = 30;
  static const int maxRetryAttempts = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  // Video Player Configuration
  static const int defaultBufferSize = 10; // seconds
  static const int maxBufferSize = 30; // seconds
  static const int minBufferSize = 1; // seconds

  // EPG Configuration
  static const int defaultEpgUpdateInterval = 6; // hours
  static const int maxEpgDays = 7;
  static const int minEpgDays = 1;

  // Recording Configuration
  static const int maxRecordingDuration = 24; // hours
  static const int minRecordingDuration = 1; // minutes
  static const String recordingFormat = 'mp4';

  // Cache Configuration
  static const int maxCacheSize = 500; // MB
  static const Duration cacheExpiry = Duration(days: 7);

  // Network Configuration
  static const int connectionTimeout = 10000; // milliseconds
  static const int receiveTimeout = 30000; // milliseconds

  // Security Configuration
  static const int maxLoginAttempts = 5;
  static const Duration lockoutDuration = Duration(minutes: 15);

  // UI Configuration
  static const double defaultBorderRadius = 8.0;
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration splashScreenDuration = Duration(seconds: 3);

  // File Paths
  static const String recordingsPath = '/recordings';
  static const String cachePath = '/cache';
  static const String logsPath = '/logs';

  // Database Configuration
  static const String hiveBoxName = 'iptv_player_box';
  static const String settingsBoxName = 'settings_box';
  static const String epgBoxName = 'epg_box';
  static const String recordingsBoxName = 'recordings_box';

  // Error Messages
  static const String networkErrorMessage =
      'Network connection error. Please check your internet connection.';
  static const String serverErrorMessage =
      'Server error. Please try again later.';
  static const String timeoutErrorMessage =
      'Request timeout. Please try again.';
  static const String unknownErrorMessage =
      'An unknown error occurred. Please try again.';

  // Success Messages
  static const String playlistLoadedMessage = 'Playlist loaded successfully';
  static const String epgUpdatedMessage = 'EPG updated successfully';
  static const String recordingStartedMessage =
      'Recording started successfully';
  static const String settingsSavedMessage = 'Settings saved successfully';

  // Validation Messages
  static const String invalidUrlMessage = 'Please enter a valid URL';
  static const String invalidCredentialsMessage =
      'Invalid username or password';
  static const String requiredFieldMessage = 'This field is required';

  // Default Values
  static const String defaultLanguage = 'en';
  static const String defaultTheme = 'dark';
  static const bool defaultAutoUpdate = true;
  static const bool defaultHardwareAcceleration = true;
}
