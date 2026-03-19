import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/surah.dart';
import '../providers/audio_provider.dart';
import '../widgets/surah_card.dart';
import '../widgets/mini_player.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';
  String? _filterType;
  int _downloadedCount = 0;
  String _totalSize = '0 MB';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateStats();
    });
  }

  Future<void> _updateStats() async {
    final audioProvider = Provider.of<AudioProvider>(context, listen: false);
    final count = await audioProvider.downloadService.getDownloadedCount();
    final size = await audioProvider.downloadService.getTotalDownloadedSize();
    if (mounted) {
      setState(() {
        _downloadedCount = count;
        _totalSize = size;
      });
    }
  }

  List<Surah> get _filteredSurahs {
    var surahs = QuranData.surahs;
    
    if (_searchQuery.isNotEmpty) {
      surahs = surahs.where((s) => 
        s.name.contains(_searchQuery) || 
        s.englishName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        s.number.toString().contains(_searchQuery)
      ).toList();
    }
    
    if (_filterType != null) {
      surahs = surahs.where((s) => s.revelationType == _filterType).toList();
    }
    
    return surahs;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioProvider>(
      builder: (context, audioProvider, child) {
        // Update stats when downloads change
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _updateStats();
        });
        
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
                  _buildHeader(),
                  _buildDownloadStatusBar(),
                  _buildSearchBar(),
                  _buildFilterChips(),
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(top: 16),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(32),
                          topRight: Radius.circular(32),
                        ),
                      ),
                      child: !audioProvider.isInitialized
                          ? const Center(child: CircularProgressIndicator())
                          : _buildSurahList(),
                    ),
                  ),
                  const MiniPlayer(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'القرآن الكريم',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Amiri',
                    ),
                  ),
                  Text(
                    'بصوت الشيخ محمد صديق المنشاوي',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadStatusBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            _downloadedCount == 114 ? Icons.offline_pin : Icons.cloud_download,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$_downloadedCount / 114 سورة محفوظة',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'حجم التحميلات: $_totalSize',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (_downloadedCount < 114)
            TextButton.icon(
              onPressed: () => _showDownloadAllDialog(),
              icon: const Icon(Icons.download_for_offline, color: Colors.white, size: 18),
              label: const Text(
                'تحميل الكل',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
              style: TextButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.2),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showDownloadAllDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.cloud_download, color: Colors.teal),
            SizedBox(width: 10),
            Text('تحميل جميع السور'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('سيتم تحميل جميع السور الـ 114 لتعمل بدون إنترنت.'),
            SizedBox(height: 12),
            Text(
              '⚠️ الحجم الإجمالي تقريباً 1.5 جيجابايت',
              style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Text('يمكنك تحميل السور بشكل فردي أيضاً من خلال زر التحميل بجانب كل سورة.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              final audioProvider = Provider.of<AudioProvider>(context, listen: false);
              audioProvider.downloadService.downloadAllSurahs();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('بدأ تحميل جميع السور...'),
                  backgroundColor: Colors.teal,
                ),
              );
            },
            icon: const Icon(Icons.download),
            label: const Text('بدء التحميل'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
          textAlign: TextAlign.right,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: 'ابحث عن سورة...',
            hintStyle: TextStyle(color: Colors.grey.shade500),
            prefixIcon: Icon(Icons.search, color: Colors.teal.shade600),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FilterChip(
            label: const Text('الكل'),
            selected: _filterType == null,
            onSelected: (selected) {
              setState(() {
                _filterType = null;
              });
            },
            selectedColor: Colors.teal.shade200,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: _filterType == null ? Colors.teal.shade800 : Colors.grey.shade700,
            ),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('مكية'),
            selected: _filterType == 'مكية',
            onSelected: (selected) {
              setState(() {
                _filterType = selected ? 'مكية' : null;
              });
            },
            selectedColor: Colors.teal.shade200,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: _filterType == 'مكية' ? Colors.teal.shade800 : Colors.grey.shade700,
            ),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('مدنية'),
            selected: _filterType == 'مدنية',
            onSelected: (selected) {
              setState(() {
                _filterType = selected ? 'مدنية' : null;
              });
            },
            selectedColor: Colors.teal.shade200,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: _filterType == 'مدنية' ? Colors.teal.shade800 : Colors.grey.shade700,
            ),
          ),
          const SizedBox(width: 8),
          Consumer<AudioProvider>(
            builder: (context, audioProvider, child) {
              return FilterChip(
                label: const Text('محفوظة'),
                selected: _filterType == 'downloaded',
                onSelected: (selected) {
                  setState(() {
                    _filterType = selected ? 'downloaded' : null;
                  });
                },
                selectedColor: Colors.green.shade200,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: _filterType == 'downloaded' ? Colors.green.shade800 : Colors.grey.shade700,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSurahList() {
    final audioProvider = Provider.of<AudioProvider>(context);
    var surahs = _filteredSurahs;
    
    // Filter by downloaded if selected
    if (_filterType == 'downloaded') {
      surahs = surahs.where((s) => 
        audioProvider.downloadService.isSurahDownloaded(s.number)
      ).toList();
    }
    
    return surahs.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(
                  'لم يتم العثور على نتائج',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.only(top: 20, bottom: 100),
            itemCount: surahs.length,
            itemBuilder: (context, index) {
              final surah = surahs[index];
              return SurahCard(surah: surah);
            },
          );
  }
}
