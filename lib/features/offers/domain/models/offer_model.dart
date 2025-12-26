import 'package:equatable/equatable.dart';
import '../../../../core/constants/enums.dart';
import 'specification_model.dart';
import 'keyword_model.dart';

class OfferModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final double price;
  final List<String> imageUrl;
  final List<SpecificationModel> specifications;
  final double? promotion;
  final OfferCondition condition;
  final String sellerId;
  final String slug;
  final List<KeywordModel> keywords;
  final DateTime createdAt;
  final OfferStatus status;
  final DateTime updatedAt;
  final String categoryId;

  const OfferModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.specifications,
    this.promotion,
    required this.condition,
    required this.sellerId,
    required this.slug,
    required this.keywords,
    required this.createdAt,
    required this.status,
    required this.updatedAt,
    required this.categoryId,
  });

  double get finalPrice {
    if (promotion != null && promotion! > 0) {
      return price * (1 - promotion! / 100);
    }
    return price;
  }

  bool get hasPromotion => promotion != null && promotion! > 0;

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      imageUrl:
          (json['imageUrl'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      specifications:
          (json['specifications'] as List<dynamic>?)
              ?.map(
                (e) => SpecificationModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      promotion: (json['promotion'] as num?)?.toDouble(),
      condition: (json['condition'] as String).toOfferCondition(),
      sellerId: json['sellerId'] as String,
      slug: json['slug'] as String,
      keywords:
          (json['keywords'] as List<dynamic>?)
              ?.map((e) => KeywordModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: (json['status'] as String).toOfferStatus(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      categoryId: json['categoryId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'specifications': specifications.map((e) => e.toJson()).toList(),
      'promotion': promotion,
      'condition': condition.value,
      'sellerId': sellerId,
      'slug': slug,
      'keywords': keywords.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'status': status.value,
      'updatedAt': updatedAt.toIso8601String(),
      'categoryId': categoryId,
    };
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    price,
    imageUrl,
    specifications,
    promotion,
    condition,
    sellerId,
    slug,
    keywords,
    createdAt,
    status,
    updatedAt,
    categoryId,
  ];
}
