import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/surah.dart';
import '../providers/audio_provider.dart';

class SurahCard extends StatelessWidget {
  final Surah surah;

  const SurahCard({super.key, required this.surah});

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioProvider>(
      builder: (context, audioProvider, child) {
        final isPlaying = audioProvider.currentSurah?.number == surah.number && 
                          audioProvider.playerState == AppPlayerState.playing;
        final isLoading = audioProvider.currentSurah?.number == surah.number && 
                          audioProvider.playerState == AppPlayerState.loading;
        final downloadService = audioProvider.downloadService;
        final isDownloaded = downloadService.isSurahDownloaded(surah.number);
        final isDownloading = downloadService.isSurahDownloading(surah.number);
        final downloadProgress = downloadService.getDownloadProgress(surah.number);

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
                if (isLoading || isDownloading) return;
                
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
                    const SizedBox(width: 12),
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
                              if (isDownloaded) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.offline_pin, size: 12, color: Colors.green.shade700),
                                      const SizedBox(width: 2),
                                      Text(
                                        'محفوظ',
                                        style: TextStyle(fontSize: 10, color: Colors.green.shade700),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
                          if (isDownloading) ...[
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: downloadProgress,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.teal.shade600),
                              minHeight: 4,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'جاري التحميل... ${(downloadProgress * 100).toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.teal.shade600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildDownloadButton(isDownloaded, isDownloading, downloadProgress, audioProvider),
                    const SizedBox(width: 8),
                    _buildPlayButton(isPlaying, isLoading, isDownloading),
                  ],
                ),
              ),
            ),
          ),
        );
      },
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

  Widget _buildDownloadButton(bool isDownloaded, bool isDownloading, double progress, AudioProvider audioProvider) {
    if (isDownloading) {
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.teal.shade50,
          shape: BoxShape.circle,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.teal.shade600),
                backgroundColor: Colors.teal.shade100,
              ),
            ),
            Icon(
              Icons.downloading,
              color: Colors.teal.shade600,
              size: 16,
            ),
          ],
        ),
      );
    }
    
    return GestureDetector(
      onTap: () async {
        if (isDownloaded) {
          // Show dialog to confirm delete
          // For now, just delete
          await audioProvider.downloadService.deleteSurah(surah);
        } else {
          audioProvider.downloadService.downloadSurah(surah);
        }
      },
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isDownloaded ? Colors.green.shade50 : Colors.grey.shade100,
          shape: BoxShape.circle,
        ),
        child: Icon(
          isDownloaded ? Icons.offline_pin : Icons.download_rounded,
          color: isDownloaded ? Colors.green.shade600 : Colors.grey.shade600,
          size: 22,
        ),
      ),
    );
  }

  Widget _buildPlayButton(bool isPlaying, bool isLoading, bool isDownloading) {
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
