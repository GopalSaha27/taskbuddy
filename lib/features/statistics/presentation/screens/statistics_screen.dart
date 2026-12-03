import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../categories/domain/entities/category_entity.dart';
import '../../../tasks/domain/entities/task_entity.dart';

class StatisticsScreen extends StatelessWidget {
  final List<TaskEntity> tasks;
  final List<CategoryEntity> categories;
  final bool isLoading;
  final String? errorMessage;

  const StatisticsScreen({
    super.key,
    required this.tasks,
    required this.categories,
    required this.isLoading,
    required this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: AppColors.error,
                size: 48,
              ),
              const SizedBox(height: 12),
              const Text(
                'Could not load statistics.',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final totalTasks = tasks.length;

    final completedTasks =
        tasks.where((task) => task.isCompleted).length;

    final pendingTasks = totalTasks - completedTasks;

    final completionRate = totalTasks == 0
        ? 0.0
        : completedTasks / totalTasks;

    final uncategorisedTasks = tasks
        .where((task) => task.categoryId == null ||
            !categories.any(
              (category) => category.id == task.categoryId,
            ))
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Productivity',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Track your task completion and progress.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 24),

          _CompletionCard(
            completionRate: completionRate,
            completedTasks: completedTasks,
            totalTasks: totalTasks,
          ),

          const SizedBox(height: 20),

          const Text(
            'Task Overview',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Total',
                  count: totalTasks,
                  icon: Icons.checklist_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  title: 'Completed',
                  count: completedTasks,
                  icon: Icons.task_alt_rounded,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  title: 'Pending',
                  count: pendingTasks,
                  icon: Icons.pending_actions_rounded,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          const Text(
            'Category Breakdown',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 12),

          _buildCategoryBreakdown(
            totalTasks,
            uncategorisedTasks,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdown(
    int totalTasks,
    int uncategorisedTasks,
  ) {
    if (totalTasks == 0) {
      return const _EmptyStatistics();
    }

    if (categories.isEmpty) {
      return _CategoryRow(
        name: 'Uncategorised',
        count: uncategorisedTasks,
        totalTasks: totalTasks,
        color: AppColors.secondaryText,
      );
    }

    final categoryRows = categories.map((category) {
      final count = tasks
          .where((task) => task.categoryId == category.id)
          .length;

      return _CategoryRow(
        name: category.name,
        count: count,
        totalTasks: totalTasks,
        color: _parseCategoryColor(category.color),
      );
    }).toList();

    if (uncategorisedTasks > 0) {
      categoryRows.add(
        _CategoryRow(
          name: 'Uncategorised',
          count: uncategorisedTasks,
          totalTasks: totalTasks,
          color: AppColors.secondaryText,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: categoryRows,
      ),
    );
  }

  Color _parseCategoryColor(String color) {
    try {
      final cleanedColor = color.replaceAll('#', '');
      final value = int.parse(cleanedColor, radix: 16);

      return Color(
        cleanedColor.length == 6
            ? 0xFF000000 | value
            : value,
      );
    } catch (_) {
      return AppColors.primary;
    }
  }
}

class _CompletionCard extends StatelessWidget {
  final double completionRate;
  final int completedTasks;
  final int totalTasks;

  const _CompletionCard({
    required this.completionRate,
    required this.completedTasks,
    required this.totalTasks,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (completionRate * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.deepPurple,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Completion Rate',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$percentage%',
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
              const Spacer(),
              Text(
                '$completedTasks of $totalTasks tasks',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: completionRate,
              minHeight: 10,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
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

class _CategoryRow extends StatelessWidget {
  final String name;
  final int count;
  final int totalTasks;
  final Color color;

  const _CategoryRow({
    required this.name,
    required this.count,
    required this.totalTasks,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalTasks == 0
        ? 0.0
        : count / totalTasks;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
              Text(
                '$count tasks',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: AppColors.background,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyStatistics extends StatelessWidget {
  const _EmptyStatistics();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.analytics_outlined,
            size: 48,
            color: AppColors.secondaryText,
          ),
          SizedBox(height: 12),
          Text(
            'No statistics available yet.',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Create tasks to see your productivity overview.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
