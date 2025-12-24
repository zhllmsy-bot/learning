import 'package:flutter/material.dart';
import '../models/article.dart';
import '../models/learning_status.dart';
import '../utils/ebbinghaus.dart';

class ArticleCard extends StatelessWidget {
  final Article article;
  final LearningStatus? status;
  final VoidCallback onMarkAsMemorized;
  final VoidCallback onMarkAsReviewed;

  const ArticleCard({
    super.key,
    required this.article,
    required this.status,
    required this.onMarkAsMemorized,
    required this.onMarkAsReviewed,
  });

  @override
  Widget build(BuildContext context) {
    if (article.id == null) {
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
              const SizedBox(height: 16.0),
              Text(
                article.content,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 8,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16.0),
              const Text('文章ID无效，无法显示完整信息', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      );
    }
    
    final currentStatus = status ?? LearningStatus.initial(article.id!);
    final reviewStatusText = Ebbinghaus.getReviewStatusText(currentStatus);
    final learningStateText = Ebbinghaus.getLearningStateText(currentStatus.state);
    final masteryLevelText = Ebbinghaus.getMasteryLevelText(currentStatus.masteryLevel);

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
                maxLines: 8,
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
                        '学习状态：$learningStateText',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        '复习状态：$reviewStatusText',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        '掌握程度：$masteryLevelText',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  Text(
                    '复习次数：${currentStatus.reviewCount}',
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
                    onPressed: onMarkAsReviewed,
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
                    onPressed: onMarkAsMemorized,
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
