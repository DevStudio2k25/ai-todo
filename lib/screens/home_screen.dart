import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../widgets/task_list.dart';
import '../widgets/stats_cards.dart';

import '../widgets/simple_add_task_dialog.dart';
import '../widgets/bulk_task_dialog.dart';
import '../widgets/filter_chips.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _fabAnimationController;
  late AnimationController _headerAnimationController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _headerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _headerAnimationController.forward();
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    _headerAnimationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          _buildHeader(),
          _buildSearchBar(),
          _buildStatsCards(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const FilterChips(),
                  const SizedBox(height: 24), // Gap between filter and task list
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: TaskList()),
        ],
      ),
      floatingActionButton: _buildFloatingActionButtons(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildHeader() {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left side: Logo + Text
                Row(
                  children: [
                    // App Logo
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/logo/todo.jpg',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
                    
                    const SizedBox(width: 16),
                    
                    // App Title and Greeting
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getGreeting(),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.2),
                        const SizedBox(height: 4),
                        ShaderMask(
                          shaderCallback: (bounds) => LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              Theme.of(context).colorScheme.secondary,
                            ],
                          ).createShader(const Rect.fromLTWH(0, 0, 200, 70)),
                          child: Text(
                            'AI Todo',
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ).animate().fadeIn(duration: 800.ms, delay: 200.ms).slideX(begin: -0.2),
                      ],
                    ),
                  ],
                ),
                // Removed auto awesome icon - clean header design
              ],
            ),
            const SizedBox(height: 8),
            Consumer<TaskProvider>(
              builder: (context, taskProvider, child) {
                return Text(
                  _getMotivationalMessage(taskProvider),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ).animate().fadeIn(duration: 800.ms, delay: 600.ms);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: TextField(
          controller: _searchController,
          onChanged: (value) {
            context.read<TaskProvider>().setSearchQuery(value);
          },
          decoration: InputDecoration(
            hintText: 'Search tasks...',
            prefixIcon: Icon(
              Icons.search_rounded,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            // AI panel toggle removed
          ),
        ).animate().fadeIn(duration: 600.ms, delay: 800.ms).slideY(begin: 0.2),
      ),
    );
  }

  Widget _buildStatsCards() {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.all(24),
        child: const StatsCards().animate().fadeIn(duration: 800.ms, delay: 1000.ms),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const FilterChips().animate().fadeIn(duration: 600.ms, delay: 1200.ms),
      ),
    );
  }

  Widget _buildTaskList() {
    return SliverToBoxAdapter(
      child: const TaskList().animate().fadeIn(duration: 800.ms, delay: 1400.ms),
    );
  }

  Widget _buildFloatingActionButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton(
          heroTag: "bulk_tasks",
          onPressed: () => _showBulkTaskDialog(),
          backgroundColor: Theme.of(context).colorScheme.tertiary,
          foregroundColor: Theme.of(context).colorScheme.onTertiary,
          child: const Icon(Icons.auto_awesome_rounded),
        ).animate().fadeIn(duration: 600.ms, delay: 1600.ms).scale(begin: const Offset(0.8, 0.8)),
        const SizedBox(height: 16),
        FloatingActionButton(
          heroTag: "add_task",
          onPressed: () => _showAddTaskDialog(),
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          child: const Icon(Icons.add_rounded),
        ).animate().fadeIn(duration: 600.ms, delay: 1800.ms).scale(begin: const Offset(0.8, 0.8)),
      ],
    );
  }

  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => const SimpleAddTaskDialog(),
    );
  }

  void _showBulkTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => const BulkTaskDialog(),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning! ☀️';
    } else if (hour < 17) {
      return 'Good Afternoon! 🌤️';
    } else {
      return 'Good Evening! 🌙';
    }
  }

  String _getMotivationalMessage(TaskProvider taskProvider) {
    final pending = taskProvider.pendingTasks;
    final completed = taskProvider.completedTasks;
    final overdue = taskProvider.overdueTasks;

    if (overdue > 0) {
      return '⚡ You have $overdue overdue tasks. Let\'s tackle them!';
    } else if (pending == 0) {
      return '🎉 All caught up! You\'re doing amazing!';
    } else if (completed > pending) {
      return '🚀 Great progress! $completed completed, $pending to go.';
    } else {
      return '💪 You\'ve got $pending tasks ahead. Let\'s make it happen!';
    }
  }
}
