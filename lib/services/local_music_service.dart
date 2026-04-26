import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:file_picker/file_picker.dart';
import '../models.dart';

class LocalMusicService {
  static List<Track> _localTracks = [];
  static bool _isScanning = false;
  static String? _scanError;

  /// Get cached local tracks
  static List<Track> get localTracks => _localTracks;
  
  /// Check if currently scanning
  static bool get isScanning => _isScanning;
  
  /// Get scan error if any
  static String? get scanError => _scanError;

  /// Request storage permissions
  static Future<bool> requestPermissions() async {
    try {
      if (Platform.isAndroid) {
        // For Android 13+ (API 33+), use more specific permissions
        var status = await Permission.audio.request();
        if (status.isDenied) {
          status = await Permission.storage.request();
        }
        if (status.isDenied) {
          status = await Permission.manageExternalStorage.request();
        }
        return status.isGranted;
      } else if (Platform.isIOS) {
        var status = await Permission.mediaLibrary.request();
        return status.isGranted;
      } else {
        // For Windows/Desktop, no permissions needed
        return true;
      }
    } catch (e) {
      debugPrint('Permission request error: $e');
      return false;
    }
  }

  /// Scan for local MP3 files
  static Future<List<Track>> scanLocalMusic() async {
    if (_isScanning) return _localTracks;
    
    _isScanning = true;
    _scanError = null;
    debugPrint('🎵 Starting local music scan...');

    try {
      List<Track> foundTracks = [];

      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        // Desktop: Scan common music directories
        foundTracks = await _scanDesktopDirectories();
      } else {
        // Mobile: Use file picker or audio query
        foundTracks = await _scanMobileMusic();
      }

      _localTracks = foundTracks;
      debugPrint('✅ Found ${foundTracks.length} local music files');
      return foundTracks;
    } catch (e) {
      _scanError = e.toString();
      debugPrint('❌ Local music scan error: $e');
      return [];
    } finally {
      _isScanning = false;
    }
  }

  /// Scan desktop directories for music files
  static Future<List<Track>> _scanDesktopDirectories() async {
    List<Track> tracks = [];
    
    try {
      // Get common music directories
      List<Directory> musicDirs = [];
      
      if (Platform.isWindows) {
        // Windows music directories
        final userProfile = Platform.environment['USERPROFILE'];
        if (userProfile != null) {
          musicDirs.addAll([
            Directory('$userProfile\\Music'),
            Directory('$userProfile\\Downloads'),
            Directory('$userProfile\\Desktop'),
          ]);
        }
      } else if (Platform.isMacOS) {
        // macOS music directories
        final home = Platform.environment['HOME'];
        if (home != null) {
          musicDirs.addAll([
            Directory('$home/Music'),
            Directory('$home/Downloads'),
            Directory('$home/Desktop'),
          ]);
        }
      } else if (Platform.isLinux) {
        // Linux music directories
        final home = Platform.environment['HOME'];
        if (home != null) {
          musicDirs.addAll([
            Directory('$home/Music'),
            Directory('$home/Downloads'),
            Directory('$home/Desktop'),
          ]);
        }
      }

      // Scan each directory
      for (final dir in musicDirs) {
        if (await dir.exists()) {
          debugPrint('📁 Scanning directory: ${dir.path}');
          final dirTracks = await _scanDirectory(dir);
          tracks.addAll(dirTracks);
        }
      }
    } catch (e) {
      debugPrint('Error scanning desktop directories: $e');
    }

    return tracks;
  }

  /// Scan mobile music using file picker
  static Future<List<Track>> _scanMobileMusic() async {
    List<Track> tracks = [];
    
    try {
      // Request permissions first
      final hasPermission = await requestPermissions();
      if (!hasPermission) {
        throw Exception('Storage permission denied');
      }

      // Use file picker to let user select music files
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: true,
      );

      if (result != null) {
        for (final file in result.files) {
          if (file.path != null) {
            final track = await _createTrackFromFile(File(file.path!));
            if (track != null) {
              tracks.add(track);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error scanning mobile music: $e');
    }

    return tracks;
  }

  /// Scan a directory recursively for audio files
  static Future<List<Track>> _scanDirectory(Directory dir) async {
    List<Track> tracks = [];
    
    try {
      await for (final entity in dir.list(recursive: true)) {
        if (entity is File) {
          final extension = entity.path.toLowerCase().split('.').last;
          if (['mp3', 'wav', 'flac', 'm4a', 'aac', 'ogg'].contains(extension)) {
            final track = await _createTrackFromFile(entity);
            if (track != null) {
              tracks.add(track);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error scanning directory ${dir.path}: $e');
    }

    return tracks;
  }

  /// Create a Track object from a file
  static Future<Track?> _createTrackFromFile(File file) async {
    try {
      final fileName = file.path.split(Platform.pathSeparator).last;
      final nameWithoutExtension = fileName.split('.').first;
      
      // Try to parse artist and title from filename
      String title = nameWithoutExtension;
      String artist = 'Unknown Artist';
      
      // Common patterns: "Artist - Title" or "Title - Artist"
      if (nameWithoutExtension.contains(' - ')) {
        final parts = nameWithoutExtension.split(' - ');
        if (parts.length >= 2) {
          artist = parts[0].trim();
          title = parts[1].trim();
        }
      }

      // Get file size for duration estimation (rough)
      final fileStat = await file.stat();
      final fileSizeMB = fileStat.size / (1024 * 1024);
      final estimatedDurationMinutes = (fileSizeMB / 1.2).round(); // Rough estimate
      final duration = '${estimatedDurationMinutes ~/ 60}:${(estimatedDurationMinutes % 60).toString().padLeft(2, '0')}';

      return Track(
        title: title,
        artist: artist,
        duration: duration,
        audioUrl: file.path,
        coverColors: const [Color(0xFF4CAF50), Color(0xFF2E7D32)], // Green for local files
        plays: 'Local File',
        dateAdded: _formatDate(fileStat.modified),
      );
    } catch (e) {
      debugPrint('Error creating track from file ${file.path}: $e');
      return null;
    }
  }

  /// Format date for display
  static String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;
    
    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if (difference < 7) {
      return '$difference days ago';
    } else if (difference < 30) {
      final weeks = (difference / 7).round();
      return '$weeks week${weeks > 1 ? 's' : ''} ago';
    } else {
      final months = (difference / 30).round();
      return '$months month${months > 1 ? 's' : ''} ago';
    }
  }

  /// Open file picker to add music files
  static Future<List<Track>> pickMusicFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: true,
      );

      if (result != null) {
        List<Track> newTracks = [];
        for (final file in result.files) {
          if (file.path != null) {
            final track = await _createTrackFromFile(File(file.path!));
            if (track != null) {
              newTracks.add(track);
              // Add to cached tracks
              if (!_localTracks.any((t) => t.audioUrl == track.audioUrl)) {
                _localTracks.add(track);
              }
            }
          }
        }
        return newTracks;
      }
    } catch (e) {
      debugPrint('Error picking music files: $e');
    }
    
    return [];
  }

  /// Clear cached local tracks
  static void clearCache() {
    _localTracks.clear();
    _scanError = null;
  }

  /// Search local tracks
  static List<Track> searchLocal(String query) {
    if (query.isEmpty) return _localTracks;
    
    final lowerQuery = query.toLowerCase();
    return _localTracks.where((track) {
      return track.title.toLowerCase().contains(lowerQuery) ||
             track.artist.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}