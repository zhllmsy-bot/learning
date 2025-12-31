import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/article.dart';
import '../models/learning_status.dart';
import '../utils/ebbinghaus.dart';
import '../controllers/article_controller.dart';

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
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              ),
              const SizedBox(height: 16.0),
              Text(
                article.content,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 8,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16.0),
              const Text(
                '文章ID无效，无法显示完整信息',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
      );
    }

    final currentStatus = status ?? LearningStatus.initial(article.id!);
    final reviewStatusText = Ebbinghaus.getReviewStatusText(currentStatus);
    final learningStateText = Ebbinghaus.getLearningStateText(
      currentStatus.state,
    );
    final masteryLevelText = Ebbinghaus.getMasteryLevelText(
      currentStatus.masteryLevel,
    );

    return Card(
      margin: const EdgeInsets.all(16.0),
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 文章标题和作者
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        article.title,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        '作者：${article.author}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert),
                  onPressed: () {
                    _showMoreMenu(context);
                  },
                ),
              ],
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
            GestureDetector(
              onTap: () {
                _showArticleDetailDialog(context);
              },
              child: Container(
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.content,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 8,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(
                          Icons.expand_more,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4.0),
                        Text(
                          '点击查看全文',
                          style: TextStyle(
                            fontSize: 12.0,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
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
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: Colors.blue[800]),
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

  // 显示文章详情 dialog
  void _showArticleDetailDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.9,
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 标题栏
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12.0),
                      topRight: Radius.circular(12.0),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          article.title,
                          style: const TextStyle(
                            fontSize: 20.0,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                ),

                // 作者信息
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.person, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4.0),
                      Text(
                        '作者：${article.author}',
                        style: TextStyle(
                          fontSize: 14.0,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),

                // 分类标签
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: [
                      _buildTag(context, _getArticleTypeText(article.type)),
                      _buildTag(context, '难度：${article.difficulty}级'),
                      _buildTag(context, _getAgeGroupText(article.ageGroup)),
                    ],
                  ),
                ),

                const SizedBox(height: 8.0),

                // 内容区域（支持滚动）
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(8.0),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Text(
                        article.content,
                        style: const TextStyle(
                          fontSize: 16.0,
                          height: 1.8,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),

                // 底部按钮
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: const Text('关闭'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 显示更多操作菜单
  void _showMoreMenu(BuildContext context) {
    final articleController = Get.find<ArticleController>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('操作'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('删除'),
                onTap: () {
                  Navigator.of(context).pop();
                  _showDeleteConfirmDialog(context, articleController);
                },
              ),
              ListTile(
                leading: const Icon(Icons.refresh, color: Colors.blue),
                title: const Text('重置学习状态'),
                onTap: () {
                  Navigator.of(context).pop();
                  _showResetConfirmDialog(context, articleController);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // 显示删除确认对话框
  void _showDeleteConfirmDialog(
    BuildContext context,
    ArticleController articleController,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('确认删除'),
          content: Text('确定要删除《${article.title}》吗？'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                articleController.deleteArticle(article);
                Get.snackbar(
                  '删除成功',
                  '《${article.title}》已删除',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('删除'),
            ),
          ],
        );
      },
    );
  }

  // 显示重置确认对话框
  void _showResetConfirmDialog(
    BuildContext context,
    ArticleController articleController,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('确认重置'),
          content: Text('确定要重置《${article.title}》的学习状态吗？'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                articleController.resetArticleStatus(article);
                Get.snackbar(
                  '重置成功',
                  '《${article.title}》的学习状态已重置',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.blue),
              child: const Text('重置'),
            ),
          ],
        );
      },
    );
  }
}
