import '../enum/analytics_enum.dart';

// 埋点工具类
class AnalyticsUtils {
  // 通用枚举转字符串私有辅助方法
  static String _enumToString(Object enumValue) {
    return enumValue.toString().split('.').last;
  }

  // 将事件枚举转换为字符串
  static String eventToString(AnalyticsEvent event) {
    return _enumToString(event);
  }

  // 将参数枚举转换为字符串
  static String paramToString(AnalyticsParam param) {
    return _enumToString(param);
  }

  // 将渠道枚举转换为字符串
  static String channelToString(AnalyticsChannel channel) {
    return _enumToString(channel);
  }
}
