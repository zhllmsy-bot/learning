import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/article.dart';
import '../services/poem_search_service.dart';

class SearchController extends GetxController {
  // 搜索文本控制器
  final searchTextController = TextEditingController();

  // 搜索状态
  final isSearching = false.obs;
  final hasSearched = false.obs;
  final searchResults = <Article>[].obs;

  // 执行搜索
  Future<void> performSearch() async {
    final keyword = searchTextController.text.trim();
    if (keyword.isEmpty) {
      return;
    }

    // 更新搜索状态
    isSearching.value = true;
    hasSearched.value = true;
    searchResults.clear();

    // 调用搜索服务
    try {
      final results = await PoemSearchService.searchPoems(keyword);
      searchResults.assignAll(results);
    } catch (e) {
      // 使用GetX的日志工具替代print
      // Get.log('搜索失败: $e');
    } finally {
      isSearching.value = false;
    }
  }

  // 清理资源
  @override
  void dispose() {
    searchTextController.dispose();
    super.dispose();
  }
}
