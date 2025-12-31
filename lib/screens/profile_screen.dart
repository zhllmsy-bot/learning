import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/article_controller.dart';
import 'article_list_screen.dart';
import '../services/analytics_service.dart';
import '../common/enum/analytics_enum.dart';
import '../common/enum/article_list_filter_type.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 获取已初始化的控制器
    final articleController = Get.find<ArticleController>();

    return SingleChildScrollView(
      child: Column(
        children: [
          // 学习统计卡片
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 4.0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '学习统计',
                      style: TextStyle(
                        fontSize: 20.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // 统计数据网格
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12.0,
                      crossAxisSpacing: 16.0,
                      padding: const EdgeInsets.all(4.0),
                      children: [
                        _buildStatCard(
                          context,
                          '总文章数',
                          '${articleController.totalArticles.value}',
                          Icons.book,
                          Colors.blue,
                        ),
                        _buildStatCard(
                          context,
                          '已完成',
                          '${articleController.completedArticles.value}',
                          Icons.check_circle,
                          Colors.green,
                        ),
                        _buildStatCard(
                          context,
                          '待复习',
                          '${articleController.pendingReviewCount.value}',
                          Icons.alarm,
                          Colors.orange,
                        ),
                        _buildStatCard(
                          context,
                          '平均掌握程度',
                          '${(articleController.averageMasteryLevel.value * 100).toInt()}%',
                          Icons.star,
                          Colors.purple,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 设置选项
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 4.0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Column(
                children: [
                  _buildSettingItem(context, '关于应用', Icons.info, () {
                    // 跳转到关于页面
                    _showAboutDialog(context);
                  }),
                  _buildDivider(),
                  _buildSettingItem(context, '清除缓存', Icons.delete, () {
                    // 清除缓存
                    _showClearCacheDialog(context);
                  }),
                  _buildDivider(),
                  _buildSettingItem(
                    context,
                    '清除全部记录',
                    Icons.delete_forever,
                    () {
                      // 清除所有学习记录
                      _showClearAllRecordsDialog(context);
                    },
                  ),
                  _buildDivider(),
                  _buildSettingItem(context, '帮助与反馈', Icons.help, () {
                    // 跳转到帮助页面
                    _showHelpDialog(context);
                  }),
                  _buildDivider(),
                  _buildSettingItem(context, '退出登录', Icons.logout, () {
                    // 退出登录
                    _showLogoutDialog(context);
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 构建统计卡片
  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return GestureDetector(
      onTap: () {
        ArticleListFilterType? filterType;
        if (title == '总文章数') {
          filterType = ArticleListFilterType.all;
        } else if (title == '已完成') {
          filterType = ArticleListFilterType.completed;
        } else if (title == '待复习') {
          filterType = ArticleListFilterType.pendingReview;
        }

        if (filterType != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ArticleListScreen(filterType: filterType),
            ),
          );
        }
      },
      child: Card(
        elevation: 2.0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32.0, color: color),
              const SizedBox(height: 8.0),
              Text(
                title,
                style: const TextStyle(fontSize: 14.0, color: Colors.grey),
              ),
              const SizedBox(height: 4.0),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 构建设置项
  Widget _buildSettingItem(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios),
      onTap: onTap,
    );
  }

  // 构建分割线
  Widget _buildDivider() {
    return const Divider(
      height: 1.0,
      indent: 16.0,
      endIndent: 16.0,
      color: Colors.grey,
    );
  }

  // 显示关于对话框
  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('关于应用'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('学习助手 v1.0.0'),
              SizedBox(height: 8.0),
              Text('基于艾宾浩斯记忆曲线的学习应用，帮助您更高效地学习和复习古诗、散文、日记、小说、传记等优秀课文。'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }

  // 显示清除缓存对话框
  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('清除缓存'),
          content: const Text('确定要清除所有缓存数据吗？此操作不可恢复。'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                // 清除缓存逻辑
                // await articleController.clearCache();
                Navigator.pop(context);

                // 显示清除成功提示
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('缓存已清除')));
              },
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }

  // 显示帮助对话框
  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('帮助与反馈'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('1. 首页：展示推荐学习内容和待复习提醒'),
              SizedBox(height: 8.0),
              Text('2. 分类：按学习状态、难度、年龄阶段筛选文章'),
              SizedBox(height: 8.0),
              Text('3. 待复习：展示需要复习的文章列表'),
              SizedBox(height: 8.0),
              Text('4. 我的：查看学习统计和设置'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }

  // 显示退出登录对话框
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('退出登录'),
          content: const Text('确定要退出登录吗？'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                // 退出登录逻辑
                Navigator.pop(context);
              },
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }

  // 显示清除所有记录对话框
  void _showClearAllRecordsDialog(BuildContext context) {
    final articleController = Get.find<ArticleController>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('清除全部数据'),
          content: const Text('确定要清除所有学习记录和古诗吗？此操作不可恢复！'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                await articleController.clearAllRecords();
                await articleController.clearAllArticles();

                // 上报清除数据埋点
                await AnalyticsService().logEvent(
                  event: AnalyticsEvent.profileClearData,
                );

                Navigator.pop(context);
                // 显示清除成功提示
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('所有数据已清除'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }
}
