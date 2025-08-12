import 'package:book_finder/core/database/database_helper.dart';
import 'package:book_finder/data/models/book_model.dart';
import 'package:sqflite/sqflite.dart';

abstract class FavoriteLocalDataSource {
  Future<void> addFavorite(BookModel book);
  Future<int> removeFavorite(String bookId);
  Future<BookModel?> getFavorite(String bookId);
  Future<List<BookModel>> getAllFavorites();
  Future<bool> isFavorite(String bookId);
}


class FavoriteLocalDataSourceImpl implements FavoriteLocalDataSource {
  final DatabaseHelper _dbHelper;

  FavoriteLocalDataSourceImpl(this._dbHelper);

  @override
  Future<void> addFavorite(BookModel book) async {
    final db = await _dbHelper.database;
    await db.insert(
      DatabaseHelper.tableFavorites,
      book.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<BookModel?> getFavorite(String bookId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableFavorites,
      columns: null,
      where: '${DatabaseHelper.columnId} = ?',
      whereArgs: [bookId],
    );

    if (maps.isNotEmpty) {
      return BookModel.fromDbMap(maps.first);
    } else {
      return null;
    }
  }

  @override
  Future<List<BookModel>> getAllFavorites() async {
    final db = await _dbHelper.database;
    final maps = await db.query(DatabaseHelper.tableFavorites);
    
    if (maps.isEmpty) {
      return [];
    }
    return List.generate(maps.length, (i) {
      return BookModel.fromDbMap(maps[i]);
    });
  }

  @override
  Future<bool> isFavorite(String bookId) async {
    final book = await getFavorite(bookId);
    return book != null;
  }

  @override
  Future<int> removeFavorite(String bookId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseHelper.tableFavorites,
      where: '${DatabaseHelper.columnId} = ?',
      whereArgs: [bookId],
    );
  }
}