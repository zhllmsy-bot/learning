import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/article.dart';
import '../models/learning_status.dart';
import '../controllers/article_controller.dart';

class PoemDetailDialog extends StatefulWidget {
  final Article poem;

  const PoemDetailDialog({super.key, required this.poem});

  @override
  State<PoemDetailDialog> createState() => _PoemDetailDialogState();
}

class _PoemDetailDialogState extends State<PoemDetailDialog> {
  bool _isAdding = false;

  @override
  Widget build(BuildContext context) {
    final ArticleController articleController = Get.find<ArticleController>();

    return AlertDialog(
      title: const Text('古诗详情'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题和作者
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.poem.title,
                    style: const TextStyle(fontSize: 24.0),
                  ),
                ),
                Flexible(
                  child: Text(
                    widget.poem.author,
                    style: TextStyle(fontSize: 18.0, color: Colors.grey[600]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),

            // 内容
            Text(
              widget.poem.content,
              style: const TextStyle(fontSize: 18.0, height: 2.0),
              maxLines: 10,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16.0),

            // 难度和年龄
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    '难度: ${widget.poem.difficulty}级',
                    style: TextStyle(fontSize: 16.0, color: Colors.grey[600]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Flexible(
                  child: Text(
                    _getAgeGroupText(widget.poem.ageGroup),
                    style: TextStyle(fontSize: 16.0, color: Colors.grey[600]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('取消'),
        ),
        ElevatedButton(
          onPressed: _isAdding
              ? null
              : () async {
                  setState(() {
                    _isAdding = true;
                  });

                  await _addPoemToDatabase(articleController, widget.poem);

                  if (mounted) {
                    setState(() {
                      _isAdding = false;
                    });
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
          ),
          child: _isAdding
              ? const SizedBox(
                  width: 20.0,
                  height: 20.0,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.0,
                  ),
                )
              : const Text('新增'),
        ),
      ],
    );
  }

  // 添加古诗到数据库
  Future<void> _addPoemToDatabase(
    ArticleController controller,
    Article poem,
  ) async {
    try {
      // 插入文章到数据库
      final insertedId = await controller.dbHelper.insertArticle(
        Article(
          title: poem.title,
          content: poem.content,
          author: poem.author,
          type: poem.type,
          difficulty: poem.difficulty,
          ageGroup: poem.ageGroup,
          createdAt: DateTime.now(),
        ),
      );

      // 初始化学习状态
      final initialStatus = LearningStatus.initial(insertedId);
      await controller.dbHelper.insertLearningStatus(initialStatus);

      // 更新控制器状态
      await controller.loadArticles();

      // 显示成功提示
      Get.snackbar(
        '成功',
        '古诗已添加到本地数据库',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // 关闭对话框
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      // 显示详细的失败提示
      Get.snackbar(
        '失败',
        '添加古诗失败: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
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
