import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static const _databaseName = "BookExplorer.db";
  static const _databaseVersion = 1;

  static const tableFavorites = 'favorites';

  static const columnId = 'id';
  static const columnTitle = 'title';
  static const columnAuthors = 'authors';
  static const columnPublisher = 'publisher';
  static const columnPublishedDate = 'publishedDate';
  static const columnDescription = 'description';
  static const columnCategories = 'categories';
  static const columnThumbnailUrlSmall = 'thumbnailUrlSmall';
  static const columnThumbnailUrlNormal = 'thumbnailUrlNormal';
  static const columnPreviewLink = 'previewLink';
  static const columnInfoLink = 'infoLink';
  static const columnAverageRating = 'averageRating';
  static const columnRatingsCount = 'ratingsCount';
  static const columnEtag = 'etag';

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
          CREATE TABLE $tableFavorites (
            $columnId TEXT PRIMARY KEY,
            $columnTitle TEXT NOT NULL,
            $columnAuthors TEXT NOT NULL,
            $columnPublisher TEXT,
            $columnPublishedDate TEXT,
            $columnDescription TEXT,
            $columnCategories TEXT,
            $columnThumbnailUrlSmall TEXT,
            $columnThumbnailUrlNormal TEXT,
            $columnPreviewLink TEXT,
            $columnInfoLink TEXT,
            $columnAverageRating REAL,
            $columnRatingsCount INTEGER,
            $columnEtag TEXT
          )
          ''');
  }
}
