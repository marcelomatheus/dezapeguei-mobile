import 'package:equatable/equatable.dart';
import '../../core/constants/enums.dart';

class UserModel extends Equatable {
  final String id;
  final String email;
  final String? phone;
  final String? instagram;
  final String? name;
  final String? cpf;
  final String? avatar;
  final String? bio;
  final double rating;
  final int salesCount;
  final int purchasesCount;
  final String? city;
  final String? state;
  final Plan plan;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    required this.email,
    this.phone,
    this.instagram,
    this.name,
    this.cpf,
    this.avatar,
    this.bio,
    this.rating = 0.0,
    this.salesCount = 0,
    this.purchasesCount = 0,
    this.city,
    this.state,
    this.plan = Plan.FREE,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      instagram: json['instagram'] as String?,
      name: json['name'] as String?,
      cpf: json['cpf'] as String?,
      avatar: json['avatar'] as String?,
      bio: json['bio'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      salesCount: json['salesCount'] as int? ?? 0,
      purchasesCount: json['purchasesCount'] as int? ?? 0,
      city: json['city'] as String?,
      state: json['state'] as String?,
      plan: (json['plan'] as String?)?.toPlan() ?? Plan.FREE,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'phone': phone,
      'instagram': instagram,
      'name': name,
      'cpf': cpf,
      'avatar': avatar,
      'bio': bio,
      'rating': rating,
      'salesCount': salesCount,
      'purchasesCount': purchasesCount,
      'city': city,
      'state': state,
      'plan': plan.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? phone,
    String? instagram,
    String? name,
    String? cpf,
    String? avatar,
    String? bio,
    double? rating,
    int? salesCount,
    int? purchasesCount,
    String? city,
    String? state,
    Plan? plan,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      instagram: instagram ?? this.instagram,
      name: name ?? this.name,
      cpf: cpf ?? this.cpf,
      avatar: avatar ?? this.avatar,
      bio: bio ?? this.bio,
      rating: rating ?? this.rating,
      salesCount: salesCount ?? this.salesCount,
      purchasesCount: purchasesCount ?? this.purchasesCount,
      city: city ?? this.city,
      state: state ?? this.state,
      plan: plan ?? this.plan,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get displayName => name ?? 'Usuário';

  String get location {
    if (city != null && state != null) {
      return '$city, $state';
    } else if (city != null) {
      return city!;
    } else if (state != null) {
      return state!;
    }
    return 'Localização não informada';
  }

  @override
  List<Object?> get props => [
    id,
    email,
    phone,
    instagram,
    name,
    cpf,
    avatar,
    bio,
    rating,
    salesCount,
    purchasesCount,
    city,
    state,
    plan,
    createdAt,
    updatedAt,
  ];
}
