import 'package:equatable/equatable.dart';
import '../../../../shared/models/user_model.dart';

class NotificationModel extends Equatable {
  final String id;
  final String userId;
  final String message;
  final bool isRead;
  final String? redirect;
  final DateTime createdAt;
  final DateTime updatedAt;
  final UserModel? user;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.message,
    this.isRead = false,
    this.redirect,
    required this.createdAt,
    required this.updatedAt,
    this.user,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      message: json['message'] as String,
      isRead: json['isRead'] as bool? ?? false,
      redirect: json['redirect'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      user: json['user'] != null
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'message': message,
      'isRead': isRead,
      'redirect': redirect,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      if (user != null) 'user': user!.toJson(),
    };
  }

  NotificationModel copyWith({
    String? id,
    String? userId,
    String? message,
    bool? isRead,
    String? redirect,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserModel? user,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      message: message ?? this.message,
      isRead: isRead ?? this.isRead,
      redirect: redirect ?? this.redirect,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      user: user ?? this.user,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    message,
    isRead,
    redirect,
    createdAt,
    updatedAt,
    user,
  ];
}
