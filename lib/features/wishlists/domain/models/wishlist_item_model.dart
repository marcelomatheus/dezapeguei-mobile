import 'package:equatable/equatable.dart';

class WishlistItemModel extends Equatable {
  final String id;
  final String wishlistId;
  final String offerId;
  final DateTime createdAt;

  const WishlistItemModel({
    required this.id,
    required this.wishlistId,
    required this.offerId,
    required this.createdAt,
  });

  factory WishlistItemModel.fromJson(Map<String, dynamic> json) {
    return WishlistItemModel(
      id: json['id'] as String,
      wishlistId: json['wishlistId'] as String,
      offerId: json['offerId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'wishlistId': wishlistId,
      'offerId': offerId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, wishlistId, offerId, createdAt];
}
