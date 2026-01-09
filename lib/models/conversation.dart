import 'package:tencent_cloud_chat_sdk/models/v2_tim_conversation.dart';
import 'chat_message.dart';

class Conversation {
  final String conversationID;
  final int type;
  final String? userID;
  final String? groupID;
  final String? showName;
  final String? faceUrl;
  final int? unreadCount;
  final ChatMessage? lastMessage;
  final String? customData;
  final bool isPinned;

  Conversation({
    required this.conversationID,
    required this.type,
    this.userID,
    this.groupID,
    this.showName,
    this.faceUrl,
    this.unreadCount,
    this.lastMessage,
    this.customData,
    this.isPinned = false,
  });

  factory Conversation.fromV2TimConversation(V2TimConversation conversation) {
    ChatMessage? lastMessage;
    if (conversation.lastMessage != null) {
      lastMessage = ChatMessage.fromV2TimMessage(conversation.lastMessage!);
    }

    return Conversation(
      conversationID: conversation.conversationID ?? '',
      type: conversation.type ?? 1,
      userID: conversation.userID,
      groupID: conversation.groupID,
      showName: conversation.showName,
      faceUrl: conversation.faceUrl,
      unreadCount: conversation.unreadCount,
      lastMessage: lastMessage,
      customData: conversation.customData,
      isPinned: conversation.isPinned ?? false,
    );
  }

  bool get isC2C => type == 1;
  bool get isGroup => type == 2;

  String get displayName {
    if (lastMessage?.nickname != null && lastMessage!.nickname!.isNotEmpty) {
      return lastMessage!.nickname!;
    }
    if (userID != null) return userID!;
    if (groupID != null) return groupID!;
    return '未知';
  }

  String get displayContent {
    return lastMessage?.displayContent ?? '';
  }

  String get displayTime {
    if (lastMessage == null) return '';
    final timestamp = lastMessage!.timestamp;
    final now = DateTime.now().millisecondsSinceEpoch;
    final diff = now - timestamp;

    if (diff < 60000) {
      return '刚刚';
    } else if (diff < 3600000) {
      return '${(diff / 60000).floor()}分钟前';
    } else if (diff < 86400000) {
      return '${(diff / 3600000).floor()}小时前';
    } else if (diff < 604800000) {
      return '${(diff / 86400000).floor()}天前';
    } else {
      final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
      return '${date.month}-${date.day}';
    }
  }
}


