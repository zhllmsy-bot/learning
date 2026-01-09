import 'package:flutter/material.dart';
import 'package:tencent_cloud_chat_sdk/enum/V2TimSDKListener.dart';
import 'package:tencent_cloud_chat_sdk/enum/history_msg_get_type_enum.dart';
import 'package:tencent_cloud_chat_sdk/enum/log_level_enum.dart';
import 'package:tencent_cloud_chat_sdk/models/v2_tim_conversation.dart';
import 'package:tencent_cloud_chat_sdk/models/v2_tim_message.dart';
import 'package:tencent_cloud_chat_sdk/models/v2_tim_user_full_info.dart';
import 'package:tencent_cloud_chat_sdk/models/v2_tim_user_status.dart';
import 'package:tencent_cloud_chat_sdk/tencent_im_sdk_plugin.dart';
import 'package:learn/models/conversation.dart';
import 'package:learn/models/chat_message.dart';

class IMService {
  static final IMService _instance = IMService._internal();
  factory IMService() => _instance;
  static IMService get instance => _instance;
  IMService._internal();

  final int sdkAppID = 1600120986;
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  V2TimSDKListener? _sdkListener;

  final Map<String, Function> _callbacks = {};

  void _registerCallback(String key, Function callback) {
    _callbacks[key] = callback;
  }

  void _executeCallback(String key, dynamic params) {
    final callback = _callbacks[key];
    if (callback != null) {
      callback(params);
    }
  }

  void setConnectFailedCallback(Function(int code, String error) callback) {
    _registerCallback('onConnectFailed', callback);
  }

  void setConnectSuccessCallback(Function() callback) {
    _registerCallback('onConnectSuccess', callback);
  }

  void setConnectingCallback(Function() callback) {
    _registerCallback('onConnecting', callback);
  }

  void setKickedOfflineCallback(Function() callback) {
    _registerCallback('onKickedOffline', callback);
  }

  void setSelfInfoUpdatedCallback(Function(V2TimUserFullInfo info) callback) {
    _registerCallback('onSelfInfoUpdated', callback);
  }

  void setUserSigExpiredCallback(Function() callback) {
    _registerCallback('onUserSigExpired', callback);
  }

  void setUserStatusChangedCallback(Function(List<V2TimUserStatus> userStatusList) callback) {
    _registerCallback('onUserStatusChanged', callback);
  }

  Future<bool> initSDK({
    LogLevelEnum logLevel = LogLevelEnum.V2TIM_LOG_ALL,
  }) async {
    if (_isInitialized) {
      debugPrint('IM SDK 已经初始化');
      return true;
    }

    _sdkListener = V2TimSDKListener(
      onConnectFailed: (int code, String error) {
        debugPrint('IM SDK 连接失败: $code - $error');
        _executeCallback('onConnectFailed', [code, error]);
      },
      onConnectSuccess: () {
        debugPrint('IM SDK 连接成功');
        _executeCallback('onConnectSuccess', null);
      },
      onConnecting: () {
        debugPrint('IM SDK 正在连接...');
        _executeCallback('onConnecting', null);
      },
      onKickedOffline: () {
        debugPrint('IM SDK 被踢下线');
        _executeCallback('onKickedOffline', null);
      },
      onSelfInfoUpdated: (V2TimUserFullInfo info) {
        debugPrint('当前用户资料更新通知: $info');
        _executeCallback('onSelfInfoUpdated', info);
      },
      onUserSigExpired: () {
        debugPrint('IM SDK UserSig 已过期');
        _executeCallback('onUserSigExpired', null);
      },
      onUserStatusChanged: (List<V2TimUserStatus> userStatusList) {
        debugPrint('用户状态变化通知: $userStatusList');
        _executeCallback('onUserStatusChanged', userStatusList);
      },
    );

    try {
      final initSDKRes = await TencentImSDKPlugin.v2TIMManager.initSDK(
        sdkAppID: sdkAppID,
        loglevel: logLevel,
        listener: _sdkListener,
      );

      if (initSDKRes.code == 0) {
        _isInitialized = true;
        debugPrint('IM SDK 初始化成功');
        return true;
      } else {
        debugPrint('IM SDK 初始化失败: ${initSDKRes.code} - ${initSDKRes.desc}');
        return false;
      }
    } catch (e) {
      debugPrint('IM SDK 初始化异常: $e');
      return false;
    }
  }

  Future<bool> login({
    required String userID,
    required String userSig,
  }) async {
    if (!_isInitialized) {
      debugPrint('IM SDK 未初始化，请先调用 initSDK()');
      return false;
    }

    try {
      final loginRes = await TencentImSDKPlugin.v2TIMManager.login(
        userID: userID,
        userSig: userSig,
      );

      if (loginRes.code == 0) {
        debugPrint('IM SDK 登录成功: $userID');
        return true;
      } else {
        debugPrint('IM SDK 登录失败: ${loginRes.code} - ${loginRes.desc}');
        return false;
      }
    } catch (e) {
      debugPrint('IM SDK 登录异常: $e');
      return false;
    }
  }

  Future<bool> logout() async {
    if (!_isInitialized) {
      debugPrint('IM SDK 未初始化');
      return false;
    }

    try {
      final logoutRes = await TencentImSDKPlugin.v2TIMManager.logout();

      if (logoutRes.code == 0) {
        debugPrint('IM SDK 登出成功');
        return true;
      } else {
        debugPrint('IM SDK 登出失败: ${logoutRes.code} - ${logoutRes.desc}');
        return false;
      }
    } catch (e) {
      debugPrint('IM SDK 登出异常: $e');
      return false;
    }
  }

