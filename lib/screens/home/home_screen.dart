import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/places_service.dart';
import '../detail/detail_screen.dart';
import '../bookmark/bookmark_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _placesService = PlacesService();
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _results = [];
  bool _isLoading = false;
  double? _userLat;
  double? _userLng;
  String _userName = '';
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadLocation();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _userName = prefs.getString('user_nama') ?? '');
  }

  Future<void> _loadLocation() async {
    print('_loadLocation dipanggil');
    final position = await _placesService.getCurrentLocation();
    print('LOKASI: $position');
    if (position != null) {
      setState(() {
        _userLat = position.latitude;
        _userLng = position.longitude;
      });
      print('LAT: $_userLat, LNG: $_userLng');
      _searchKuliner('');
    } else {
      print('LOKASI GAGAL DIDAPAT');
    }
  }

  Future<void> _searchKuliner(String keyword) async {
    if (_userLat == null || _userLng == null) return;

    setState(() => _isLoading = true);

    final results = await _placesService.searchKuliner(
      _userLat!,
      _userLng!,
      keyword,
    );

    setState(() {
      _results = results;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_buildHome(), BookmarkScreen(), ProfileScreen()];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFFE53935),
        onTap: (index) {
          if (index == 0 && _currentIndex == 0) {
            _loadLocation();
          }
          setState(() => _currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_outlined),
            activeIcon: Icon(Icons.bookmark),
            label: 'Favorit',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outlined),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildHome() {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: const Color(0xFFE53935),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hai, $_userName 👋',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'Mau jajan apa hari ini?',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,

                  onChanged: (value) {
                    if (value.trim().isEmpty) {
                      _searchKuliner('');
                    }
                  },

                  onSubmitted: _searchKuliner,

                  decoration: InputDecoration(
                    hintText: 'Cari makanan...',
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.search),

                    suffixIcon: IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: () => _searchKuliner(_searchController.text),
                    ),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              _searchController.text.isEmpty
                  ? 'Kuliner Terdekat'
                  : 'Hasil Pencarian',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFE53935)),
                  )
                : _results.isEmpty
                ? const Center(
                    child: Text(
                      'Tidak ada hasil',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final item = _results[index];
                      print('FOTO URL [$index]: ${item['foto_url']}');
                      final jarak = _userLat != null
                          ? _placesService
                                .hitungJarak(
                                  _userLat!,
                                  _userLng!,
                                  item['lat'],
                                  item['lng'],
                                )
                                .toStringAsFixed(1)
                          : '-';
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              item['foto_url'] ?? '',
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return Container(
                                  width: 56,
                                  height: 56,
                                  color: const Color(0xFFFFEBEE),
                                  child: const Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFEBEE),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.restaurant,
                                    color: Color(0xFFE53935),
                                  ),
                                );
                              },
                            ),
                          ),
                          title: Text(
                            item['nama'],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            item['alamat'].isEmpty
                                ? '$jarak km dari lokasiku'
                                : '${item['alamat']} • $jarak km',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: Color(0xFFE53935),
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailScreen(
                                place: item,
                                userLat: _userLat ?? 0,
                                userLng: _userLng ?? 0,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
