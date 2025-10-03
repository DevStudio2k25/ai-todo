import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../services/database_service.dart';
import '../services/ai_task_generator.dart';

class TaskProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final AITaskGenerator _aiTaskGenerator = AITaskGenerator();

  List<Task> _tasks = [];
  List<Task> _filteredTasks = [];
  String _currentFilter = 'all';
  String _currentCategory = 'All';
  bool _isLoading = false;
  String _searchQuery = '';

  // Getters
  List<Task> get tasks => _filteredTasks;
  List<Task> get allTasks => _tasks;
  String get currentFilter => _currentFilter;
  String get currentCategory => _currentCategory;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  // Statistics
  int get totalTasks => _tasks.length;
  int get completedTasks => _tasks.where((task) => task.isCompleted).length;
  int get pendingTasks => _tasks.where((task) => !task.isCompleted).length;
  int get overdueTasks => _tasks.where((task) => 
    !task.isCompleted && 
    task.deadline != null && 
    task.deadline!.isBefore(DateTime.now())
  ).length;
  int get todayTasks => _tasks.where((task) => 
    !task.isCompleted && 
    task.deadline != null && 
    _isSameDay(task.deadline!, DateTime.now())
  ).length;

  List<String> get categories {
    Set<String> categorySet = {'All'};
    categorySet.addAll(_tasks.map((task) => task.category));
    return categorySet.toList();
  }

  TaskProvider() {
    loadTasks();
  }

  // Load tasks from database
  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    try {
      _tasks = await _databaseService.getAllTasks();
      _applyFilters();
    } catch (e) {
      debugPrint('Error loading tasks: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add new task (simplified - no complex AI)
  Future<void> addTask({
    required String title,
    String description = '',
    String? category,
    Priority? priority,
    DateTime? deadline,
    bool useAI = false, // Changed default to false
  }) async {
    if (title.trim().isEmpty) return;

    final uuid = Uuid();
    final now = DateTime.now();

    final task = Task(
      id: uuid.v4(),
      title: title.trim(),
      description: description,
      category: category ?? 'General',
      priority: priority ?? Priority.medium,
      deadline: deadline,
      createdAt: now,
      subtasks: [], // No AI subtasks
      aiSuggestions: [], // No AI suggestions
      motivationalTip: null, // No AI tips
      isAiGenerated: false, // Always false for manual tasks
    );

    await _databaseService.insertTask(task);
    _tasks.insert(0, task);
    _applyFilters();
    notifyListeners();
  }

  // Create multiple tasks from user prompt using AI Task Generator
  Future<void> createBulkTasks(String userPrompt) async {
    _isLoading = true;
    notifyListeners();

    try {
      final taskDataList = await _aiTaskGenerator.generateTasksFromPrompt(userPrompt);
      
      for (final taskData in taskDataList) {
        await addTask(
          title: taskData['title'],
          description: taskData['description'],
          category: taskData['category'],
          priority: taskData['priority'],
          deadline: taskData['deadline'],
        );
        
        // Small delay to prevent overwhelming the UI
        await Future.delayed(const Duration(milliseconds: 50));
      }
    } catch (e) {
      debugPrint('Error creating bulk tasks: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Update task
  Future<void> updateTask(Task updatedTask) async {
    await _databaseService.updateTask(updatedTask);
    
    final index = _tasks.indexWhere((task) => task.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      _applyFilters();
      notifyListeners();
    }
  }

  // Toggle task completion
  Future<void> toggleTaskCompletion(String taskId) async {
    final task = _tasks.firstWhere((task) => task.id == taskId);
    final updatedTask = task.copyWith(
      isCompleted: !task.isCompleted,
      completedAt: !task.isCompleted ? DateTime.now() : null,
    );
    
    await updateTask(updatedTask);
  }

  // Delete task
  Future<void> deleteTask(String taskId) async {
    await _databaseService.deleteTask(taskId);
    _tasks.removeWhere((task) => task.id == taskId);
    _applyFilters();
    notifyListeners();
  }

  // Delete all completed tasks
  Future<void> deleteAllCompletedTasks() async {
    await _databaseService.deleteAllCompletedTasks();
    _tasks.removeWhere((task) => task.isCompleted);
    _applyFilters();
    notifyListeners();
  }

  // Delete all tasks in a specific category
  Future<void> deleteAllTasksInCategory(String category) async {
    if (category == 'All') {
      // Delete all tasks
      for (final task in _tasks) {
        await _databaseService.deleteTask(task.id);
      }
      _tasks.clear();
    } else {
      // Delete tasks in specific category
      final tasksToDelete = _tasks.where((task) => task.category == category).toList();
      for (final task in tasksToDelete) {
        await _databaseService.deleteTask(task.id);
      }
      _tasks.removeWhere((task) => task.category == category);
    }
    _applyFilters();
    notifyListeners();
  }

  // Get count of tasks in category
  int getTaskCountInCategory(String category) {
    if (category == 'All') {
      return _tasks.length;
    }
    return _tasks.where((task) => task.category == category).length;
  }

  // Voice commands removed

  // Filter and search
  void setFilter(String filter) {
    _currentFilter = filter;
    _applyFilters();
    notifyListeners();
  }

  void setCategory(String category) {
    _currentCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    List<Task> filtered = List.from(_tasks);

    // Apply category filter
    if (_currentCategory != 'All') {
      filtered = filtered.where((task) => task.category == _currentCategory).toList();
    }

    // Apply status filter
    switch (_currentFilter) {
      case 'pending':
        filtered = filtered.where((task) => !task.isCompleted).toList();
        break;
      case 'completed':
        filtered = filtered.where((task) => task.isCompleted).toList();
        break;
      case 'overdue':
        filtered = filtered.where((task) => 
          !task.isCompleted && 
          task.deadline != null && 
          task.deadline!.isBefore(DateTime.now())
        ).toList();
        break;
      case 'today':
        filtered = filtered.where((task) => 
          task.deadline != null && 
          _isSameDay(task.deadline!, DateTime.now())
        ).toList();
        break;
      case 'high':
        filtered = filtered.where((task) => task.priority == Priority.high).toList();
        break;
    }

    // Apply search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((task) =>
        task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        task.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        task.category.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }

    // Smart sorting: Priority first, then creation date
    filtered.sort((a, b) {
      // First, sort by completion status (incomplete tasks first)
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      
      // Then sort by priority (High > Medium > Low)
      int priorityComparison = _getPriorityValue(b.priority).compareTo(_getPriorityValue(a.priority));
      if (priorityComparison != 0) {
        return priorityComparison;
      }
      
      // Finally, sort by creation date (newest first)
      return b.createdAt.compareTo(a.createdAt);
    });

    _filteredTasks = filtered;
  }

  // Helper method to get priority value for sorting
  int _getPriorityValue(Priority priority) {
    switch (priority) {
      case Priority.high:
        return 3;
      case Priority.medium:
        return 2;
      case Priority.low:
        return 1;
    }
  }

  // Voice helper methods removed

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }
}
