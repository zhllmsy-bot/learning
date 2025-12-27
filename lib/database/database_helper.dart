import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/article.dart';
import '../models/learning_status.dart';

class DatabaseHelper {
  static const _databaseName = 'learning_app.db';
  static const _databaseVersion = 1;

  // 单例模式
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  // 获取数据库实例
  Future<Database> get database async {
    if (_database != null) return _database!;
    try {
      _database = await _initDatabase();
      debugPrint('数据库初始化成功');
      return _database!;
    } catch (e, stack) {
      debugPrint('数据库初始化失败: $e');
      debugPrint('堆栈信息: $stack');
      rethrow;
    }
  }

  // 初始化数据库
  Future<Database> _initDatabase() async {
    try {
      final documentsDirectory = await getDatabasesPath();
      final path = join(documentsDirectory, _databaseName);
      debugPrint('数据库路径: $path');

      return await openDatabase(
        path,
        version: _databaseVersion,
        onCreate: _onCreate,
      );
    } catch (e, stack) {
      debugPrint('打开数据库失败: $e');
      debugPrint('堆栈信息: $stack');
      rethrow;
    }
  }

  // 创建数据库表
  Future<void> _onCreate(Database db, int version) async {
    try {
      debugPrint('开始创建数据库表...');

      // 创建articles表
      await db.execute('''
        CREATE TABLE articles (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          content TEXT NOT NULL,
          author TEXT NOT NULL,
          type INTEGER NOT NULL,
          difficulty INTEGER NOT NULL,
          age_group INTEGER NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      debugPrint('articles表创建成功');

      // 创建learning_status表
      await db.execute('''
        CREATE TABLE learning_status (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          article_id INTEGER NOT NULL,
          state INTEGER NOT NULL,
          is_memorized INTEGER NOT NULL,
          review_count INTEGER NOT NULL,
          last_study_time INTEGER NOT NULL,
          next_review_time INTEGER NOT NULL,
          mastery_level REAL NOT NULL,
          FOREIGN KEY (article_id) REFERENCES articles (id) ON DELETE CASCADE
        )
      ''');
      debugPrint('learning_status表创建成功');

      debugPrint('数据库表创建完成');
    } catch (e, stack) {
      debugPrint('创建数据库表失败: $e');
      debugPrint('堆栈信息: $stack');
      rethrow;
    }
  }

  // ========== Article 相关操作 ==========

  // 插入文章
  Future<int> insertArticle(Article article) async {
    final db = await database;
    try {
      // 移除id字段，让SQLite自动生成唯一ID
      final articleMap = article.toMap();
      articleMap.remove('id'); // 移除id字段，使用自动生成的ID

      final id = await db.insert('articles', articleMap);
      return id;
    } catch (e) {
      rethrow;
    }
  }

  // 批量插入文章
  Future<void> batchInsertArticles(List<Article> articles) async {
    final db = await database;
    final batch = db.batch();
    for (final article in articles) {
      // 移除id字段，让SQLite自动生成唯一ID
      final articleMap = article.toMap();
      articleMap.remove('id'); // 移除id字段，使用自动生成的ID
      batch.insert('articles', articleMap);
    }
    await batch.commit(noResult: true);
  }

  // 获取所有文章
  Future<List<Article>> getAllArticles() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('articles');
    return List.generate(maps.length, (i) => Article.fromMap(maps[i]));
  }

  // 根据ID获取文章
  Future<Article?> getArticleById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'articles',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Article.fromMap(maps.first);
    }
    return null;
  }

  // 根据条件获取文章
  Future<List<Article>> getArticlesByCondition({
    LearningState? state,
    int? difficulty,
    AgeGroup? ageGroup,
    ArticleType? type,
  }) async {
    final db = await database;
    final whereClauses = <String>[];
    final whereArgs = <dynamic>[];

    if (state != null) {
      whereClauses.add('state = ?');
      whereArgs.add(state.index);
    }

    if (difficulty != null) {
      whereClauses.add('difficulty = ?');
      whereArgs.add(difficulty);
    }

    if (ageGroup != null) {
      whereClauses.add('age_group = ?');
      whereArgs.add(ageGroup.index);
    }

    if (type != null) {
      whereClauses.add('type = ?');
      whereArgs.add(type.index);
    }

    final whereClause = whereClauses.isNotEmpty
        ? whereClauses.join(' AND ')
        : null;

    final List<Map<String, dynamic>> maps = await db.query(
      'articles',
      where: whereClause,
      whereArgs: whereArgs,
    );

    return List.generate(maps.length, (i) => Article.fromMap(maps[i]));
  }

  // 更新文章
  Future<int> updateArticle(Article article) async {
    final db = await database;
    return await db.update(
      'articles',
      article.toMap(),
      where: 'id = ?',
      whereArgs: [article.id],
    );
  }

  // 删除文章
  Future<int> deleteArticle(int id) async {
    final db = await database;
    return await db.delete('articles', where: 'id = ?', whereArgs: [id]);
  }

  // ========== LearningStatus 相关操作 ==========

  // 插入学习状态
  Future<int> insertLearningStatus(LearningStatus status) async {
    final db = await database;
    // 移除id字段，让SQLite自动生成唯一ID
    final statusMap = status.toMap();
    statusMap.remove('id'); // 移除id字段，使用自动生成的ID
    return await db.insert('learning_status', statusMap);
  }

  // 根据文章ID获取学习状态
  Future<LearningStatus?> getLearningStatusByArticleId(int articleId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'learning_status',
      where: 'article_id = ?',
      whereArgs: [articleId],
    );
    if (maps.isNotEmpty) {
      return LearningStatus.fromMap(maps.first);
    }
    return null;
  }

  // 获取所有学习状态
  Future<List<LearningStatus>> getAllLearningStatus() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('learning_status');
    return List.generate(maps.length, (i) => LearningStatus.fromMap(maps[i]));
  }

  // 获取待复习的学习状态
  Future<List<LearningStatus>> getPendingReviewStatus(DateTime now) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'learning_status',
      where: 'next_review_time <= ?',
      whereArgs: [now.millisecondsSinceEpoch],
    );
    return List.generate(maps.length, (i) => LearningStatus.fromMap(maps[i]));
  }

  // 更新学习状态
  Future<int> updateLearningStatus(LearningStatus status) async {
    if (status.id == null) {
      throw Exception('学习状态ID不能为空');
    }
    final db = await database;
    final statusMap = status.toMap();
    statusMap.remove('id'); // 移除id字段，避免更新主键
    return await db.update(
      'learning_status',
      statusMap,
      where: 'id = ?',
      whereArgs: [status.id],
    );
  }

  // 根据文章ID更新学习状态
  Future<int> updateLearningStatusByArticleId(LearningStatus status) async {
    final db = await database;
    final statusMap = status.toMap();
    statusMap.remove('id'); // 移除id字段，避免更新主键
    return await db.update(
      'learning_status',
      statusMap,
      where: 'article_id = ?',
      whereArgs: [status.articleId],
    );
  }

  // 删除学习状态
  Future<int> deleteLearningStatus(int id) async {
    final db = await database;
    return await db.delete('learning_status', where: 'id = ?', whereArgs: [id]);
  }

  // 根据文章ID删除学习状态
  Future<int> deleteLearningStatusByArticleId(int articleId) async {
    final db = await database;
    return await db.delete(
      'learning_status',
      where: 'article_id = ?',
      whereArgs: [articleId],
    );
  }

  // ========== 组合查询 ==========

  // 获取文章及其学习状态
  Future<List<Map<String, dynamic>>> getArticlesWithStatus() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT a.*, ls.*
      FROM articles a
      LEFT JOIN learning_status ls ON a.id = ls.article_id
    ''');
  }

  // 获取待复习的文章
  Future<List<Map<String, dynamic>>> getPendingReviewArticles(
    DateTime now,
  ) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT a.*, ls.*
      FROM articles a
      JOIN learning_status ls ON a.id = ls.article_id
      WHERE ls.next_review_time <= ?
      ORDER BY ls.next_review_time ASC
    ''',
      [now.millisecondsSinceEpoch],
    );
  }

  // 获取已学习的文章
  Future<List<Map<String, dynamic>>> getCompletedArticles() async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT a.*, ls.*
      FROM articles a
      JOIN learning_status ls ON a.id = ls.article_id
      WHERE ls.state = ?
    ''',
      [LearningState.completed.index],
    );
  }

  // 获取未学习的文章
  Future<List<Map<String, dynamic>>> getNotStartedArticles() async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT a.*, ls.*
      FROM articles a
      LEFT JOIN learning_status ls ON a.id = ls.article_id
      WHERE ls.state IS NULL OR ls.state = ?
    ''',
      [LearningState.notStarted.index],
    );
  }

  // 清除所有学习记录
  Future<void> clearAllRecords() async {
    final db = await database;
    await db.delete('learning_status');
  }

  // 清除所有文章
  Future<void> clearAllArticles() async {
    final db = await database;
    await db.delete('articles');
  }
}
