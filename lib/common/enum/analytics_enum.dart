// 埋点事件枚举
enum AnalyticsEvent {
  clickBottomNavCount('click_bottom_nav_count'), // 点击底部导航栏次数
  // 首页
  homePageView('home_page_view'), // 首页展示
  homeArticleClick('home_article_click'), // 首页文章点击
  homeArticleMemorized('home_article_memorized'), // 首页文章标记为已背诵
  homeArticleReviewed('home_article_reviewed'), // 首页文章标记为已复习
  // 分类页
  categoryPageView('category_page_view'), // 分类页展示
  categoryFilterApply('category_filter_apply'), // 分类筛选应用
  categorySortChange('category_sort_change'), // 分类排序变更
  categoryViewToggle('category_view_toggle'), // 分类视图切换
  categoryArticleClick('category_article_click'), // 分类页文章点击
  categoryArticleMemorized('category_article_memorized'), // 分类页文章标记为已背诵
  categoryArticleReviewed('category_article_reviewed'), // 分类页文章标记为已复习
  // 搜索页
  searchPageView('search_page_view'), // 搜索页展示
  searchSubmit('search_submit'), // 搜索提交
  searchResultClick('search_result_click'), // 搜索结果点击
  // 个人页
  profilePageView('profile_page_view'), // 个人页展示
  profileClearData('profile_clear_data'), // 清除全部数据
  profileStatView('profile_stat_view'), // 统计数据查看
  // 文章详情页
  articleDetailView('article_detail_view'), // 文章详情展示
  articleMemorized('article_memorized'), // 文章标记为已背诵
  articleReviewed('article_reviewed'), // 文章标记为已复习
  articleShare('article_share'), // 文章分享
  articleFavorite('article_favorite'), // 文章收藏
  // 系统
  appLaunch('app_launch'), // 应用启动
  appExit('app_exit'), // 应用退出
  appBackground('app_background'), // 应用后台
  appForeground('app_foreground'); // 应用前台

  final String eventName;

  // ✅ 修复：构造函数声明接收 String 类型的位置参数
  const AnalyticsEvent(this.eventName); // 关键：添加 this.eventName 接收参数
}

// 埋点参数key枚举
enum AnalyticsParam {
  articleId, // 文章ID
  articleTitle, // 文章标题
  articleType, // 文章类型
  articleDifficulty, // 文章难度
  articleAgeGroup, // 文章适用年龄组

  filterCategory, // 筛选分类
  filterDifficulty, // 筛选难度
  filterAgeGroup, // 筛选年龄组
  filterLearningState, // 筛选学习状态

  sortType, // 排序类型
  viewType, // 视图类型

  searchKeyword, // 搜索关键词
  searchResultCount, // 搜索结果数量

  userId, // 用户ID
  userAge, // 用户年龄
  userGrade, // 用户年级

  eventTime, // 事件时间
  pageName, // 页面名称

  success, // 是否成功
  errorCode, // 错误码
  errorMessage, // 错误信息
  navIndex, // 索引
}

// 埋点渠道枚举
enum AnalyticsChannel {
  umeng, // 友盟
  firebase, // Firebase
  custom, // 自定义
}
