import 'package:equatable/equatable.dart';

class SpecificationModel extends Equatable {
  final String id;
  final String key;
  final String value;
  final String offerId;

  const SpecificationModel({
    required this.id,
    required this.key,
    required this.value,
    required this.offerId,
  });

  factory SpecificationModel.fromJson(Map<String, dynamic> json) {
    return SpecificationModel(
      id: json['id'] as String,
      key: json['key'] as String,
      value: json['value'] as String,
      offerId: json['offerId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'key': key, 'value': value, 'offerId': offerId};
  }

  @override
  List<Object?> get props => [id, key, value, offerId];
}