  Future<String?> getLoginUser() async {
    if (!_isInitialized) {
      debugPrint('IM SDK 未初始化');
      return null;
    }

    try {
      final getLoginUserRes = await TencentImSDKPlugin.v2TIMManager.getLoginUser();

      if (getLoginUserRes.code == 0) {
        return getLoginUserRes.data;
      } else {
        debugPrint('获取登录用户失败: ${getLoginUserRes.code} - ${getLoginUserRes.desc}');
        return null;
      }
    } catch (e) {
      debugPrint('获取登录用户异常: $e');
      return null;
    }
  }

  void dispose() {
    _callbacks.clear();
    _isInitialized = false;
    _sdkListener = null;
    debugPrint('IM SDK 服务已释放');
  }

  Future<List<Conversation>> getConversationList() async {
    if (!_isInitialized) {
      debugPrint('IM SDK 未初始化');
      return [];
    }

    try {
      final result = await TencentImSDKPlugin.v2TIMManager.getConversationManager().getConversationList(
        nextSeq: '0',
        count: 100,
      );
      if (result.code == 0 && result.data != null) {
        return result.data!.conversationList?.map((e) => Conversation.fromV2TimConversation(e)).toList() ?? [];
      } else {
        debugPrint('获取会话列表失败: ${result.code} - ${result.desc}');
        return [];
      }
    } catch (e) {
      debugPrint('获取会话列表异常: $e');
      return [];
    }
  }

  Future<bool> deleteConversation(String conversationID) async {
    if (!_isInitialized) {
      debugPrint('IM SDK 未初始化');
      return false;
    }

    try {
      final result = await TencentImSDKPlugin.v2TIMManager.getConversationManager().deleteConversation(
        conversationID: conversationID,
      );
      if (result.code == 0) {
        debugPrint('删除会话成功: $conversationID');
        return true;
      } else {
        debugPrint('删除会话失败: ${result.code} - ${result.desc}');
        return false;
      }
    } catch (e) {
      debugPrint('删除会话异常: $e');
      return false;
    }
  }

  Future<List<ChatMessage>> getMessageList(String conversationID, {int count = 20}) async {
    if (!_isInitialized) {
      debugPrint('IM SDK 未初始化');
      return [];
    }

    try {
      final result = await TencentImSDKPlugin.v2TIMManager.getMessageManager().getHistoryMessageList(
        getType: HistoryMsgGetTypeEnum.V2TIM_GET_CLOUD_OLDER_MSG,
        userID: conversationID.startsWith('c2c_') ? conversationID.substring(4) : '',
        groupID: conversationID.startsWith('group_') ? conversationID.substring(6) : '',
        count: count,
      );
      if (result.code == 0 && result.data != null) {
        return result.data!.map((e) => ChatMessage.fromV2TimMessage(e)).toList();
      } else {
        debugPrint('获取消息列表失败: ${result.code} - ${result.desc}');
        return [];
      }
    } catch (e) {
      debugPrint('获取消息列表异常: $e');
      return [];
    }
  }

  Future<V2TimMessage?> sendTextMessage(String conversationID, String text) async {
    if (!_isInitialized) {
      debugPrint('IM SDK 未初始化');
      return null;
    }

    try {
      final createResult = await TencentImSDKPlugin.v2TIMManager.getMessageManager().createTextMessage(
        text: text,
      );

      if (createResult.code != 0) {
        debugPrint('创建文本消息失败: ${createResult.code} - ${createResult.desc}');
        return null;
      }

      final sendResult = await TencentImSDKPlugin.v2TIMManager.getMessageManager().sendMessage(
        id: createResult.data!.id!,
        receiver: conversationID.startsWith('c2c_') ? conversationID.substring(4) : '',
        groupID: conversationID.startsWith('group_') ? conversationID.substring(6) : '',
      );

      if (sendResult.code == 0) {
        debugPrint('发送文本消息成功');
        return sendResult.data;
      } else {
        debugPrint('发送文本消息失败: ${sendResult.code} - ${sendResult.desc}');
        return null;
      }
    } catch (e) {
      debugPrint('发送文本消息异常: $e');
      return null;
    }
  }

  Future<V2TimMessage?> sendImageMessage(String conversationID, String imagePath) async {
    if (!_isInitialized) {
      debugPrint('IM SDK 未初始化');
      return null;
    }

    try {
      final createResult = await TencentImSDKPlugin.v2TIMManager.getMessageManager().createImageMessage(
        imagePath: imagePath,
      );

      if (createResult.code != 0) {
        debugPrint('创建图片消息失败: ${createResult.code} - ${createResult.desc}');
        return null;
      }

      final sendResult = await TencentImSDKPlugin.v2TIMManager.getMessageManager().sendMessage(
        id: createResult.data!.id!,
        receiver: conversationID.startsWith('c2c_') ? conversationID.substring(4) : '',
        groupID: conversationID.startsWith('group_') ? conversationID.substring(6) : '',
      );

      if (sendResult.code == 0) {
        debugPrint('发送图片消息成功');
        return sendResult.data;
      } else {
        debugPrint('发送图片消息失败: ${sendResult.code} - ${sendResult.desc}');
        return null;
      }
    } catch (e) {
      debugPrint('发送图片消息异常: $e');
      return null;
    }
  }
}
