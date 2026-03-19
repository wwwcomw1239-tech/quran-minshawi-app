import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart' as ap;
import '../models/surah.dart';

enum AppPlayerState { stopped, playing, paused, loading }

class AudioProvider extends ChangeNotifier {
  final ap.AudioPlayer _audioPlayer = ap.AudioPlayer();
  
  Surah? _currentSurah;
  AppPlayerState _playerState = AppPlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  double _volume = 1.0;
  double _speed = 1.0;
  bool _isRepeatEnabled = false;

  Surah? get currentSurah => _currentSurah;
  AppPlayerState get playerState => _playerState;
  Duration get duration => _duration;
  Duration get position => _position;
  double get volume => _volume;
  double get speed => _speed;
  bool get isRepeatEnabled => _isRepeatEnabled;
  double get progress => _duration.inMilliseconds > 0 
      ? _position.inMilliseconds / _duration.inMilliseconds 
      : 0;

  AudioProvider() {
    _initListeners();
  }

  void _initListeners() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      switch (state) {
        case ap.PlayerState.playing:
          _playerState = AppPlayerState.playing;
          break;
        case ap.PlayerState.paused:
          _playerState = AppPlayerState.paused;
          break;
        case ap.PlayerState.stopped:
          _playerState = AppPlayerState.stopped;
          break;
        case ap.PlayerState.completed:
          if (_isRepeatEnabled && _currentSurah != null) {
            playSurah(_currentSurah!);
          } else {
            _playerState = AppPlayerState.stopped;
            _position = Duration.zero;
          }
          break;
        default:
          break;
      }
      notifyListeners();
    });

    _audioPlayer.onDurationChanged.listen((duration) {
      _duration = duration;
      notifyListeners();
    });

    _audioPlayer.onPositionChanged.listen((position) {
      _position = position;
      notifyListeners();
    });
  }

  Future<void> playSurah(Surah surah) async {
    try {
      _playerState = AppPlayerState.loading;
      _currentSurah = surah;
      notifyListeners();

      final url = QuranData.getAudioUrl(surah);
      await _audioPlayer.setPlaybackRate(_speed);
      await _audioPlayer.setVolume(_volume);
      await _audioPlayer.play(ap.UrlSource(url));
      
      _playerState = AppPlayerState.playing;
      notifyListeners();
    } catch (e) {
      _playerState = AppPlayerState.stopped;
      notifyListeners();
      debugPrint('Error playing surah: $e');
    }
  }

  Future<void> pause() async {
    await _audioPlayer.pause();
    _playerState = AppPlayerState.paused;
    notifyListeners();
  }

  Future<void> resume() async {
    await _audioPlayer.resume();
    _playerState = AppPlayerState.playing;
    notifyListeners();
  }

  Future<void> stop() async {
    await _audioPlayer.stop();
    _playerState = AppPlayerState.stopped;
    _position = Duration.zero;
    notifyListeners();
  }

  Future<void> seek(Duration position) async {
    await _audioPlayer.seek(position);
    _position = position;
    notifyListeners();
  }

  void setVolume(double volume) {
    _volume = volume;
    _audioPlayer.setVolume(volume);
    notifyListeners();
  }

  void setSpeed(double speed) {
    _speed = speed;
    _audioPlayer.setPlaybackRate(speed);
    notifyListeners();
  }

  void toggleRepeat() {
    _isRepeatEnabled = !_isRepeatEnabled;
    notifyListeners();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
