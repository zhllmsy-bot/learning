import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/article_controller.dart';
import '../services/poem_search_service.dart';
import '../models/article.dart';
import '../models/learning_status.dart';

class PoemSearchDialog extends StatefulWidget {
  const PoemSearchDialog({super.key});

  @override
  State<PoemSearchDialog> createState() => _PoemSearchDialogState();
}

class _PoemSearchDialogState extends State<PoemSearchDialog> {
  final TextEditingController _searchController = TextEditingController();
  final RxList<Article> _searchResults = RxList<Article>([]);
  final RxBool _isSearching = false.obs;
  final ArticleController _articleController = Get.find<ArticleController>();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.9,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '搜索古诗',
                style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16.0),

              // 搜索输入框
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: '输入古诗标题、作者或内容',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () async {
                      await _performSearch();
                    },
                  ),
                ),
                onSubmitted: (value) async {
                  await _performSearch();
                },
              ),
              const SizedBox(height: 16.0),

              // 搜索结果
              Expanded(
                child: Obx(() {
                  if (_isSearching.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (_searchResults.isEmpty) {
                    return const Center(child: Text('暂无搜索结果'));
                  }

                  return ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final poem = _searchResults[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      poem.title,
                                      style: const TextStyle(
                                        fontSize: 18.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    poem.author,
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8.0),
                              Text(
                                poem.content,
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 12.0),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      '难度: ${poem.difficulty}级',
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        color: Colors.grey[600],
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      _getAgeGroupText(poem.ageGroup),
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        color: Colors.grey[600],
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12.0),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () async {
                                    await _addPoemToDatabase(poem);
                                  },
                                  child: const Text('添加到本地'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
              const SizedBox(height: 16.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text('取消'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 执行搜索
  Future<void> _performSearch() async {
    final keyword = _searchController.text.trim();
    if (keyword.isEmpty) {
      return;
    }

    _isSearching.value = true;
    _searchResults.clear();

    final results = await PoemSearchService.searchPoems(keyword);
    _searchResults.addAll(results);

    _isSearching.value = false;
  }

  // 添加古诗到数据库
  Future<void> _addPoemToDatabase(Article poem) async {
    try {
      // 插入文章到数据库
      final insertedId = await _articleController.dbHelper.insertArticle(
        // 创建新的Article对象，id会被数据库自动生成
        Article(
          id: 0, // 0表示自动生成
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
      await _articleController.dbHelper.insertLearningStatus(initialStatus);

      // 更新控制器状态
      await _articleController.loadArticles();

      // 显示成功提示
      Get.snackbar(
        '成功',
        '古诗已添加到本地数据库',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // 关闭对话框 - 使用mounted检查避免BuildContext错误
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      // 使用GetX的日志工具替代print
      // Get.log('添加古诗失败: $e');

      // 显示失败提示
      Get.snackbar(
        '失败',
        '添加古诗失败，请重试',
        backgroundColor: Colors.red,
        colorText: Colors.white,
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
