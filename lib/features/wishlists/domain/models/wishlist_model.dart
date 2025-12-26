import 'package:equatable/equatable.dart';
import '../../../offers/domain/models/offer_model.dart';

class WishlistModel extends Equatable {
  final String id;
  final String userId;
  final String offerId;
  final DateTime createdAt;
  final OfferModel? offer;

  const WishlistModel({
    required this.id,
    required this.userId,
    required this.offerId,
    required this.createdAt,
    this.offer,
  });

  factory WishlistModel.fromJson(Map<String, dynamic> json) {
    return WishlistModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      offerId: json['offerId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      offer: json['offer'] != null
          ? OfferModel.fromJson(json['offer'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'offerId': offerId,
      'createdAt': createdAt.toIso8601String(),
      if (offer != null) 'offer': offer!.toJson(),
    };
  }

  WishlistModel copyWith({
    String? id,
    String? userId,
    String? offerId,
    DateTime? createdAt,
    OfferModel? offer,
  }) {
    return WishlistModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      offerId: offerId ?? this.offerId,
      createdAt: createdAt ?? this.createdAt,
      offer: offer ?? this.offer,
    );
  }

  @override
  List<Object?> get props => [id, userId, offerId, createdAt, offer];
}
