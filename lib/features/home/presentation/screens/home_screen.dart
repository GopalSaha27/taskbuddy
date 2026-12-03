
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../categories/domain/entities/category_entity.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../../categories/presentation/screens/category_screen.dart';
import '../../../calendar/presentation/screens/calendar_screen.dart';
import '../../../statistics/presentation/screens/statistics_screen.dart';
import '../../../tasks/domain/entities/task_entity.dart';
import '../../../tasks/presentation/providers/task_provider.dart';
import '../../../tasks/presentation/screens/add_edit_task_screen.dart';
import '../../../tasks/presentation/widgets/task_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _loadedUserId;
  int _selectedIndex = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final user = context.read<AuthProvider>().currentUser;

    if (user != null && _loadedUserId != user.uid) {
      _loadedUserId = user.uid;

      context.read<TaskProvider>().loadTasks(user.uid);
      context.read<CategoryProvider>().loadCategories(user.uid);
    }
  }

  Future<void> _handleLogout() async {
    await context.read<AuthProvider>().signOut();
  }

  void _openCategoryScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CategoryScreen(),
      ),
    );
  }

  Future<void> _openTaskScreen({TaskEntity? task}) async {
    final user = context.read<AuthProvider>().currentUser;

    if (user == null) return;

    final result = await Navigator.push<TaskEntity>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditTaskScreen(task: task),
      ),
    );

    if (!mounted || result == null) return;

    try {
      final provider = context.read<TaskProvider>();

      if (task == null) {
        await provider.addTask(user.uid, result);
      } else {
        await provider.updateTask(user.uid, result);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            task == null
                ? 'Task created successfully!'
                : 'Task updated successfully!',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      _showError(error);
    }
  }

  Future<void> _deleteTask(TaskEntity task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Task?'),
          content: Text(
            'Are you sure you want to delete "${task.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final user = context.read<AuthProvider>().currentUser;

    if (user == null) return;

    try {
      await context.read<TaskProvider>().deleteTask(
            user.uid,
            task.id,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task deleted successfully!'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      _showError(error);
    }
  }

  Future<void> _toggleTask(
    TaskEntity task,
    bool isCompleted,
  ) async {
    final user = context.read<AuthProvider>().currentUser;

    if (user == null) return;

    try {
      await context.read<TaskProvider>().toggleTaskCompletion(
            user.uid,
            task.id,
            isCompleted,
          );
    } catch (error) {
      if (!mounted) return;
      _showError(error);
    }
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Something went wrong: $error'),
        backgroundColor: AppColors.error,
      ),
    );
  }

  CategoryEntity? _findCategory(
    TaskEntity task,
    List<CategoryEntity> categories,
  ) {
    if (task.categoryId == null) return null;

    for (final category in categories) {
      if (category.id == task.categoryId) {
        return category;
      }
    }

    return null;
  }

  String _formatName(String? name) {
    if (name == null || name.trim().isEmpty) {
      return 'User';
    }

    return name
        .trim()
        .split(RegExp(r'\s+'))
        .map((word) {
          if (word.isEmpty) return word;

          return '${word[0].toUpperCase()}'
              '${word.substring(1).toLowerCase()}';
        })
        .join(' ');
  }

  String get _appBarTitle {
    switch (_selectedIndex) {
      case 1:
        return 'Calendar';
      case 2:
        return 'Statistics';
      default:
        return 'TaskBuddy';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final taskProvider = context.watch<TaskProvider>();
    final categoryProvider = context.watch<CategoryProvider>();

    final tasks = taskProvider.tasks;
    final categories = categoryProvider.categories;

    final completedCount =
        tasks.where((task) => task.isCompleted).length;

    final pendingCount = tasks.length - completedCount;

    final displayName = _formatName(user?.displayName);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _appBarTitle,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primaryText,
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _openCategoryScreen,
            icon: const Icon(
              Icons.category_outlined,
              color: AppColors.primaryText,
            ),
            tooltip: 'Categories',
          ),
          IconButton(
            onPressed: _handleLogout,
            icon: const Icon(
              Icons.logout,
              color: AppColors.primaryText,
            ),
            tooltip: 'Logout',
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTaskScreen(),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),

      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            _buildHomeContent(
              displayName,
              tasks,
              pendingCount,
              completedCount,
              taskProvider,
              categories,
            ),

            CalendarScreen(
              tasks: tasks,
              categories: categories,
              isLoading: taskProvider.isLoading,
              errorMessage: taskProvider.errorMessage,
              onTaskTap: (task) {
                _openTaskScreen(task: task);
              },
              onTaskToggle: _toggleTask,
              onTaskDelete: _deleteTask,
            ),

            StatisticsScreen(
              tasks: tasks,
              categories: categories,
              isLoading: taskProvider.isLoading,
              errorMessage: taskProvider.errorMessage,
            ),
          ],
        ),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.primary.withValues(alpha: 0.12),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics_rounded),
            label: 'Statistics',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent(
    String displayName,
    List<TaskEntity> tasks,
    int pendingCount,
    int completedCount,
    TaskProvider taskProvider,
    List<CategoryEntity> categories,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, $displayName!',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Let's make today productive.",
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Total Tasks',
                      count: tasks.length,
                      icon: Icons.checklist_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Pending',
                      count: pendingCount,
                      icon: Icons.pending_actions_rounded,
                      color: AppColors.warning,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Completed',
                      count: completedCount,
                      icon: Icons.task_alt_rounded,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'My Tasks',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryText,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: _buildTaskList(
            taskProvider,
            categories,
          ),
        ),
      ],
    );
  }

  Widget _buildTaskList(
    TaskProvider provider,
    List<CategoryEntity> categories,
  ) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      );
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.error,
              ),
              const SizedBox(height: 12),
              const Text(
                'Could not load tasks.',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  final user =
                      context.read<AuthProvider>().currentUser;

                  if (user != null) {
                    provider.loadTasks(user.uid);
                  }
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.tasks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.task_alt_rounded,
                size: 72,
                color: AppColors.primary.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              const Text(
                'No tasks yet!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap Add Task to create your first task.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 90),
      itemCount: provider.tasks.length,
      itemBuilder: (context, index) {
        final task = provider.tasks[index];

        final category = _findCategory(
          task,
          categories,
        );

        return TaskCard(
          task: task,
          category: category,
          onToggle: (value) {
            _toggleTask(task, value);
          },
          onTap: () {
            _openTaskScreen(task: task);
          },
          onDelete: () {
            _deleteTask(task);
          },
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 10),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
