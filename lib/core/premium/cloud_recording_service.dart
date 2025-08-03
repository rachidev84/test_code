import 'dart:convert';
import 'package:http/http.dart' as http;
// import 'package:google_sign_in/google_sign_in.dart';

class CloudRecordingService {
  // static const String _googleDriveScope =
  //     'https://www.googleapis.com/auth/drive.file';

  // static GoogleSignIn? _googleSignIn;
  static String? _currentProvider;

  /// Initialize cloud recording service
  static Future<void> initialize() async {
    // _googleSignIn = GoogleSignIn.standard();
  }

  /// Available cloud providers
  static const List<String> availableProviders = ['Google Drive'];

  /// Authenticate with Google Drive
  static Future<bool> authenticateGoogleDrive() async {
    try {
      // final account = await _googleSignIn?.signIn();
      // if (account != null) {
      //   _currentProvider = 'Google Drive';
      //   return true;
      // }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Get current authentication status
  static Future<CloudAuthStatus> getAuthStatus() async {
    if (_currentProvider == null) {
      return CloudAuthStatus.notAuthenticated;
    }

    try {
      if (_currentProvider == 'Google Drive') {
        // final account = await _googleSignIn?.signInSilently();
        // return account != null
        //     ? CloudAuthStatus.authenticated
        //     : CloudAuthStatus.notAuthenticated;
        return CloudAuthStatus.notAuthenticated;
      }
    } catch (e) {
      return CloudAuthStatus.error;
    }

    return CloudAuthStatus.notAuthenticated;
  }

  /// Record a program to cloud storage
  static Future<CloudRecordingResult> recordProgram({
    required String programTitle,
    required String streamUrl,
    required DateTime startTime,
    required Duration duration,
    required String provider,
  }) async {
    try {
      // Validate authentication
      final authStatus = await getAuthStatus();
      if (authStatus != CloudAuthStatus.authenticated) {
        return CloudRecordingResult(
          success: false,
          error: 'Not authenticated with $provider',
        );
      }

      // Create recording metadata
      final metadata = {
        'title': programTitle,
        'startTime': startTime.toIso8601String(),
        'duration': duration.inSeconds,
        'provider': provider,
        'createdAt': DateTime.now().toIso8601String(),
      };

      if (provider == 'Google Drive') {
        return await _recordToGoogleDrive(streamUrl, metadata);
      }

      return CloudRecordingResult(
        success: false,
        error: 'Unsupported provider: $provider',
      );
    } catch (e) {
      return CloudRecordingResult(
        success: false,
        error: 'Recording failed: ${e.toString()}',
      );
    }
  }

  /// Record to Google Drive
  static Future<CloudRecordingResult> _recordToGoogleDrive(
    String streamUrl,
    Map<String, dynamic> metadata,
  ) async {
    try {
      // final account = await _googleSignIn?.signInSilently();
      // if (account == null) {
      //   return CloudRecordingResult(
      //     success: false,
      //     error: 'Google Drive authentication failed',
      //   );
      // }

      // Get authentication headers
      // final auth = await account.authentication;
      // final headers = {
      //   'Authorization': 'Bearer ${auth.accessToken}',
      //   'Content-Type': 'application/json',
      // };

      // Create file metadata
      final fileName =
          '${metadata['title']}_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final fileMetadata = {
        'name': fileName,
        'description': jsonEncode(metadata),
        'parents': ['root'],
      };

      // Create file in Google Drive
      final response = await http.post(
        Uri.parse(
          'https://www.googleapis.com/upload/drive/v3/files?uploadType=multipart',
        ),
        // headers: headers,
        body: jsonEncode(fileMetadata),
      );

      if (response.statusCode == 200) {
        final fileData = jsonDecode(response.body);
        return CloudRecordingResult(
          success: true,
          fileId: fileData['id'],
          fileName: fileName,
          fileUrl: fileData['webViewLink'],
        );
      } else {
        return CloudRecordingResult(
          success: false,
          error: 'Failed to create file: ${response.statusCode}',
        );
      }
    } catch (e) {
      return CloudRecordingResult(
        success: false,
        error: 'Google Drive recording failed: ${e.toString()}',
      );
    }
  }

  /// Get recording list
  static Future<List<CloudRecording>> getRecordings() async {
    try {
      final authStatus = await getAuthStatus();
      if (authStatus != CloudAuthStatus.authenticated) {
        return [];
      }

      if (_currentProvider == 'Google Drive') {
        return await _getGoogleDriveRecordings();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  /// Get recordings from Google Drive
  static Future<List<CloudRecording>> _getGoogleDriveRecordings() async {
    try {
      // final account = await _googleSignIn?.signInSilently();
      // if (account == null) return [];

      // final auth = await account.authentication;
      // final headers = {
      //   'Authorization': 'Bearer ${auth.accessToken}',
      // };

      final response = await http.get(
        Uri.parse('https://www.googleapis.com/drive/v3/files?q=trashed=false'),
        // headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final files = data['files'] as List;

        return files.map((file) {
          final metadata = file['description'] != null
              ? jsonDecode(file['description'])
              : <String, dynamic>{};

          return CloudRecording(
            id: file['id'],
            title: metadata['title'] ?? file['name'],
            fileName: file['name'],
            fileUrl: file['webViewLink'],
            createdAt:
                DateTime.tryParse(metadata['createdAt'] ?? '') ??
                DateTime.now(),
            duration: Duration(seconds: metadata['duration'] ?? 0),
            provider: 'Google Drive',
          );
        }).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  /// Delete a recording
  static Future<bool> deleteRecording(String recordingId) async {
    try {
      final authStatus = await getAuthStatus();
      if (authStatus != CloudAuthStatus.authenticated) {
        return false;
      }

      if (_currentProvider == 'Google Drive') {
        return await _deleteGoogleDriveRecording(recordingId);
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Delete recording from Google Drive
  static Future<bool> _deleteGoogleDriveRecording(String fileId) async {
    try {
      // final account = await _googleSignIn?.signInSilently();
      // if (account == null) return false;

      // final auth = await account.authentication;
      // final headers = {
      //   'Authorization': 'Bearer ${auth.accessToken}',
      // };

      final response = await http.delete(
        Uri.parse('https://www.googleapis.com/drive/v3/files/$fileId'),
        // headers: headers,
      );

      return response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  /// Get storage usage
  static Future<StorageUsage> getStorageUsage() async {
    try {
      final authStatus = await getAuthStatus();
      if (authStatus != CloudAuthStatus.authenticated) {
        return StorageUsage(used: 0, total: 0, available: 0);
      }

      if (_currentProvider == 'Google Drive') {
        return await _getGoogleDriveStorageUsage();
      }

      return StorageUsage(used: 0, total: 0, available: 0);
    } catch (e) {
      return StorageUsage(used: 0, total: 0, available: 0);
    }
  }

  /// Get Google Drive storage usage
  static Future<StorageUsage> _getGoogleDriveStorageUsage() async {
    try {
      // final account = await _googleSignIn?.signInSilently();
      // if (account == null) {
      //   return StorageUsage(used: 0, total: 0, available: 0);
      // }

      // final auth = await account.authentication;
      // final headers = {
      //   'Authorization': 'Bearer ${auth.accessToken}',
      // };

      final response = await http.get(
        Uri.parse(
          'https://www.googleapis.com/drive/v3/about?fields=storageQuota',
        ),
        // headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final quota = data['storageQuota'];

        final used = quota['usage'] ?? 0;
        final total = quota['limit'] ?? 0;
        final available = total - used;

        return StorageUsage(used: used, total: total, available: available);
      }

      return StorageUsage(used: 0, total: 0, available: 0);
    } catch (e) {
      return StorageUsage(used: 0, total: 0, available: 0);
    }
  }

  /// Sign out
  static Future<void> signOut() async {
    // await _googleSignIn?.signOut();
    _currentProvider = null;
  }
}

/// Cloud authentication status
enum CloudAuthStatus { notAuthenticated, authenticated, error }

/// Cloud recording result
class CloudRecordingResult {
  final bool success;
  final String? error;
  final String? fileId;
  final String? fileName;
  final String? fileUrl;

  CloudRecordingResult({
    required this.success,
    this.error,
    this.fileId,
    this.fileName,
    this.fileUrl,
  });
}

/// Cloud recording metadata
class CloudRecording {
  final String id;
  final String title;
  final String fileName;
  final String fileUrl;
  final DateTime createdAt;
  final Duration duration;
  final String provider;

  CloudRecording({
    required this.id,
    required this.title,
    required this.fileName,
    required this.fileUrl,
    required this.createdAt,
    required this.duration,
    required this.provider,
  });
}

/// Storage usage information
class StorageUsage {
  final int used;
  final int total;
  final int available;

  StorageUsage({
    required this.used,
    required this.total,
    required this.available,
  });

  double get usagePercentage => total > 0 ? (used / total) * 100 : 0;
}
