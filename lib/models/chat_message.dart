import 'package:tencent_cloud_chat_sdk/models/v2_tim_message.dart';

class ChatMessage {
  final String msgID;
  final int type;
  final String? textElem;
  final String? imageElem;
  final String? sender;
  final String? nickname;
  final String? faceUrl;
  final int timestamp;
  final bool isSelf;
  final String? groupID;
  final String? userID;

  ChatMessage({
    required this.msgID,
    required this.type,
    this.textElem,
    this.imageElem,
    this.sender,
    this.nickname,
    this.faceUrl,
    required this.timestamp,
    required this.isSelf,
    this.groupID,
    this.userID,
  });

  factory ChatMessage.fromV2TimMessage(V2TimMessage message) {
    String? textElem;
    String? imageElem;

    if (message.textElem != null) {
      textElem = message.textElem!.text;
    }

    if (message.imageElem != null) {
      imageElem = message.imageElem!.path;
    }

    return ChatMessage(
      msgID: message.msgID ?? '',
      type: message.elemType ?? 0,
      textElem: textElem,
      imageElem: imageElem,
      sender: message.sender,
      nickname: message.nickName,
      faceUrl: message.faceUrl,
      timestamp: message.timestamp ?? 0,
      isSelf: message.isSelf ?? false,
      groupID: message.groupID,
      userID: message.userID,
    );
  }

  bool get isText => type == 1;
  bool get isImage => type == 3;

  String get displayContent {
    if (isText) {
      return textElem ?? '';
    } else if (isImage) {
      return '[图片]';
    }
    return '[未知消息]';
  }

  String get senderName {
    return nickname ?? sender ?? '未知';
  }
}
