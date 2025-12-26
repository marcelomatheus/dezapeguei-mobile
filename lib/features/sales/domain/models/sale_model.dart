import 'package:equatable/equatable.dart';
import '../../../offers/domain/models/offer_model.dart';
import '../../../../shared/models/user_model.dart';

enum SaleStatus {
  PENDING,
  COMPLETED,
  CANCELLED;

  String toJson() => name;

  static SaleStatus fromJson(String value) {
    return SaleStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SaleStatus.PENDING,
    );
  }
}

class SaleModel extends Equatable {
  final String id;
  final String offerId;
  final String buyerId;
  final DateTime saleDate;
  final double amount;
  final SaleStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final OfferModel? offer;
  final UserModel? buyer;

  const SaleModel({
    required this.id,
    required this.offerId,
    required this.buyerId,
    required this.saleDate,
    required this.amount,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.offer,
    this.buyer,
  });

  factory SaleModel.fromJson(Map<String, dynamic> json) {
    return SaleModel(
      id: json['id'] as String,
      offerId: json['offerId'] as String,
      buyerId: json['buyerId'] as String,
      saleDate: DateTime.parse(json['saleDate'] as String),
      amount: (json['amount'] as num).toDouble(),
      status: SaleStatus.fromJson(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      offer: json['offer'] != null
          ? OfferModel.fromJson(json['offer'] as Map<String, dynamic>)
          : null,
      buyer: json['buyer'] != null
          ? UserModel.fromJson(json['buyer'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'offerId': offerId,
      'buyerId': buyerId,
      'saleDate': saleDate.toIso8601String(),
      'amount': amount,
      'status': status.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      if (offer != null) 'offer': offer!.toJson(),
      if (buyer != null) 'buyer': buyer!.toJson(),
    };
  }

  SaleModel copyWith({
    String? id,
    String? offerId,
    String? buyerId,
    DateTime? saleDate,
    double? amount,
    SaleStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    OfferModel? offer,
    UserModel? buyer,
  }) {
    return SaleModel(
      id: id ?? this.id,
      offerId: offerId ?? this.offerId,
      buyerId: buyerId ?? this.buyerId,
      saleDate: saleDate ?? this.saleDate,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      offer: offer ?? this.offer,
      buyer: buyer ?? this.buyer,
    );
  }

  @override
  List<Object?> get props => [
    id,
    offerId,
    buyerId,
    saleDate,
    amount,
    status,
    createdAt,
    updatedAt,
    offer,
    buyer,
  ];
}
