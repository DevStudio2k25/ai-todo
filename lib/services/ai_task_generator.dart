import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../config/credentials.dart';
import '../models/task.dart';

class AITaskGenerator {
  static final AITaskGenerator _instance = AITaskGenerator._internal();
  factory AITaskGenerator() => _instance;
  AITaskGenerator._internal();

  late GenerativeModel _model;
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      _model = GenerativeModel(
        model: 'gemini-2.0-flash',
        apiKey: Credentials.geminiApiKey,
        generationConfig: GenerationConfig(
          temperature: 0.7,
          topK: 40,
          topP: 0.95,
          maxOutputTokens: 3500, // Optimized for 15-25 tasks with short descriptions
        ),
      );
      _isInitialized = true;
      print('AI Task Generator initialized successfully');
    } catch (e) {
      print('Error initializing AI Task Generator: $e');
      _isInitialized = false;
    }
  }

  // Main method - Generate tasks from user prompt
  Future<List<Map<String, dynamic>>> generateTasksFromPrompt(String userPrompt) async {
    await initialize();
    
    if (!_isInitialized) {
      print('AI not initialized, cannot generate tasks');
      return [];
    }

    try {
      final prompt = '''
User wants to create comprehensive tasks based on this prompt:
"$userPrompt"

Generate 15-25 relevant tasks for this request. Create a comprehensive task list that covers ALL aspects of the user's request from start to finish.

For each task, provide:
- A clear, specific title (keep concise)
- A description (2-3 sentences max) explaining what needs to be done
- Appropriate category and priority
- Realistic deadline

IMPORTANT: Keep descriptions SHORT to fit more tasks within token limit.

Return ONLY a valid JSON array (no markdown, no code blocks, no extra text):
[
  {
    "title": "specific task title",
    "description": "Brief 2-3 sentence description of what needs to be done and why it's important",
    "category": "Work|Personal|Health|Shopping|Education|Home|General",
    "priority": "high|medium|low",
    "deadline_days": number of days from today (1-90) or null
  }
]

Requirements:
- Generate 15-25 tasks covering ALL aspects
- Keep descriptions SHORT (2-3 sentences max)
- Order tasks logically from most important/urgent to least
- Be specific and actionable
- Cover the complete workflow from start to finish

Current date: ${DateTime.now().toIso8601String().split('T')[0]}
''';

      print('Sending prompt to Gemini: $userPrompt');
      
      final response = await _model.generateContent([Content.text(prompt)]);
      final responseText = response.text?.trim() ?? '';
      
      print('Gemini response: $responseText');
      
      if (responseText.isNotEmpty) {
        try {
          // Clean the response - remove markdown code blocks
          String cleanedResponse = responseText;
          if (cleanedResponse.startsWith('```json')) {
            cleanedResponse = cleanedResponse.substring(7);
          }
          if (cleanedResponse.startsWith('```')) {
            cleanedResponse = cleanedResponse.substring(3);
          }
          if (cleanedResponse.endsWith('```')) {
            cleanedResponse = cleanedResponse.substring(0, cleanedResponse.length - 3);
          }
          cleanedResponse = cleanedResponse.trim();
          
          print('Cleaned JSON: $cleanedResponse');
          
          // Check if JSON is complete (should end with ']')
          if (!cleanedResponse.trim().endsWith(']')) {
            print('Incomplete JSON detected, attempting to fix...');
            // Try to fix incomplete JSON by adding missing closing brackets
            cleanedResponse = cleanedResponse.trim();
            if (cleanedResponse.endsWith(',')) {
              cleanedResponse = cleanedResponse.substring(0, cleanedResponse.length - 1);
            }
            if (!cleanedResponse.endsWith(']')) {
              cleanedResponse += ']';
            }
            print('Fixed JSON: $cleanedResponse');
          }
          
          // Try to parse JSON response
          final List<dynamic> tasksJson = jsonDecode(cleanedResponse);
          List<Map<String, dynamic>> tasks = [];
          
          for (var taskData in tasksJson) {
            final task = Map<String, dynamic>.from(taskData);
            
            // Convert deadline_days to DateTime (extended range)
            DateTime? deadline;
            if (task['deadline_days'] != null && task['deadline_days'] is int) {
              final days = task['deadline_days'] as int;
              if (days > 0 && days <= 90) { // Extended to 90 days
                deadline = DateTime.now().add(Duration(days: days));
              }
            }
            
            // Convert priority string to enum
            Priority priority = Priority.medium;
            switch (task['priority']?.toString().toLowerCase()) {
              case 'high':
                priority = Priority.high;
                break;
              case 'low':
                priority = Priority.low;
                break;
              default:
                priority = Priority.medium;
            }
            
            // Validate category
            final validCategories = ['Work', 'Personal', 'Health', 'Shopping', 'Education', 'Home', 'General'];
            String category = task['category'] ?? 'General';
            if (!validCategories.contains(category)) {
              category = 'General';
            }
            
            tasks.add({
              'title': task['title']?.toString() ?? 'Untitled Task',
              'description': task['description']?.toString() ?? '',
              'category': category,
              'priority': priority,
              'deadline': deadline,
            });
          }
          
          print('Successfully parsed ${tasks.length} tasks from Gemini');
          return tasks;
          
        } catch (e) {
          print('Raw response: $responseText');
          return [];
        }
      }
      return []; // Fallback return
    } catch (e) {
      print('Error generating tasks: $e');
      
      // Check if it's a network issue
      if (e.toString().contains('SocketException') || 
          e.toString().contains('Failed host lookup') ||
          e.toString().contains('No address associated with hostname')) {
        print('Network error detected - check internet connection and permissions');
        throw Exception('Network error: Please check your internet connection and try again.');
      }
      
      // Check if it's an API key issue
      if (e.toString().contains('API_KEY_INVALID') || 
          e.toString().contains('403') ||
          e.toString().contains('unauthorized')) {
        print('API key error detected');
        throw Exception('API configuration error: Please check API key setup.');
      }
      
      print('Gemini failed, returning empty list');
      return [];
    }
  }
}
