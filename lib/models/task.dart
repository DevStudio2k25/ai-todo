import 'package:json_annotation/json_annotation.dart';

part 'task.g.dart';

@JsonSerializable()
class Task {
  final String id;
  final String title;
  final String description;
  final String category;
  final Priority priority;
  final DateTime? deadline;
  final DateTime createdAt;
  final DateTime? completedAt;
  final bool isCompleted;
  final List<String> subtasks;
  final List<String> aiSuggestions;
  final String? motivationalTip;
  final bool isAiGenerated;
  final Map<String, dynamic>? aiMetadata;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.category = 'General',
    this.priority = Priority.medium,
    this.deadline,
    required this.createdAt,
    this.completedAt,
    this.isCompleted = false,
    this.subtasks = const [],
    this.aiSuggestions = const [],
    this.motivationalTip,
    this.isAiGenerated = false,
    this.aiMetadata,
  });

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
  Map<String, dynamic> toJson() => _$TaskToJson(this);

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    Priority? priority,
    DateTime? deadline,
    DateTime? createdAt,
    DateTime? completedAt,
    bool? isCompleted,
    List<String>? subtasks,
    List<String>? aiSuggestions,
    String? motivationalTip,
    bool? isAiGenerated,
    Map<String, dynamic>? aiMetadata,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      deadline: deadline ?? this.deadline,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      isCompleted: isCompleted ?? this.isCompleted,
      subtasks: subtasks ?? this.subtasks,
      aiSuggestions: aiSuggestions ?? this.aiSuggestions,
      motivationalTip: motivationalTip ?? this.motivationalTip,
      isAiGenerated: isAiGenerated ?? this.isAiGenerated,
      aiMetadata: aiMetadata ?? this.aiMetadata,
    );
  }

  // Calculate urgency score for AI prioritization
  double get urgencyScore {
    double score = 0.0;
    
    // Priority weight
    switch (priority) {
      case Priority.high:
        score += 3.0;
        break;
      case Priority.medium:
        score += 2.0;
        break;
      case Priority.low:
        score += 1.0;
        break;
    }
    
    // Deadline urgency
    if (deadline != null) {
      final now = DateTime.now();
      final daysUntilDeadline = deadline!.difference(now).inDays;
      
      if (daysUntilDeadline < 0) {
        score += 5.0; // Overdue
      } else if (daysUntilDeadline == 0) {
        score += 4.0; // Due today
      } else if (daysUntilDeadline == 1) {
        score += 3.5; // Due tomorrow
      } else if (daysUntilDeadline <= 3) {
        score += 2.5; // Due within 3 days
      } else if (daysUntilDeadline <= 7) {
        score += 1.5; // Due within a week
      }
    }
    
    // Age factor (older tasks get slightly higher priority)
    final daysSinceCreated = DateTime.now().difference(createdAt).inDays;
    score += daysSinceCreated * 0.1;
    
    return score;
  }
}

enum Priority {
  @JsonValue('low')
  low,
  @JsonValue('medium')
  medium,
  @JsonValue('high')
  high,
}

extension PriorityExtension on Priority {
  String get displayName {
    switch (this) {
      case Priority.low:
        return 'Low';
      case Priority.medium:
        return 'Medium';
      case Priority.high:
        return 'High';
    }
  }

  String get emoji {
    switch (this) {
      case Priority.low:
        return '🟢';
      case Priority.medium:
        return '🟡';
      case Priority.high:
        return '🔴';
    }
  }
}
