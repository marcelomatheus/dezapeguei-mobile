import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/models/chat_model.dart';
import '../../domain/models/message_model.dart';

class ChatRepository {
  final DioClient _dioClient;

  ChatRepository(this._dioClient);

  Future<List<ChatModel>> getChats({
    String? userId,
    List<String>? participantIds,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiConstants.chats,
        queryParameters: {
          if (userId != null) 'userId': userId,
          if (participantIds != null && participantIds.isNotEmpty)
            'participantIds': participantIds,
        },
      );
      return (response.data as List)
          .map((json) => ChatModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException {
      rethrow;
    }
  }

  Future<ChatModel> getChatById(String chatId) async {
    try {
      final response = await _dioClient.get(ApiConstants.chatById(chatId));
      return ChatModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException {
      rethrow;
    }
  }

  Future<ChatModel> createChat(List<String> participantIds) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.chats,
        data: {'participantIds': participantIds},
      );
      return ChatModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException {
      rethrow;
    }
  }

  Future<ChatModel> findOrCreateDirectChat(List<String> participantIds) async {
    try {
      final response = await _dioClient.post(
        '${ApiConstants.chats}/find-or-create',
        data: {'participantIds': participantIds},
      );
      return ChatModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException {
      rethrow;
    }
  }

  Future<ChatModel> updateChat({
    required String id,
    List<String>? participantIds,
    bool? isGroup,
    String? name,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (participantIds != null) data['participantIds'] = participantIds;
      if (isGroup != null) data['isGroup'] = isGroup;
      if (name != null) data['name'] = name;

      final response = await _dioClient.patch(
        ApiConstants.chatById(id),
        data: data,
      );
      return ChatModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException {
      rethrow;
    }
  }

  Future<void> deleteChat(String id) async {
    try {
      await _dioClient.delete(ApiConstants.chatById(id));
    } on DioException {
      rethrow;
    }
  }

  Future<ChatModel?> findChatByParticipants(
    String currentUserId,
    String otherUserId,
  ) async {
    try {
      final chats = await getChats(
        participantIds: [currentUserId, otherUserId],
      );

      if (chats.isNotEmpty) return chats.first;

      return await findOrCreateDirectChat([currentUserId, otherUserId]);
    } catch (e) {
      return null;
    }
  }

  Future<List<MessageModel>> getMessages(String chatId) async {
    try {
      final response = await _dioClient.get(
        ApiConstants.messages,
        queryParameters: {'chatId': chatId},
      );
      return (response.data as List)
          .map((json) => MessageModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException {
      rethrow;
    }
  }

  Future<MessageModel> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.messages,
        data: {'chatId': chatId, 'senderId': senderId, 'content': content},
      );
      return MessageModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException {
      rethrow;
    }
  }

  Future<void> markAsRead(String messageId) async {
    try {
      await _dioClient.patch(
        ApiConstants.messageById(messageId),
        data: {'status': 'READ'},
      );
    } on DioException {
      rethrow;
    }
  }
}
