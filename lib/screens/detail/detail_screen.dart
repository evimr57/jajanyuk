import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/bookmark_service.dart';
import '../../models/bookmark_model.dart';

class DetailScreen extends StatefulWidget {
  final Map<String, dynamic> place;
  final double userLat;
  final double userLng;

  const DetailScreen({
    super.key,
    required this.place,
    required this.userLat,
    required this.userLng,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _bookmarkService = BookmarkService();
  bool _isBookmarked = false;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getInt('user_id');
    if (_userId != null) {
      final bookmarked = await _bookmarkService.isBookmarked(
        _userId!,
        widget.place['place_id'],
      );
      setState(() => _isBookmarked = bookmarked);
    }
  }

  Future<void> _toggleBookmark() async {
    if (_userId == null) return;

    if (_isBookmarked) {
      final bookmarks = await _bookmarkService.getBookmarks(_userId!);
      final bookmark = bookmarks.firstWhere(
        (b) => b.placeId == widget.place['place_id'],
      );
      await _bookmarkService.deleteBookmark(bookmark.id!);
      setState(() => _isBookmarked = false);
      _showSnackbar('Dihapus dari favorit');
    } else {
      final bookmark = BookmarkModel(
        userId: _userId!,
        placeId: widget.place['place_id'],
        namaTempat: widget.place['nama'],
        alamat: widget.place['alamat'],
        fotoUrl: widget.place['foto_url'],
        rating: widget.place['rating'],
      );
      await _bookmarkService.addBookmark(bookmark);
      setState(() => _isBookmarked = true);
      _showSnackbar('Disimpan ke favorit');
    }
  }

  Future<void> _bukaDirections() async {
    final lat = widget.place['lat'];
    final lng = widget.place['lng'];
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final lat = widget.place['lat'] as double;
    final lng = widget.place['lng'] as double;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFE53935),
        foregroundColor: Colors.white,
        title: Text(widget.place['nama']),
        actions: [
          IconButton(
            icon: Icon(
              _isBookmarked ? Icons.bookmark : Icons.bookmark_outlined,
              color: Colors.white,
            ),
            onPressed: _toggleBookmark,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 200,
              width: double.infinity,
              child: Image.network(
                widget.place['foto_url'] ?? '',
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    color: const Color(0xFFFFEBEE),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFE53935),
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFFFFEBEE),
                    child: const Center(
                      child: Icon(
                        Icons.restaurant,
                        size: 80,
                        color: Color(0xFFE53935),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.place['nama'],
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Color(0xFFE53935),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          widget.place['alamat'].isEmpty
                              ? 'Alamat tidak tersedia'
                              : widget.place['alamat'],
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Lokasi',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      height: 200,
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: LatLng(lat, lng),
                          initialZoom: 15,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.jajanyuk',
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: LatLng(lat, lng),
                                child: const Icon(
                                  Icons.location_pin,
                                  color: Color(0xFFE53935),
                                  size: 40,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _bukaDirections,
                      icon: const Icon(Icons.directions),
                      label: const Text(
                        'Antar Aku Kesana',
                        style: TextStyle(fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE53935),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: _toggleBookmark,
                      icon: Icon(
                        _isBookmarked
                            ? Icons.bookmark
                            : Icons.bookmark_outlined,
                        color: const Color(0xFFE53935),
                      ),
                      label: Text(
                        _isBookmarked
                            ? 'Hapus dari Favorit'
                            : 'Simpan ke Favorit',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFFE53935),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE53935)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
