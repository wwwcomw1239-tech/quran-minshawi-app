import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';
import '../models/surah.dart';

class DownloadService extends ChangeNotifier {
  final Dio _dio = Dio();
  
  Map<int, double> _downloadProgress = {};
  Map<int, bool> _isDownloaded = {};
  Set<int> _downloading = {};
  String? _localPath;
  
  Map<int, double> get downloadProgress => _downloadProgress;
  Map<int, bool> get isDownloaded => _isDownloaded;
  Set<int> get downloading => _downloading;
  
  Future<void> init() async {
    final directory = await getApplicationDocumentsDirectory();
    _localPath = '${directory.path}/quran_audio';
    
    final dir = Directory(_localPath!);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    
    await _checkDownloadedSurahs();
  }
  
  Future<void> _checkDownloadedSurahs() async {
    for (final surah in QuranData.surahs) {
      final file = File('$_localPath/${surah.audioUrl}');
      _isDownloaded[surah.number] = await file.exists();
    }
    notifyListeners();
  }
  
  String? getLocalPath() => _localPath;
  
  bool isSurahDownloaded(int surahNumber) {
    return _isDownloaded[surahNumber] ?? false;
  }
  
  bool isSurahDownloading(int surahNumber) {
    return _downloading.contains(surahNumber);
  }
  
  double getDownloadProgress(int surahNumber) {
    return _downloadProgress[surahNumber] ?? 0;
  }
  
  Future<String?> getLocalAudioPath(Surah surah) async {
    if (_localPath == null) {
      await init();
    }
    
    final file = File('$_localPath/${surah.audioUrl}');
    if (await file.exists()) {
      return file.path;
    }
    return null;
  }
  
  Future<bool> downloadSurah(Surah surah) async {
    if (_downloading.contains(surah.number)) return false;
    
    _downloading.add(surah.number);
    _downloadProgress[surah.number] = 0;
    notifyListeners();
    
    try {
      final url = QuranData.getAudioUrl(surah);
      final savePath = '$_localPath/${surah.audioUrl}';
      
      await _dio.download(
        url,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            _downloadProgress[surah.number] = received / total;
            notifyListeners();
          }
        },
      );
      
      _isDownloaded[surah.number] = true;
      _downloadProgress[surah.number] = 1.0;
      _downloading.remove(surah.number);
      notifyListeners();
      
      return true;
    } catch (e) {
      debugPrint('Error downloading surah: $e');
      _downloading.remove(surah.number);
      _downloadProgress[surah.number] = 0;
      notifyListeners();
      return false;
    }
  }
  
  Future<void> deleteSurah(Surah surah) async {
    final file = File('$_localPath/${surah.audioUrl}');
    if (await file.exists()) {
      await file.delete();
      _isDownloaded[surah.number] = false;
      notifyListeners();
    }
  }
  
  Future<void> downloadAllSurahs() async {
    for (final surah in QuranData.surahs) {
      if (!isSurahDownloaded(surah.number)) {
        await downloadSurah(surah);
      }
    }
  }
  
  Future<int> getDownloadedCount() async {
    int count = 0;
    for (final surah in QuranData.surahs) {
      if (isSurahDownloaded(surah.number)) {
        count++;
      }
    }
    return count;
  }
  
  Future<String> getTotalDownloadedSize() async {
    if (_localPath == null) return '0 MB';
    
    final dir = Directory(_localPath!);
    if (!await dir.exists()) return '0 MB';
    
    int totalSize = 0;
    await for (final entity in dir.list()) {
      if (entity is File) {
        totalSize += await entity.length();
      }
    }
    
    if (totalSize < 1024) {
      return '$totalSize B';
    } else if (totalSize < 1024 * 1024) {
      return '${(totalSize / 1024).toStringAsFixed(1)} KB';
    } else if (totalSize < 1024 * 1024 * 1024) {
      return '${(totalSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(totalSize / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }
}
