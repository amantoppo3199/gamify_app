import 'package:gamify_app/feature/gamification/domain/gamification_rules.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

abstract class XpLocalDataSource {
  Future<void> updateXp(XpRules rule, String sourceId);
  Future<bool> hasEarnedXp(String taskName, String sourceId);
  Future<List<Map<String, dynamic>>> getAllXpRecords();
  Future<int> getTotalXp();
}

class XpLocalDataSourceImpl implements XpLocalDataSource {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final pathString = join(dbPath, 'xp_tracking.db');

    return await openDatabase(
      pathString,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE xp_earned (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            task_name TEXT NOT NULL,
            source_id TEXT NOT NULL,
            xp_reward INTEGER NOT NULL,
            earned_at TEXT NOT NULL,
            UNIQUE(task_name, source_id)
          )
        ''');
      },
    );
  }

  @override
  Future<bool> hasEarnedXp(String taskName, String sourceId) async {
    final db = await database;
    final result = await db.query(
      'xp_earned',
      where: 'task_name = ? AND source_id = ?',
      whereArgs: [taskName, sourceId],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  @override
  Future<void> updateXp(XpRules rule, String sourceId) async {
    final db = await database;
    await db.insert(
      'xp_earned',
      {
        'task_name': rule.taskName,
        'source_id': sourceId,
        'xp_reward': rule.xpReward,
        'earned_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore, // UNIQUE constraint guard
    );
    print(
      '[XP DB] Saved: ${rule.taskName} (source: $sourceId) → ${rule.xpReward} XP',
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getAllXpRecords() async {
    final db = await database;
    return await db.query('xp_earned', orderBy: 'earned_at DESC');
  }

  @override
  Future<int> getTotalXp() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(xp_reward) as total FROM xp_earned',
    );
    return (result.first['total'] as int?) ?? 0;
  }
}
