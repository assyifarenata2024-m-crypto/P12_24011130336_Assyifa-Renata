// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_gen.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PostGen _$PostGenFromJson(Map<String, dynamic> json) => PostGen(
  id: (json['id'] as num).toInt(),
  authorId: (json['userId'] as num).toInt(),
  title: json['title'] as String,
  body: json['body'] as String,
);

Map<String, dynamic> _$PostGenToJson(PostGen instance) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.authorId,
  'title': instance.title,
  'body': instance.body,
};
