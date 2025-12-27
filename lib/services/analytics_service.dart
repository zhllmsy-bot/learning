import 'package:flutter/foundation.dart';
import '../common/enum/analytics_enum.dart';
import '../common/utils/analytics_utils.dart';

/// 埋点管理单例类
class AnalyticsService {
  // 单例模式：保证全局唯一实例
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  /// 初始化埋点服务（建议在main.dart中用户同意隐私政策后调用）
  Future<void> initialize({
    bool isDebug = false, // 开发环境true，生产环境false
    bool pageAutoTrack = true, // 开启页面自动埋点
    bool eventAutoTrack = false, // 关闭按钮自动埋点（按需开启）
  }) async {
    try {
      // 添加超时机制，防止初始化卡住
      await Future.delayed(Duration.zero).timeout(
        Duration(seconds: 5),
        onTimeout: () {
          print("埋点服务初始化超时，跳过初始化");
        },
      );

      // 这里可以添加具体的埋点平台初始化代码
      // 例如友盟、Firebase等
      if (isDebug) print("埋点服务初始化成功");
    } catch (e, stack) {
      print("埋点服务初始化失败：$e，堆栈：$stack");
      // 可选：上报到崩溃监控（如Bugly），不影响主流程
    }
  }

  /// 自定义事件上报（核心方法）
  Future<void> logEvent({
    required AnalyticsEvent event,
    Map<AnalyticsParam, dynamic>? parameters,
  }) async {
    // 1. 入参校验：避免空事件名
    final eventName = AnalyticsUtils.eventToString(event);
    if (eventName.isEmpty) {
      print("埋点错误：事件名不能为空");
      return;
    }

    // 2. 转换并过滤null属性
    final paramMap = _convertParameters(parameters);
    final validProps = _filterNullProperties(paramMap);

    try {
      // 这里可以添加具体的埋点平台上报代码
      // 例如友盟：UMShareAPI.getPlatformInfo()
      // 例如Firebase: FirebaseAnalytics.instance.logEvent(name: eventName, parameters: validProps);
      if (kDebugMode) {
        print("事件上报成功：$eventName，属性：$validProps");
      }
    } catch (e, stack) {
      print("事件上报失败：$eventName，错误：$e，堆栈：$stack");
      // 仅记录日志，不抛出异常，避免埋点影响主流程
    }
  }

  /// 页面浏览埋点
  Future<void> logPageView({
    required String pageName,
    Map<AnalyticsParam, dynamic>? parameters,
  }) async {
    try {
      // 这里可以添加具体的页面上报代码
      // 例如友盟：UmengAnalyticsPlugin.pageStart(pageName);
      if (kDebugMode) print("页面上报成功：$pageName");
    } catch (e) {
      print("上报页面进入失败：$pageName，错误：$e");
    }
  }

  /// 页面退出埋点
  Future<void> logPageEnd({required String pageName}) async {
    try {
      // 这里可以添加具体的页面退出上报代码
      // 例如友盟：UmengAnalyticsPlugin.pageEnd(pageName);
      if (kDebugMode) print("页面退出上报成功：$pageName");
    } catch (e) {
      print("上报页面退出失败：$pageName，错误：$e");
    }
  }

  /// 错误埋点
  Future<void> logError({
    required String errorMessage,
    String? errorCode,
    Map<AnalyticsParam, dynamic>? parameters,
  }) async {
    await logEvent(
      event: AnalyticsEvent.appLaunch, // 这里可以根据实际情况调整
      parameters: {
        ...?parameters,
        AnalyticsParam.errorMessage: errorMessage,
        if (errorCode != null) AnalyticsParam.errorCode: errorCode,
      },
    );
  }

  /// 设置用户唯一标识（登录后调用）
  Future<void> setUserID(String userId) async {
    try {
      // 这里可以添加具体的用户标识设置代码
      // 例如友盟：UmengAnalyticsPlugin.signIn(userId);
      if (kDebugMode) print("设置用户ID成功：$userId");
    } catch (e) {
      print("设置用户ID失败：$e");
    }
  }

  /// 清除用户标识（退出登录时调用）
  Future<void> clearUserID() async {
    try {
      // 这里可以添加具体的用户标识清除代码
      // 例如友盟：UmengAnalyticsPlugin.signOff();
    } catch (e) {
      print("清除用户ID失败：$e");
    }
  }

  // 将参数枚举转换为字符串键的Map
  Map<String, dynamic> _convertParameters(
    Map<AnalyticsParam, dynamic>? parameters,
  ) {
    if (parameters == null) return {};

    return parameters.map((key, value) {
      return MapEntry(AnalyticsUtils.paramToString(key), value);
    });
  }

  /// 私有方法：过滤属性中的null值
  Map<String, dynamic> _filterNullProperties(Map<String, dynamic> props) {
    final validMap = <String, dynamic>{};
    props.forEach((key, value) {
      if (value != null) {
        validMap[key] = value;
      } else {
        print("埋点警告：属性[$key]值为null，已过滤");
      }
    });
    return validMap;
  }
}
