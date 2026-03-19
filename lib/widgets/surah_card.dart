import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/surah.dart';
import '../providers/audio_provider.dart';

class SurahCard extends StatelessWidget {
  final Surah surah;

  const SurahCard({super.key, required this.surah});

  @override
  Widget build(BuildContext context) {
    final audioProvider = Provider.of<AudioProvider>(context);
    final isPlaying = audioProvider.currentSurah?.number == surah.number && 
                      audioProvider.playerState == AppPlayerState.playing;
    final isLoading = audioProvider.currentSurah?.number == surah.number && 
                      audioProvider.playerState == AppPlayerState.loading;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isPlaying ? Colors.teal.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPlaying ? Colors.teal.shade300 : Colors.grey.shade200,
          width: isPlaying ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            if (isLoading) return;
            
            if (isPlaying) {
              audioProvider.pause();
            } else if (audioProvider.currentSurah?.number == surah.number && 
                       audioProvider.playerState == AppPlayerState.paused) {
              audioProvider.resume();
            } else {
              await audioProvider.playSurah(surah);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildNumberBadge(isPlaying),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            surah.name,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Amiri',
                              color: isPlaying ? Colors.teal.shade700 : Colors.grey.shade800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: surah.revelationType == 'مكية' 
                                  ? Colors.amber.shade100 
                                  : Colors.green.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              surah.revelationType,
                              style: TextStyle(
                                fontSize: 12,
                                color: surah.revelationType == 'مكية' 
                                    ? Colors.amber.shade800 
                                    : Colors.green.shade800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${surah.englishName}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '• ${surah.versesCount} آية',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _buildPlayButton(isPlaying, isLoading, audioProvider),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNumberBadge(bool isPlaying) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        gradient: isPlaying 
            ? LinearGradient(
                colors: [Colors.teal.shade400, Colors.teal.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isPlaying ? null : Colors.teal.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!isPlaying)
            Transform.rotate(
              angle: 0.5,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.teal.shade300, width: 1),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          Text(
            _convertToArabicNumber(surah.number),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isPlaying ? Colors.white : Colors.teal.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayButton(bool isPlaying, bool isLoading, AudioProvider audioProvider) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        gradient: isPlaying || isLoading
            ? LinearGradient(
                colors: [Colors.teal.shade400, Colors.teal.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isPlaying || isLoading ? null : Colors.grey.shade100,
        shape: BoxShape.circle,
      ),
      child: isLoading
          ? const Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Icon(
              isPlaying ? Icons.pause : Icons.play_arrow_rounded,
              color: isPlaying ? Colors.white : Colors.teal.shade600,
              size: 28,
            ),
    );
  }

  String _convertToArabicNumber(int number) {
    const arabicNumbers = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().split('').map((d) => arabicNumbers[int.parse(d)]).join();
  }
}
