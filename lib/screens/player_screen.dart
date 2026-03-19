import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/surah.dart';
import '../providers/audio_provider.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioProvider>(
      builder: (context, audioProvider, child) {
        final surah = audioProvider.currentSurah;
        
        if (surah == null) {
          Navigator.pop(context);
          return const SizedBox.shrink();
        }

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.teal.shade800,
                  Colors.teal.shade600,
                  Colors.teal.shade400,
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildAppBar(context, audioProvider),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 20),
                          _buildSurahInfo(surah, audioProvider),
                          const SizedBox(height: 40),
                          _buildProgressSlider(audioProvider),
                          _buildTimeLabels(audioProvider),
                          const SizedBox(height: 20),
                          _buildMainControls(audioProvider),
                          const SizedBox(height: 30),
                          _buildExtraControls(audioProvider),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context, AudioProvider audioProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 32),
            onPressed: () => Navigator.pop(context),
          ),
          const Spacer(),
          Column(
            children: [
              Text(
                'يتم الاستماع من',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
              const Text(
                'القرآن الكريم',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Amiri',
                ),
              ),
            ],
          ),
          const Spacer(),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildSurahInfo(Surah surah, AudioProvider audioProvider) {
    return Column(
      children: [
        Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(100),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(80),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _convertToArabicNumber(surah.number),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      surah.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'Amiri',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        Text(
          surah.name,
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: 'Amiri',
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${surah.englishName} • ${surah.versesCount} آية • ${surah.revelationType}',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.person, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              const Text(
                'الشيخ محمد صديق المنشاوي',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSlider(AudioProvider audioProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: SliderTheme(
        data: SliderThemeData(
          trackHeight: 4,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
          activeTrackColor: Colors.white,
          inactiveTrackColor: Colors.white.withOpacity(0.3),
          thumbColor: Colors.white,
          overlayColor: Colors.white.withOpacity(0.3),
        ),
        child: Slider(
          value: audioProvider.duration.inMilliseconds > 0
              ? audioProvider.position.inMilliseconds.toDouble()
              : 0,
          min: 0,
          max: audioProvider.duration.inMilliseconds.toDouble(),
          onChanged: (value) {
            audioProvider.seek(Duration(milliseconds: value.toInt()));
          },
        ),
      ),
    );
  }

  Widget _buildTimeLabels(AudioProvider audioProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _formatDuration(audioProvider.position),
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
            ),
          ),
          Text(
            _formatDuration(audioProvider.duration),
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainControls(AudioProvider audioProvider) {
    final isLoading = audioProvider.playerState == AppPlayerState.loading;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(
            audioProvider.isRepeatEnabled ? Icons.repeat_one : Icons.repeat,
            color: audioProvider.isRepeatEnabled ? Colors.amber : Colors.white70,
            size: 28,
          ),
          onPressed: audioProvider.toggleRepeat,
        ),
        const SizedBox(width: 20),
        IconButton(
          icon: const Icon(Icons.replay_10, color: Colors.white, size: 36),
          onPressed: () {
            final newPosition = audioProvider.position - const Duration(seconds: 10);
            audioProvider.seek(newPosition.isNegative ? Duration.zero : newPosition);
          },
        ),
        const SizedBox(width: 20),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
                  ),
                )
              : IconButton(
                  icon: Icon(
                    audioProvider.playerState == AppPlayerState.playing
                        ? Icons.pause
                        : Icons.play_arrow_rounded,
                    color: Colors.teal.shade700,
                    size: 40,
                  ),
                  onPressed: () {
                    if (audioProvider.playerState == AppPlayerState.playing) {
                      audioProvider.pause();
                    } else {
                      audioProvider.resume();
                    }
                  },
                ),
        ),
        const SizedBox(width: 20),
        IconButton(
          icon: const Icon(Icons.forward_10, color: Colors.white, size: 36),
          onPressed: () {
            final newPosition = audioProvider.position + const Duration(seconds: 10);
            if (newPosition < audioProvider.duration) {
              audioProvider.seek(newPosition);
            }
          },
        ),
        const SizedBox(width: 20),
        IconButton(
          icon: const Icon(Icons.stop, color: Colors.white70, size: 28),
          onPressed: audioProvider.stop,
        ),
      ],
    );
  }

  Widget _buildExtraControls(AudioProvider audioProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildSpeedControl(audioProvider),
          _buildVolumeControl(audioProvider),
        ],
      ),
    );
  }

  Widget _buildSpeedControl(AudioProvider audioProvider) {
    return Column(
      children: [
        const Icon(Icons.speed, color: Colors.white70, size: 24),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: DropdownButton<double>(
            value: audioProvider.speed,
            dropdownColor: Colors.teal.shade700,
            underline: const SizedBox(),
            icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            items: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]
                .map((speed) => DropdownMenuItem(
                      value: speed,
                      child: Text('${speed}x'),
                    ))
                .toList(),
            onChanged: (speed) {
              if (speed != null) {
                audioProvider.setSpeed(speed);
              }
            },
          ),
        ),
        const Text(
          'السرعة',
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildVolumeControl(AudioProvider audioProvider) {
    return Column(
      children: [
        Icon(
          audioProvider.volume > 0.5 
              ? Icons.volume_up 
              : audioProvider.volume > 0 
                  ? Icons.volume_down 
                  : Icons.volume_off,
          color: Colors.white70,
          size: 24,
        ),
        const SizedBox(height: 8),
        Container(
          width: 120,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              activeTrackColor: Colors.white,
              inactiveTrackColor: Colors.white.withOpacity(0.3),
              thumbColor: Colors.white,
            ),
            child: Slider(
              value: audioProvider.volume,
              min: 0,
              max: 1,
              onChanged: audioProvider.setVolume,
            ),
          ),
        ),
        const Text(
          'الصوت',
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }

  String _convertToArabicNumber(int number) {
    const arabicNumbers = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().split('').map((d) => arabicNumbers[int.parse(d)]).join();
  }
}
