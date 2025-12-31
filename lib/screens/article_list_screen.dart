import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widgets/article_card.dart';
import '../controllers/article_controller.dart';
import '../common/enum/article_list_filter_type.dart';

/// 文章列表页面，支持分页加载和筛选
class ArticleListScreen extends StatefulWidget {
  final ArticleListFilterType? filterType;

  const ArticleListScreen({
    super.key,
    this.filterType = ArticleListFilterType.all,
  });

  @override
  State<ArticleListScreen> createState() => _ArticleListScreenState();
}

class _ArticleListScreenState extends State<ArticleListScreen> {
  // 获取已初始化的控制器
  final ArticleController articleController = Get.find<ArticleController>();

  // 分页相关
  final int _pageSize = 10;
  int _currentPage = 0;
  bool _isLoading = false;
  bool _hasMore = true;
  List<dynamic> _paginatedArticles = [];
  List<dynamic> _filteredArticles = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();

    // 添加滚动监听，实现上拉加载更多
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        _loadMoreArticles();
      }
    });
  }

  // 加载初始数据
  Future<void> _loadInitialData() async {
    _currentPage = 0;
    _paginatedArticles = [];
    _hasMore = true;

    // 根据筛选类型加载不同的文章列表
    switch (widget.filterType) {
      case ArticleListFilterType.all:
        _filteredArticles = articleController.articles;
        break;
      case ArticleListFilterType.completed:
        _filteredArticles = await articleController.getCompletedArticles();
        break;
      case ArticleListFilterType.pendingReview:
        _filteredArticles = await articleController.getPendingReviewArticles();
        break;
      case null:
        _filteredArticles = articleController.articles;
        break;
    }

    _loadMoreArticles();
  }

  // 加载更多文章
  Future<void> _loadMoreArticles() async {
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // 计算当前页的起始和结束索引
      final startIndex = _currentPage * _pageSize;
      final endIndex = startIndex + _pageSize;

      // 确保endIndex不超过总文章数
      final actualEndIndex = endIndex > _filteredArticles.length
          ? _filteredArticles.length
          : endIndex;

      // 获取当前页的文章
      final currentPageArticles = _filteredArticles.sublist(
        startIndex,
        actualEndIndex,
      );

      // 添加到分页列表
      setState(() {
        _paginatedArticles.addAll(currentPageArticles);
        _currentPage++;

        // 检查是否还有更多文章
        _hasMore = actualEndIndex < _filteredArticles.length;
      });
    } catch (e) {
      print('加载更多文章失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // 滚动控制器，用于实现下拉刷新和上拉加载更多
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    // 根据筛选类型获取标题
    String title;
    switch (widget.filterType) {
      case ArticleListFilterType.all:
        title = '所有文章';
        break;
      case ArticleListFilterType.completed:
        title = '已完成';
        break;
      case ArticleListFilterType.pendingReview:
        title = '待复习';
        break;
      case null:
        title = '所有文章';
        break;
    }

    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: true),
      body: Obx(() {
        // 当文章列表数据变化时，重新加载初始数据
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _loadInitialData();
        });

        if (articleController.articles.isEmpty) {
          return const Center(child: Text('暂无文章'));
        }

        return RefreshIndicator(
          onRefresh: () async {
            // 重新加载所有文章
            await articleController.loadArticles();
            _loadInitialData();
          },
          child: ListView.builder(
            controller: _scrollController,
            itemCount: _paginatedArticles.length + (_hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index < _paginatedArticles.length) {
                final article = _paginatedArticles[index];
                return ArticleCard(
                  article: article,
                  status: articleController.statusMap[article.id],
                  onMarkAsMemorized: () =>
                      articleController.markAsMemorized(article),
                  onMarkAsReviewed: () =>
                      articleController.markAsReviewed(article),
                );
              } else {
                // 显示加载更多指示器
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : const Text('没有更多文章了'),
                  ),
                );
              }
            },
          ),
        );
      }),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
