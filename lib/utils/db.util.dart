import 'package:flutter/widgets.dart';
import 'package:sqlite3/sqlite3.dart';
import 'dart:io';
import 'package:path/path.dart';

class DBHelper {
  DBHelper._();
  static final DBHelper _instance = DBHelper._();
  static DBHelper get instance => _instance;

  Database? _db;

  // ── Init ──────────────────────────────────────────────
   Database get database {
    if (_db != null) return _db!;
    _db = _initDB();
    return _db!;
  }

  Database _initDB() {
    final path = join(Directory.systemTemp.path, 'app.db');
    final db = sqlite3.open(path);
    db.execute('''
      DROP TABLE IF EXISTS movies
    ''');
    db.execute('''
      CREATE TABLE movies (
        id    INTEGER PRIMARY KEY AUTOINCREMENT,
        title  TEXT NOT NULL,
        image_url TEXT NOT NULL,
        release_date TEXT NOT NULL,
        liked INTEGER DEFAULT 0,
        content_type TEXT DEFAULT 'image/jpeg'
      )
    ''');
    debugPrint('movies table created');

    return db;
  }

  // ── Create ────────────────────────────────────────────
  void create(String title, String imageUrl, DateTime releaseDate, {String contentType = 'image/jpeg'}) {
    final dateString = releaseDate.toIso8601String().split('T').first;
    database.execute(
      'INSERT INTO movies (title, image_url, release_date, content_type) VALUES (?, ?, ?, ?)',
      [title, imageUrl, dateString, contentType],
    );
    debugPrint('new movie inserted ');
  }

  // ── Read ──────────────────────────────────────────────
  ResultSet readAll() {
    debugPrint('read all movies');
    return database.select('SELECT * FROM movies');
  }

  // ── Update ────────────────────────────────────────────
  void update(int id, String title, String imageUrl, String releaseDate) {
    database.execute(
      'UPDATE movies SET title = ?, image_url = ?, release_date = ? WHERE id = ?',
      [title, imageUrl, releaseDate, id],
    );
  }

  // ── Delete ────────────────────────────────────────────
  void delete(int id) {
    database.execute('DELETE FROM movies WHERE id = ?', [id]);
  }

  // ── Toggle Like ────────────────────────────────────────
  void toggleLike(int id, bool liked) {
    database.execute(
      'UPDATE movies SET liked = ? WHERE id = ?',
      [liked ? 1 : 0, id],
    );
  }

  // ── Close (call when done) ────────────────────────────
  void close() {
    _db?.close();
    _db = null;
  }
}