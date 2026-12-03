import 'package:json_annotation/json_annotation.dart';

part 'post_gen.g.dart';

@JsonSerializable()
class PostGen {
  const PostGen({
    required this.id,
    required this.authorId,
    required this.title,
    required this.body,
  });

  final int id;

  @JsonKey(name: 'userId')
  final int authorId;

  final String title;
  final String body;

  factory PostGen.fromJson(Map<String, dynamic> json) =>
      _$PostGenFromJson(json);

  Map<String, dynamic> toJson() => _$PostGenToJson(this);
}