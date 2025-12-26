import 'package:equatable/equatable.dart';

class KeywordModel extends Equatable {
  final String id;
  final String word;

  const KeywordModel({required this.id, required this.word});

  factory KeywordModel.fromJson(Map<String, dynamic> json) {
    return KeywordModel(id: json['id'] as String, word: json['word'] as String);
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'word': word};
  }

  @override
  List<Object?> get props => [id, word];
}
