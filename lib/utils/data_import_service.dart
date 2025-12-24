import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../database/database_helper.dart';
import '../models/article.dart';
import '../models/learning_status.dart';

class DataImportService {
  // 从本地JSON文件导入数据
  static Future<void> importFromJsonFile() async {
    final dbHelper = DatabaseHelper.instance;

    try {
      // 读取示例数据文件
      final jsonString = await rootBundle.loadString(
        'assets/sample_articles.json',
      );
      final jsonData = json.decode(jsonString);

      if (jsonData is List) {
        for (final item in jsonData) {
          // 转换为Article对象
          final article = Article(
            id: item['id'],
            title: item['title'],
            content: item['content'],
            author: item['author'],
            type: _parseArticleType(item['type']),
            difficulty: item['difficulty'],
            ageGroup: _parseAgeGroup(item['age_group']),
            createdAt: DateTime.now(),
          );

          // 插入文章到数据库
          final insertedId = await dbHelper.insertArticle(article);

          // 初始化学习状态
          final initialStatus = LearningStatus.initial(insertedId);
          await dbHelper.insertLearningStatus(initialStatus);
        }
      }
    } catch (e) {
      debugPrint('导入数据失败: $e');
    }
  }

  // 解析文章类型
  static ArticleType _parseArticleType(String type) {
    switch (type.toLowerCase()) {
      case 'poem':
        return ArticleType.poem;
      case 'prose':
        return ArticleType.prose;
      case 'diary':
        return ArticleType.diary;
      case 'novel':
        return ArticleType.novel;
      case 'biography':
        return ArticleType.biography;
      default:
        return ArticleType.poem;
    }
  }

  // 解析年龄阶段
  static AgeGroup _parseAgeGroup(String ageGroup) {
    switch (ageGroup.toLowerCase()) {
      case 'primary':
        return AgeGroup.primary;
      case 'junior':
        return AgeGroup.junior;
      case 'senior':
        return AgeGroup.senior;
      default:
        return AgeGroup.primary;
    }
  }

  // 生成示例数据
  static Future<void> generateSampleData() async {
    final dbHelper = DatabaseHelper.instance;

    // 检查是否已有数据
    final existingArticles = await dbHelper.getAllArticles();
    if (existingArticles.isNotEmpty) {
      return; // 已有数据，不再生成
    }

    // 创建示例文章
    final sampleArticles = [
      Article(
        id: 1,
        title: '静夜思',
        content: '床前明月光，疑是地上霜。举头望明月，低头思故乡。',
        author: '李白',
        type: ArticleType.poem,
        difficulty: 1,
        ageGroup: AgeGroup.primary,
        createdAt: DateTime.now(),
      ),
      Article(
        id: 2,
        title: '春夜喜雨',
        content: '好雨知时节，当春乃发生。随风潜入夜，润物细无声。',
        author: '杜甫',
        type: ArticleType.poem,
        difficulty: 2,
        ageGroup: AgeGroup.primary,
        createdAt: DateTime.now(),
      ),
      Article(
        id: 3,
        title: '匆匆',
        content:
            '燕子去了，有再来的时候；杨柳枯了，有再青的时候；桃花谢了，有再开的时候。但是，聪明的，你告诉我，我们的日子为什么一去不复返呢？',
        author: '朱自清',
        type: ArticleType.prose,
        difficulty: 3,
        ageGroup: AgeGroup.junior,
        createdAt: DateTime.now(),
      ),
      Article(
        id: 4,
        title: '背影',
        content: '我与父亲不相见已二年余了，我最不能忘记的是他的背影。',
        author: '朱自清',
        type: ArticleType.prose,
        difficulty: 3,
        ageGroup: AgeGroup.junior,
        createdAt: DateTime.now(),
      ),
      Article(
        id: 5,
        title: '从百草园到三味书屋',
        content:
            '我家的后面有一个很大的园，相传叫作百草园。现在是早已并屋子一起卖给朱文公的子孙了，连那最末次的相见也已经隔了七八年，其中似乎确凿只有一些野草；但那时却是我的乐园。',
        author: '鲁迅',
        type: ArticleType.prose,
        difficulty: 4,
        ageGroup: AgeGroup.junior,
        createdAt: DateTime.now(),
      ),
    ];

    // 插入示例文章
    for (final article in sampleArticles) {
      final insertedId = await dbHelper.insertArticle(article);

      // 初始化学习状态
      final initialStatus = LearningStatus.initial(insertedId);
      await dbHelper.insertLearningStatus(initialStatus);
    }
  }
}
