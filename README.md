# AI-Powered Todo App 🤖✨

A revolutionary todo application that reimagines task management with cutting-edge AI features and a futuristic, minimal design.

## 🚀 Features

### Core Todo Functionality
- ✅ Create, edit, and delete tasks
- 📂 Organize tasks by categories (Work, Personal, Health, Shopping, Education, Home)
- 🎯 Set priorities (High, Medium, Low) with visual indicators
- 📅 Set deadlines with smart notifications
- ✔️ Mark tasks as complete/incomplete
- 🔍 Search and filter tasks

### 🧠 AI-Powered Enhancements

#### Smart Deadlines & Reminders
- AI suggests optimal deadlines based on task complexity and type
- Intelligent reminders that adapt to your productivity patterns
- Predictive insights like "You might miss this tomorrow, finish it today!"

#### Automatic Task Breakdown
- Complex tasks are automatically broken into smaller, actionable subtasks
- AI recognizes task patterns (e.g., "Plan birthday party" → venue, invitations, cake, etc.)
- Smart categorization based on task content

#### Intelligent Prioritization
- AI ranks tasks using urgency + importance matrix
- Considers deadlines, task age, and complexity
- Dynamic re-prioritization as conditions change

#### Natural Language Processing
- Describe tasks naturally: "Plan birthday party for next Friday"
- AI extracts deadlines, categories, and priorities automatically
- Context-aware task enhancement

#### Voice Commands 🎤
- Hands-free task creation and management
- Natural speech recognition: "Add buy groceries tomorrow"
- Voice commands for task completion, deletion, and filtering

#### Motivational AI Assistant
- Personalized motivational tips and encouragement
- Progress tracking with intelligent insights
- Predictive suggestions for optimal task timing

## 🎨 Design Philosophy

### Futuristic Minimal UI
- Clean, modern interface with subtle animations
- Gradient accents and smooth transitions
- Card-based design with rounded corners
- Consistent spacing and typography using Inter font

### Color Scheme
- Primary: Indigo (#6366F1)
- Secondary: Purple (#8B5CF6) 
- Tertiary: Cyan (#06B6D4)
- Surface: Light Gray (#FAFAFA)
- Accent colors for categories and priorities

### UX Flow
1. **Welcome Screen** - Greeting with motivational message
2. **Dashboard** - Stats cards showing completed/pending/overdue tasks
3. **Task List** - AI-prioritized tasks with smart indicators
4. **AI Panel** - Toggle-able assistant with voice commands
5. **Add Task** - Manual or natural language input modes
6. **Task Details** - Rich view with AI suggestions and subtasks

## 🛠️ Technical Architecture

### State Management
- Provider pattern for reactive state management
- Centralized TaskProvider for all task operations

### Local Storage
- SQLite database for persistent task storage
- JSON serialization for complex data structures

### AI Services
- AIService: Smart categorization, prioritization, and suggestions
- VoiceService: Speech-to-text with command processing
- Natural language processing for task enhancement

### Voice Integration
- Speech-to-text using speech_to_text package
- Voice command patterns for common operations
- Microphone permissions handling

## 📱 Voice Commands

### Task Management
- "Add [task description]"
- "Create [task] for [deadline]"
- "Complete [task name]"
- "Delete [task name]"
- "Make [task] high priority"

### Filtering & Views
- "Show completed tasks"
- "Display overdue items"
- "List high priority tasks"
- "Show today's tasks"

### Examples
- "Add buy groceries tomorrow"
- "Create presentation for Monday"
- "Complete workout routine"
- "Show high priority tasks"

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.9.0)
- Dart SDK
- Android Studio / VS Code
- Microphone access for voice features

### Installation
1. Clone the repository
2. Run `flutter pub get` to install dependencies
3. Run `flutter packages pub run build_runner build` to generate code
4. Launch with `flutter run`

### Permissions
The app requires microphone permission for voice commands. Grant permission when prompted for full functionality.

## 🏗️ Project Structure

```
lib/
├── models/           # Data models (Task, Priority)
├── services/         # AI, Voice, and Database services
├── providers/        # State management
├── screens/          # Main app screens
├── widgets/          # Reusable UI components
└── main.dart        # App entry point
```

## 🎯 AI Features in Detail

### Smart Deadline Suggestion
- Analyzes task keywords and complexity
- Considers priority level and user patterns
- Suggests realistic timeframes

### Task Breakdown Algorithm
- Pattern matching for common task types
- Hierarchical subtask generation
- Context-aware step creation

### Priority Scoring
- Urgency calculation based on deadlines
- Importance weighting from keywords
- Age factor for task staleness

### Natural Language Processing
- Deadline extraction from text
- Category classification
- Priority inference from language

## 🔮 Future Enhancements

- Machine learning for personalized suggestions
- Calendar integration
- Team collaboration features
- Advanced analytics and insights
- Cross-platform synchronization
- Habit tracking integration

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

---

**Built with ❤️ and AI magic** ✨
