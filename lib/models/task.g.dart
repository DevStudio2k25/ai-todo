// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Task _$TaskFromJson(Map<String, dynamic> json) => Task(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String? ?? '',
  category: json['category'] as String? ?? 'General',
  priority:
      $enumDecodeNullable(_$PriorityEnumMap, json['priority']) ??
      Priority.medium,
  deadline: json['deadline'] == null
      ? null
      : DateTime.parse(json['deadline'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  completedAt: json['completedAt'] == null
      ? null
      : DateTime.parse(json['completedAt'] as String),
  isCompleted: json['isCompleted'] as bool? ?? false,
  subtasks:
      (json['subtasks'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  aiSuggestions:
      (json['aiSuggestions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  motivationalTip: json['motivationalTip'] as String?,
  isAiGenerated: json['isAiGenerated'] as bool? ?? false,
  aiMetadata: json['aiMetadata'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$TaskToJson(Task instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'category': instance.category,
  'priority': _$PriorityEnumMap[instance.priority]!,
  'deadline': instance.deadline?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'completedAt': instance.completedAt?.toIso8601String(),
  'isCompleted': instance.isCompleted,
  'subtasks': instance.subtasks,
  'aiSuggestions': instance.aiSuggestions,
  'motivationalTip': instance.motivationalTip,
  'isAiGenerated': instance.isAiGenerated,
  'aiMetadata': instance.aiMetadata,
};

const _$PriorityEnumMap = {
  Priority.low: 'low',
  Priority.medium: 'medium',
  Priority.high: 'high',
};
