import 'package:get/get.dart';
import '../database/database_helper.dart';
import '../models/article.dart';
import '../models/learning_status.dart';
import '../utils/ebbinghaus.dart';

class ArticleController extends GetxController {
  // 文章列表
  final RxList<Article> articles = RxList<Article>([]);

  // 学习状态映射
  final RxMap<int, LearningStatus> statusMap = RxMap<int, LearningStatus>({});

  // 推荐学习列表
  final RxList<Article> recommendedArticles = RxList<Article>([]);

  // 待复习的文章数量
  final RxInt pendingReviewCount = 0.obs;

  // 总文章数
  final RxInt totalArticles = 0.obs;

  // 已完成的文章数
  final RxInt completedArticles = 0.obs;

  // 平均掌握程度
  final RxDouble averageMasteryLevel = 0.0.obs;

  // 数据库帮助类
  final dbHelper = DatabaseHelper.instance;

  // 加载所有文章
  Future<void> loadArticles() async {
    final allArticles = await dbHelper.getAllArticles();
    articles.value = allArticles;
    totalArticles.value = allArticles.length;

    // 加载学习状态
    await loadLearningStatus();

    // 更新统计数据
    updateStats();
  }

  // 加载学习状态
  Future<void> loadLearningStatus() async {
    final statusList = await dbHelper.getAllLearningStatus();
    final newStatusMap = <int, LearningStatus>{};
    for (final status in statusList) {
      newStatusMap[status.articleId] = status;
    }
    statusMap.value = newStatusMap;
  }

  // 加载待复习的文章
  Future<void> loadPendingReviewArticles() async {
    final now = DateTime.now();
    final pendingArticles = await dbHelper.getPendingReviewArticles(now);
    pendingReviewCount.value = pendingArticles.length;
  }

  // 更新统计数据
  void updateStats() {
    // 已完成的文章数
    final completed = statusMap.values
        .where((status) => status.state == LearningState.completed)
        .length;
    completedArticles.value = completed;

    // 平均掌握程度
    if (statusMap.isNotEmpty) {
      final totalMastery = statusMap.values.fold(
        0.0,
        (sum, status) => sum + status.masteryLevel,
      );
      averageMasteryLevel.value = totalMastery / statusMap.length;
    } else {
      averageMasteryLevel.value = 0.0;
    }

    // 更新推荐学习列表
    _updateRecommendedArticles();
  }

  // 更新推荐学习列表
  void _updateRecommendedArticles() {
    final sortedArticles = List<Article>.from(articles);
    sortedArticles.removeWhere((article) {
      final status = statusMap[article.id];
      return status?.state == LearningState.completed;
    });
    sortedArticles.sort((a, b) {
      final statusA = statusMap[a.id];
      final statusB = statusMap[b.id];

      final stateA = statusA?.state ?? LearningState.notStarted;
      final stateB = statusB?.state ?? LearningState.notStarted;

      return stateA.index.compareTo(stateB.index);
    });

    recommendedArticles.value = sortedArticles;
  }

  // 标记为已背诵
  Future<void> markAsMemorized(Article article) async {
    if (article.id == null) return;

    var status = statusMap[article.id!];

    if (status == null) {
      // 如果没有学习状态，创建一个
      status = LearningStatus.initial(article.id!);
      await dbHelper.insertLearningStatus(status);
    }

    // 更新学习状态
    final newStatus = Ebbinghaus.updateLearningStatus(
      status,
      true, // 已背诵
      false, // 未复习
    );

    await dbHelper.updateLearningStatus(newStatus);

    // 更新本地状态
    statusMap[article.id!] = newStatus;

    // 更新统计数据
    updateStats();

    // 更新待复习数量
    await loadPendingReviewArticles();
  }

  // 标记为已复习
  Future<void> markAsReviewed(Article article) async {
    if (article.id == null) return;

    var status = statusMap[article.id!];

    if (status == null) {
      // 如果没有学习状态，创建一个
      status = LearningStatus.initial(article.id!);
      await dbHelper.insertLearningStatus(status);
    }

    // 更新学习状态
    final newStatus = Ebbinghaus.updateLearningStatus(
      status,
      false, // 未背诵
      true, // 已复习
    );

    await dbHelper.updateLearningStatus(newStatus);

    // 更新本地状态
    statusMap[article.id!] = newStatus;

    // 更新统计数据
    updateStats();

    // 更新待复习数量
    await loadPendingReviewArticles();
  }

  // 获取待复习的文章列表
  Future<List<Article>> getPendingReviewArticles() async {
    final now = DateTime.now();
    final articlesWithStatus = await dbHelper.getPendingReviewArticles(now);

    final articles = <Article>[];
    for (final map in articlesWithStatus) {
      final article = Article.fromMap(map);
      articles.add(article);
    }

    return articles;
  }

  // 获取已完成的文章列表
  Future<List<Article>> getCompletedArticles() async {
    final articlesWithStatus = await dbHelper.getCompletedArticles();

    final articles = <Article>[];
    for (final map in articlesWithStatus) {
      final article = Article.fromMap(map);
      articles.add(article);
    }

    return articles;
  }

  // 获取未学习的文章列表
  Future<List<Article>> getNotStartedArticles() async {
    final articlesWithStatus = await dbHelper.getNotStartedArticles();

    final articles = <Article>[];
    for (final map in articlesWithStatus) {
      final article = Article.fromMap(map);
      articles.add(article);
    }

    return articles;
  }

  // 清除所有学习记录
  Future<void> clearAllRecords() async {
    await dbHelper.clearAllRecords();
    statusMap.clear();
    updateStats();
    await loadPendingReviewArticles();
  }

  // 清除所有文章
  Future<void> clearAllArticles() async {
    await dbHelper.clearAllArticles();
    articles.clear();
    totalArticles.value = 0;
    completedArticles.value = 0;
    averageMasteryLevel.value = 0.0;
  }

  // 删除指定文章
  Future<void> deleteArticle(Article article) async {
    if (article.id == null) return;

    await dbHelper.deleteArticle(article.id!);
    articles.remove(article);

    if (statusMap.containsKey(article.id)) {
      statusMap.remove(article.id);
    }

    updateStats();
    await loadPendingReviewArticles();
  }

  // 重置文章的学习状态
  Future<void> resetArticleStatus(Article article) async {
    if (article.id == null) return;

    final initialStatus = LearningStatus.initial(article.id!);

    await dbHelper.updateLearningStatusByArticleId(initialStatus);

    statusMap[article.id!] = initialStatus;

    updateStats();
    await loadPendingReviewArticles();
  }
}
