import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widgets/article_card.dart';
import '../models/article.dart';
import '../models/learning_status.dart';
import '../controllers/article_controller.dart';

// 分类选项枚举
enum CategoryOption {
  all, // 全部
  completed, // 已学习
  notStarted, // 未学习
}

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  CategoryOption _selectedCategory = CategoryOption.all;
  int? _selectedDifficulty;
  AgeGroup? _selectedAgeGroup;
  bool _filtersExpanded = false; // Track if filters are expanded

  @override
  Widget build(BuildContext context) {
    // 获取已初始化的控制器
    final articleController = Get.find<ArticleController>();

    return Column(
      children: [
        // 分类筛选
        Container(
          padding: const EdgeInsets.all(16.0),
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 学习状态分类
              const Text(
                '学习状态',
                style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8.0),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: CategoryOption.values.map((option) {
                    final isSelected = _selectedCategory == option;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedCategory = option;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSelected
                              ? Colors.deepPurple
                              : Colors.grey[200],
                          foregroundColor: isSelected
                              ? Colors.white
                              : Colors.black,
                        ),
                        child: Text(_getCategoryText(option)),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Expand button - only show when collapsed
              if (!_filtersExpanded) ...[
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        _filtersExpanded = !_filtersExpanded;
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _filtersExpanded ? '收起筛选' : '展开筛选',
                          style: TextStyle(color: Colors.deepPurple),
                        ),
                        Icon(
                          _filtersExpanded
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          color: Colors.deepPurple,
                          size: 16.0,
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              // 难度筛选 - 仅在展开时显示
              if (_filtersExpanded) ...[
                const SizedBox(height: 16.0),
                const Text(
                  '难度级别',
                  style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8.0),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // 全部难度
                      Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _selectedDifficulty = null;
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _selectedDifficulty == null
                                ? Colors.deepPurple
                                : Colors.grey[200],
                            foregroundColor: _selectedDifficulty == null
                                ? Colors.white
                                : Colors.black,
                          ),
                          child: const Text('全部'),
                        ),
                      ),
                      // 1-5级难度
                      for (int i = 1; i <= 5; i++) ...[
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _selectedDifficulty = i;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _selectedDifficulty == i
                                  ? Colors.deepPurple
                                  : Colors.grey[200],
                              foregroundColor: _selectedDifficulty == i
                                  ? Colors.white
                                  : Colors.black,
                            ),
                            child: Text('$i级'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // 年龄阶段筛选 - 仅在展开时显示
                const SizedBox(height: 16.0),
                const Text(
                  '年龄阶段',
                  style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8.0),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // 全部年龄阶段
                      Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _selectedAgeGroup = null;
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _selectedAgeGroup == null
                                ? Colors.deepPurple
                                : Colors.grey[200],
                            foregroundColor: _selectedAgeGroup == null
                                ? Colors.white
                                : Colors.black,
                          ),
                          child: const Text('全部'),
                        ),
                      ),
                      // 小学、初中、高中
                      for (final ageGroup in AgeGroup.values) ...[
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _selectedAgeGroup = ageGroup;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _selectedAgeGroup == ageGroup
                                  ? Colors.deepPurple
                                  : Colors.grey[200],
                              foregroundColor: _selectedAgeGroup == ageGroup
                                  ? Colors.white
                                  : Colors.black,
                            ),
                            child: Text(_getAgeGroupText(ageGroup)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Collapse button - only show when expanded, below age group filter
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        _filtersExpanded = !_filtersExpanded;
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _filtersExpanded ? '收起筛选' : '展开筛选',
                          style: TextStyle(color: Colors.deepPurple),
                        ),
                        Icon(
                          _filtersExpanded
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          color: Colors.deepPurple,
                          size: 16.0,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        // 文章列表
        Expanded(
          child: Obx(() {
            // 根据筛选条件过滤文章
            List<Article> filteredArticles = List.from(
              articleController.articles,
            );

            // 应用难度和年龄阶段筛选
            filteredArticles = filteredArticles.where((article) {
              final matchesDifficulty =
                  _selectedDifficulty == null ||
                  article.difficulty == _selectedDifficulty;
              final matchesAgeGroup =
                  _selectedAgeGroup == null ||
                  article.ageGroup == _selectedAgeGroup;
              return matchesDifficulty && matchesAgeGroup;
            }).toList();

            // 应用学习状态筛选
            filteredArticles = filteredArticles.where((article) {
              final status = articleController.statusMap[article.id];
              switch (_selectedCategory) {
                case CategoryOption.completed:
                  return status?.state == LearningState.completed;
                case CategoryOption.notStarted:
                  return status == null ||
                      status.state == LearningState.notStarted;
                default:
                  return true;
              }
            }).toList();

            return RefreshIndicator(
              onRefresh: () async {
                await articleController.loadArticles();
              },
              child: filteredArticles.isEmpty
                  ? const Center(child: Text('没有找到相关文章'))
                  : ListView.builder(
                      itemCount: filteredArticles.length,
                      itemBuilder: (context, index) {
                        final article = filteredArticles[index];
                        return ArticleCard(
                          article: article,
                          status: articleController.statusMap[article.id],
                          onMarkAsMemorized: () =>
                              articleController.markAsMemorized(article),
                          onMarkAsReviewed: () =>
                              articleController.markAsReviewed(article),
                        );
                      },
                    ),
            );
          }),
        ),
      ],
    );
  }

  // 获取分类文本
  String _getCategoryText(CategoryOption option) {
    switch (option) {
      case CategoryOption.all:
        return '全部';
      case CategoryOption.completed:
        return '已学习';
      case CategoryOption.notStarted:
        return '未学习';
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
