import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/article.dart';
import '../controllers/article_controller.dart';
import '../utils/ebbinghaus.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 获取已初始化的控制器
    final articleController = Get.find<ArticleController>();

    return Obx(() {
      // 获取待复习的文章
      List<Article> pendingReviewArticles = [];
      for (final article in articleController.articles) {
        final status = articleController.statusMap[article.id];
        if (status != null && Ebbinghaus.isNeedReview(status)) {
          pendingReviewArticles.add(article);
        }
      }

      return RefreshIndicator(
        onRefresh: () async {
          await articleController.loadArticles();
          await articleController.loadPendingReviewArticles();
        },
        child: pendingReviewArticles.isEmpty
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 80.0,
                      color: Colors.green,
                    ),
                    SizedBox(height: 16.0),
                    Text(
                      '没有待复习的文章',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.0),
                    Text(
                      '您已经完成了所有文章的复习',
                      style: TextStyle(
                        fontSize: 14.0,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                itemCount: pendingReviewArticles.length,
                itemBuilder: (context, index) {
                  final article = pendingReviewArticles[index];
                  final status = articleController.statusMap[article.id];
                  
                  if (status == null) return Container();
                  
                  return Card(
                    margin: const EdgeInsets.all(16.0),
                    elevation: 4.0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 复习提醒标签
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                            decoration: BoxDecoration(
                              color: Colors.red[100],
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            child: const Text(
                              '需要复习',
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 12.0,
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 12.0),
                          
                          // 文章标题和作者
                          Text(
                            article.title,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 8.0),
                          Text(
                            '作者：${article.author}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          ),

                          // 文章分类信息
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              children: [
                                _buildTag(context, _getArticleTypeText(article.type)),
                                const SizedBox(width: 8.0),
                                _buildTag(context, '难度：${article.difficulty}级'),
                                const SizedBox(width: 8.0),
                                _buildTag(context, _getAgeGroupText(article.ageGroup)),
                              ],
                            ),
                          ),

                          // 文章内容
                          Container(
                            padding: const EdgeInsets.all(12.0),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Text(
                              article.content,
                              style: Theme.of(context).textTheme.bodyMedium,
                              maxLines: 5,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),

                          // 学习状态
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '复习次数：${status.reviewCount}',
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: 4.0),
                                    Text(
                                      '上次学习：${Ebbinghaus.formatDateTime(status.lastStudyTime)}',
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                                Text(
                                  '掌握程度：${(status.masteryLevel * 100).toInt()}%',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),

                          // 操作按钮
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => articleController.markAsReviewed(article),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                                  ),
                                  child: const Text('复习完'),
                                ),
                              ),
                              const SizedBox(width: 12.0),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => articleController.markAsMemorized(article),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                                  ),
                                  child: const Text('背完'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      );
    });
  }

  // 构建标签
  Widget _buildTag(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: Colors.blue[100],
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.blue[800],
            ),
      ),
    );
  }

  // 获取文章类型文本
  String _getArticleTypeText(ArticleType type) {
    switch (type) {
      case ArticleType.poem:
        return '古诗';
      case ArticleType.prose:
        return '散文';
      case ArticleType.diary:
        return '日记';
      case ArticleType.novel:
        return '小说';
      case ArticleType.biography:
        return '传记';
    }
  }

  // 获取年龄阶段文本
  String _getAgeGroupText(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.primary:
        return '小学';
      case AgeGroup.junior:
        return '初中';
      case AgeGroup.senior:
        return '高中';
    }
  }
}