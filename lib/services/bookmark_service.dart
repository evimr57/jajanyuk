import '../database/jajanyuk_db.dart';
import '../models/bookmark_model.dart';

class BookmarkService {
  final db = JajanyukDb.instance;

  // Tambah bookmark
  Future<bool> addBookmark(BookmarkModel bookmark) async {
    try {
      final database = await db.database;

      // Cek sudah dibookmark belum
      final existing = await database.query(
        'bookmarks',
        where: 'user_id = ? AND place_id = ?',
        whereArgs: [bookmark.userId, bookmark.placeId],
      );

      if (existing.isNotEmpty) return false;

      await database.insert('bookmarks', bookmark.toMap());
      return true;
    } catch (e) {
      return false;
    }
  }

  // Ambil semua bookmark milik user
  Future<List<BookmarkModel>> getBookmarks(int userId) async {
    try {
      final database = await db.database;

      final result = await database.query(
        'bookmarks',
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      return result.map((e) => BookmarkModel.fromMap(e)).toList();
    } catch (e) {
      return [];
    }
  }

  // Hapus bookmark
  Future<bool> deleteBookmark(int id) async {
    try {
      final database = await db.database;

      await database.delete('bookmarks', where: 'id = ?', whereArgs: [id]);

      return true;
    } catch (e) {
      return false;
    }
  }

  // Cek apakah sudah dibookmark
  Future<bool> isBookmarked(int userId, String placeId) async {
    try {
      final database = await db.database;

      final result = await database.query(
        'bookmarks',
        where: 'user_id = ? AND place_id = ?',
        whereArgs: [userId, placeId],
      );

      return result.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}
