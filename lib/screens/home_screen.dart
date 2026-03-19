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
                  child: _buildSurahList(),
                ),
              ),
              const MiniPlayer(),
            ],
          ),
        ),
      ),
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
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.headphones, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  '١١٤ سورة • تلاوات عالية الجودة',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.95),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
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
        ],
      ),
    );
  }

  Widget _buildSurahList() {
    final surahs = _filteredSurahs;
    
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
