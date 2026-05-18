import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../models/post_model.dart';

abstract class GamificationLocalDataSource {
  Future<void> savePost(PostModel post);
  Future<PostModel?> getPost(String id);
  Future<List<PostModel>> getAllPosts();
  Future<void> deletePost(String id);
}

class GamificationLocalDataSourceImpl implements GamificationLocalDataSource {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final pathString = join(dbPath, 'gamification.db');

    return await openDatabase(
      pathString,
      version: 1,
      onCreate: (db, version) async {
        // Create posts table
        await db.execute('''
          CREATE TABLE posts (
            id TEXT PRIMARY KEY,
            image_url TEXT,
            likes_count INTEGER,
            is_liked INTEGER
          )
        ''');

        // Create comments table
        await db.execute('''
          CREATE TABLE comments (
            id TEXT PRIMARY KEY,
            post_id TEXT,
            text TEXT,
            FOREIGN KEY (post_id) REFERENCES posts (id) ON DELETE CASCADE
          )
        ''');
      },
      onConfigure: (db) async {
        // Enable foreign keys
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  @override
  Future<void> savePost(PostModel post) async {
    final db = await database;

    await db.transaction((txn) async {
      // Insert or replace post
      await txn.insert(
        'posts',
        post.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Delete existing comments for this post
      await txn.delete(
        'comments',
        where: 'post_id = ?',
        whereArgs: [post.id],
      );

      // Insert new comments
      for (final comment in post.comments) {
        await txn.insert(
          'comments',
          comment.toMap(post.id),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  @override
  Future<PostModel?> getPost(String id) async {
    final db = await database;

    final List<Map<String, dynamic>> postMaps = await db.query(
      'posts',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (postMaps.isEmpty) return null;

    final List<Map<String, dynamic>> commentMaps = await db.query(
      'comments',
      where: 'post_id = ?',
      whereArgs: [id],
    );

    final comments = commentMaps.map((map) => CommentModel.fromMap(map)).toList();
    return PostModel.fromMap(postMaps.first, comments);
  }

  @override
  Future<List<PostModel>> getAllPosts() async {
    final db = await database;

    final List<Map<String, dynamic>> postMaps = await db.query('posts');
    
    final List<PostModel> posts = [];

    for (final postMap in postMaps) {
      final String postId = postMap['id'] as String;
      final List<Map<String, dynamic>> commentMaps = await db.query(
        'comments',
        where: 'post_id = ?',
        whereArgs: [postId],
      );

      final comments = commentMaps.map((map) => CommentModel.fromMap(map)).toList();
      posts.add(PostModel.fromMap(postMap, comments));
    }

    return posts;
  }

  @override
  Future<void> deletePost(String id) async {
    final db = await database;
    await db.delete(
      'posts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
