import '../../../../shared/models/user_model.dart';

class ParticipantModel {
  final String id;
  final String chatId;
  final String userId;
  final DateTime createdAt;
  final UserModel? user;

  ParticipantModel({
    required this.id,
    required this.chatId,
    required this.userId,
    required this.createdAt,
    this.user,
  });

  factory ParticipantModel.fromJson(Map<String, dynamic> json) {
    return ParticipantModel(
      id: json['id'] as String,
      chatId: json['chatId'] as String,
      userId: json['userId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      user: json['user'] != null
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chatId': chatId,
      'userId': userId,
      'createdAt': createdAt.toIso8601String(),
      if (user != null) 'user': user!.toJson(),
    };
  }
}

class ChatModel {
  final String id;
  final String? name;
  final bool isGroup;
  final List<ParticipantModel> participants;
  final String? lastMessageContent;
  final DateTime? lastMessageAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChatModel({
    required this.id,
    this.name,
    this.isGroup = false,
    required this.participants,
    this.lastMessageContent,
    this.lastMessageAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['id'] as String,
      name: json['name'] as String?,
      isGroup: json['isGroup'] as bool? ?? false,
      participants: (json['participants'] as List)
          .map((p) => ParticipantModel.fromJson(p as Map<String, dynamic>))
          .toList(),
      lastMessageContent: json['lastMessageContent'] as String?,
      lastMessageAt: json['lastMessageAt'] != null
          ? DateTime.parse(json['lastMessageAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'isGroup': isGroup,
      'participants': participants.map((p) => p.toJson()).toList(),
      'lastMessageContent': lastMessageContent,
      'lastMessageAt': lastMessageAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String getOtherParticipantName(String currentUserId) {
    final otherParticipant = participants.firstWhere(
      (p) => p.userId != currentUserId,
      orElse: () => participants.first,
    );
    return otherParticipant.user?.name ?? otherParticipant.userId;
  }

  String? getOtherParticipantAvatar(String currentUserId) {
    final otherParticipant = participants.firstWhere(
      (p) => p.userId != currentUserId,
      orElse: () => participants.first,
    );
    return otherParticipant.user?.avatar;
  }
}
