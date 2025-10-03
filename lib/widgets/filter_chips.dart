import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';

class FilterChips extends StatefulWidget {
  const FilterChips({super.key});

  @override
  State<FilterChips> createState() => _FilterChipsState();
}

class _FilterChipsState extends State<FilterChips> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Expandable header
            GestureDetector(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.filter_list_rounded,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Filters & Categories',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            // Expandable content
            if (_isExpanded) ...[
              const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All',
                    icon: Icons.list_rounded,
                    isSelected: taskProvider.currentFilter == 'all',
                    onTap: () => taskProvider.setFilter('all'),
                  ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideX(begin: -0.2),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Pending',
                    icon: Icons.pending_actions_rounded,
                    isSelected: taskProvider.currentFilter == 'pending',
                    onTap: () => taskProvider.setFilter('pending'),
                  ).animate().fadeIn(duration: 400.ms, delay: 150.ms).slideX(begin: -0.2),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Completed',
                    icon: Icons.task_alt_rounded,
                    isSelected: taskProvider.currentFilter == 'completed',
                    onTap: () => taskProvider.setFilter('completed'),
                  ).animate().fadeIn(duration: 400.ms, delay: 200.ms).slideX(begin: -0.2),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Today',
                    icon: Icons.today_rounded,
                    isSelected: taskProvider.currentFilter == 'today',
                    onTap: () => taskProvider.setFilter('today'),
                  ).animate().fadeIn(duration: 400.ms, delay: 250.ms).slideX(begin: -0.2),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Overdue',
                    icon: Icons.warning_rounded,
                    isSelected: taskProvider.currentFilter == 'overdue',
                    onTap: () => taskProvider.setFilter('overdue'),
                  ).animate().fadeIn(duration: 400.ms, delay: 300.ms).slideX(begin: -0.2),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'High Priority',
                    icon: Icons.priority_high_rounded,
                    isSelected: taskProvider.currentFilter == 'high',
                    onTap: () => taskProvider.setFilter('high'),
                  ).animate().fadeIn(duration: 400.ms, delay: 350.ms).slideX(begin: -0.2),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: taskProvider.categories.map((category) {
                  final index = taskProvider.categories.indexOf(category);
                  return Padding(
                    padding: EdgeInsets.only(right: index < taskProvider.categories.length - 1 ? 8 : 0),
                    child: _CategoryChip(
                      label: category,
                      emoji: _getCategoryEmoji(category),
                      isSelected: taskProvider.currentCategory == category,
                      taskCount: taskProvider.getTaskCountInCategory(category),
                      onTap: () => taskProvider.setCategory(category),
                      onDelete: taskProvider.getTaskCountInCategory(category) > 0 
                          ? () => _showDeleteCategoryDialog(context, category, taskProvider)
                          : null,
                    ).animate().fadeIn(duration: 400.ms, delay: (400 + index * 50).ms).slideX(begin: -0.2),
                  );
                }).toList(),
              ),
            ),
            ], // Close the if (_isExpanded) block
          ],
        );
      },
    );
  }

  void _showDeleteCategoryDialog(BuildContext context, String category, TaskProvider taskProvider) {
    final taskCount = taskProvider.getTaskCountInCategory(category);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.warning_rounded,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: 8),
            Text('Delete ${category == 'All' ? 'All Tasks' : '$category Tasks'}'),
          ],
        ),
        content: Text(
          category == 'All' 
              ? 'Are you sure you want to delete all $taskCount tasks? This action cannot be undone.'
              : 'Are you sure you want to delete all $taskCount tasks in the $category category? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await taskProvider.deleteAllTasksInCategory(category);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      category == 'All' 
                          ? 'All tasks deleted successfully'
                          : '$category tasks deleted successfully',
                    ),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _getCategoryEmoji(String category) {
    final emojis = {
      'All': '📋',
      'Work': '💼',
      'Personal': '👤',
      'Health': '💪',
      'Shopping': '🛒',
      'Education': '📚',
      'Home': '🏠',
      'General': '📝',
    };
    return emojis[category] ?? '📝';
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline.withOpacity(0.2),
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected
                  ? Theme.of(context).colorScheme.onPrimary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: isSelected
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final String emoji;
  final bool isSelected;
  final int taskCount;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const _CategoryChip({
    required this.label,
    required this.emoji,
    required this.isSelected,
    required this.taskCount,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.secondary
              : Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.secondary
                : Theme.of(context).colorScheme.outline.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: isSelected
                    ? Theme.of(context).colorScheme.onSecondary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (taskCount > 0) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Theme.of(context).colorScheme.onSecondary.withOpacity(0.2)
                      : Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$taskCount',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: isSelected
                        ? Theme.of(context).colorScheme.onSecondary
                        : Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                  ),
                ),
              ),
              if (onDelete != null) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.delete_outline,
                      size: 14,
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
