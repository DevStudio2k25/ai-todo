import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'ai_todo.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        category TEXT,
        priority TEXT,
        deadline INTEGER,
        created_at INTEGER NOT NULL,
        completed_at INTEGER,
        is_completed INTEGER NOT NULL DEFAULT 0,
        subtasks TEXT,
        ai_suggestions TEXT,
        motivational_tip TEXT,
        is_ai_generated INTEGER NOT NULL DEFAULT 0,
        ai_metadata TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT UNIQUE NOT NULL,
        color TEXT,
        icon TEXT,
        created_at INTEGER NOT NULL
      )
    ''');

    // Insert default categories
    final defaultCategories = [
      {'name': 'Work', 'color': '#2196F3', 'icon': '💼'},
      {'name': 'Personal', 'color': '#4CAF50', 'icon': '👤'},
      {'name': 'Health', 'color': '#FF5722', 'icon': '💪'},
      {'name': 'Shopping', 'color': '#FF9800', 'icon': '🛒'},
      {'name': 'Education', 'color': '#9C27B0', 'icon': '📚'},
      {'name': 'Home', 'color': '#795548', 'icon': '🏠'},
      {'name': 'General', 'color': '#607D8B', 'icon': '📝'},
    ];

    for (var category in defaultCategories) {
      await db.insert('categories', {
        ...category,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  // Task CRUD operations
  Future<String> insertTask(Task task) async {
    final db = await database;
    
    await db.insert(
      'tasks',
      {
        'id': task.id,
        'title': task.title,
        'description': task.description,
        'category': task.category,
        'priority': task.priority.name,
        'deadline': task.deadline?.millisecondsSinceEpoch,
        'created_at': task.createdAt.millisecondsSinceEpoch,
        'completed_at': task.completedAt?.millisecondsSinceEpoch,
        'is_completed': task.isCompleted ? 1 : 0,
        'subtasks': jsonEncode(task.subtasks),
        'ai_suggestions': jsonEncode(task.aiSuggestions),
        'motivational_tip': task.motivationalTip,
        'is_ai_generated': task.isAiGenerated ? 1 : 0,
        'ai_metadata': task.aiMetadata != null ? jsonEncode(task.aiMetadata) : null,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    
    return task.id;
  }

  Future<List<Task>> getAllTasks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      orderBy: 'created_at DESC',
    );

    return List.generate(maps.length, (i) => _mapToTask(maps[i]));
  }

  Future<List<Task>> getTasksByCategory(String category) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'created_at DESC',
    );

    return List.generate(maps.length, (i) => _mapToTask(maps[i]));
  }

  Future<List<Task>> getTasksByCompletion(bool isCompleted) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'is_completed = ?',
      whereArgs: [isCompleted ? 1 : 0],
      orderBy: 'created_at DESC',
    );

    return List.generate(maps.length, (i) => _mapToTask(maps[i]));
  }

  Future<Task?> getTaskById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return _mapToTask(maps.first);
    }
    return null;
  }

  Future<void> updateTask(Task task) async {
    final db = await database;
    
    await db.update(
      'tasks',
      {
        'title': task.title,
        'description': task.description,
        'category': task.category,
        'priority': task.priority.name,
        'deadline': task.deadline?.millisecondsSinceEpoch,
        'completed_at': task.completedAt?.millisecondsSinceEpoch,
        'is_completed': task.isCompleted ? 1 : 0,
        'subtasks': jsonEncode(task.subtasks),
        'ai_suggestions': jsonEncode(task.aiSuggestions),
        'motivational_tip': task.motivationalTip,
        'is_ai_generated': task.isAiGenerated ? 1 : 0,
        'ai_metadata': task.aiMetadata != null ? jsonEncode(task.aiMetadata) : null,
      },
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<void> deleteTask(String id) async {
    final db = await database;
    await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteAllCompletedTasks() async {
    final db = await database;
    await db.delete(
      'tasks',
      where: 'is_completed = ?',
      whereArgs: [1],
    );
  }

  // Category operations
  Future<List<Map<String, dynamic>>> getAllCategories() async {
    final db = await database;
    return await db.query('categories', orderBy: 'name');
  }

  Future<void> addCategory(String name, String color, String icon) async {
    final db = await database;
    await db.insert('categories', {
      'name': name,
      'color': color,
      'icon': icon,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // Statistics
  Future<Map<String, int>> getTaskStatistics() async {
    final db = await database;
    
    final totalTasks = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM tasks')
    ) ?? 0;
    
    final completedTasks = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM tasks WHERE is_completed = 1')
    ) ?? 0;
    
    final overdueTasks = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM tasks WHERE deadline < ? AND is_completed = 0',
        [DateTime.now().millisecondsSinceEpoch]
      )
    ) ?? 0;

    final todayTasks = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM tasks WHERE DATE(deadline/1000, "unixepoch") = DATE("now") AND is_completed = 0'
      )
    ) ?? 0;

    return {
      'total': totalTasks,
      'completed': completedTasks,
      'pending': totalTasks - completedTasks,
      'overdue': overdueTasks,
      'today': todayTasks,
    };
  }

  Task _mapToTask(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      category: map['category'] ?? 'General',
      priority: Priority.values.firstWhere(
        (p) => p.name == map['priority'],
        orElse: () => Priority.medium,
      ),
      deadline: map['deadline'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['deadline'])
          : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      completedAt: map['completed_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['completed_at'])
          : null,
      isCompleted: map['is_completed'] == 1,
      subtasks: map['subtasks'] != null 
          ? List<String>.from(jsonDecode(map['subtasks']))
          : [],
      aiSuggestions: map['ai_suggestions'] != null
          ? List<String>.from(jsonDecode(map['ai_suggestions']))
          : [],
      motivationalTip: map['motivational_tip'],
      isAiGenerated: map['is_ai_generated'] == 1,
      aiMetadata: map['ai_metadata'] != null
          ? Map<String, dynamic>.from(jsonDecode(map['ai_metadata']))
          : null,
    );
  }
}
