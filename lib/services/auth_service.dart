import '../database/jajanyuk_db.dart';
import '../models/user_model.dart';

class AuthService {
  final db = JajanyukDb.instance;

  // Register
  Future<bool> register(String nama, String email, String password) async {
    try {
      final database = await db.database;

      // Cek email sudah ada atau belum
      final existing = await database.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );

      if (existing.isNotEmpty) return false;

      await database.insert('users', {
        'nama': nama,
        'email': email,
        'password': password,
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  // Login
  Future<UserModel?> login(String email, String password) async {
    try {
      final database = await db.database;

      final result = await database.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
      );

      if (result.isEmpty) return null;

      return UserModel.fromMap(result.first);
    } catch (e) {
      return null;
    }
  }

  // Forgot password — reset password by email
  Future<bool> resetPassword(String email, String newPassword) async {
    try {
      final database = await db.database;

      final existing = await database.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );

      if (existing.isEmpty) return false;

      await database.update(
        'users',
        {'password': newPassword},
        where: 'email = ?',
        whereArgs: [email],
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  // Update profil
  Future<bool> updateProfil(int id, String nama, String? foto) async {
    try {
      final database = await db.database;

      await database.update(
        'users',
        {'nama': nama, 'foto': foto},
        where: 'id = ?',
        whereArgs: [id],
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  // Update password
  Future<bool> updatePassword(int id, String newPassword) async {
    try {
      final database = await db.database;

      await database.update(
        'users',
        {'password': newPassword},
        where: 'id = ?',
        whereArgs: [id],
      );

      return true;
    } catch (e) {
      return false;
    }
  }
}
