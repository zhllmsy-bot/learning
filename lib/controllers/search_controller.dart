import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article.dart';
import '../services/poem_search_service.dart';

class SearchController extends GetxController {
  // 搜索文本控制器
  final searchTextController = TextEditingController();

  // 搜索状态
  final isSearching = false.obs;
  final hasSearched = false.obs;
  final searchResults = <Article>[].obs;

  // 缓存相关
  final cachedSearchKeyword = ''.obs;
  final cachedSearchResults = <Article>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadCachedSearchResults();
  }

  // 加载缓存的搜索结果
  Future<void> _loadCachedSearchResults() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedKeyword = prefs.getString('last_search_keyword');
    final cachedResultsJson = prefs.getString('last_search_results');

    if (cachedKeyword != null && cachedResultsJson != null) {
      cachedSearchKeyword.value = cachedKeyword;
      searchTextController.text = cachedKeyword;

      try {
        final List<dynamic> decodedList = json.decode(cachedResultsJson);
        final articles = decodedList
            .map((item) => Article.fromJson(item as Map<String, dynamic>))
            .toList();
        cachedSearchResults.assignAll(articles);

        // 默认展示缓存结果
        searchResults.assignAll(articles);
        hasSearched.value = true;
      } catch (e) {
        Get.log('Failed to parse cached search results: $e');
      }
    }
  }

  // 缓存搜索结果
  Future<void> _cacheSearchResults(
    String keyword,
    List<Article> results,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_search_keyword', keyword);
    await prefs.setString('last_search_results', json.encode(results));

    cachedSearchKeyword.value = keyword;
    cachedSearchResults.value = results;
  }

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

      // 缓存搜索结果
      await _cacheSearchResults(keyword, results);
    } catch (e) {
      Get.log('搜索失败: $e');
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
