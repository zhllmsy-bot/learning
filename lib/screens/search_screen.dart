import 'package:flutter/material.dart' hide SearchController;
import 'package:get/get.dart';
import '../controllers/search_controller.dart';
import '../models/article.dart';
import '../widgets/poem_detail_dialog.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 创建并获取SearchController实例
    final searchController = Get.put(SearchController());

    return Scaffold(
      appBar: AppBar(title: const Text('搜索古诗'), centerTitle: true),
      body: Column(
        children: [
          // 顶部搜索栏
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: searchController.searchTextController,
              decoration: InputDecoration(
                labelText: '输入古诗标题、作者或内容',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () async {
                    await searchController.performSearch();
                  },
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (value) async {
                await searchController.performSearch();
              },
            ),
          ),

          // 搜索结果列表
          Expanded(
            child: Obx(() {
              // 搜索中状态
              if (searchController.isSearching.value) {
                return const Center(child: CircularProgressIndicator());
              }

              // 已搜索但无结果
              if (searchController.hasSearched.value &&
                  searchController.searchResults.isEmpty) {
                return const Center(child: Text('未找到相关古诗'));
              }

              // 未搜索状态
              if (!searchController.hasSearched.value) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search, size: 80.0, color: Colors.deepPurple),
                      SizedBox(height: 16.0),
                      Text(
                        '搜索古诗',
                        style: TextStyle(
                          fontSize: 24.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8.0),
                      Text(
                        '输入关键词搜索古诗，点击结果查看详情',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              // 搜索结果列表
              return ListView.builder(
                itemCount: searchController.searchResults.length,
                itemBuilder: (context, index) {
                  final poem = searchController.searchResults[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: InkWell(
                      onTap: () {
                        // 打开详情对话框
                        showDialog(
                          context: context,
                          builder: (context) => PoemDetailDialog(poem: poem),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  poem.title,
                                  style: const TextStyle(
                                    fontSize: 18.0,
                                    fontWeight: FontWeight.bold,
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
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: Colors.grey[800]),
                            ),
                            const SizedBox(height: 12.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '难度: ${poem.difficulty}级',
                                  style: TextStyle(
                                    fontSize: 14.0,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                Text(
                                  _getAgeGroupText(poem.ageGroup),
                                  style: TextStyle(
                                    fontSize: 14.0,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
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
