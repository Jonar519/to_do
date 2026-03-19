import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../services/time_format.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/ring_progress.dart';
import '../../../widgets/soft_card.dart';
import '../../../widgets/task_tile.dart';
import '../data/task.dart';
import 'tasks_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TasksController>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TasksController>();
    final now = DateTime.now();
    final todayTasks = controller.tasksForDay(now);
    final todayDone = controller.completedCount(todayTasks);

    final weekTasks = _weekTasks(controller.tasks, now);
    final weeklyDone = controller.completedCount(weekTasks);
    final weeklyPending = weekTasks.length - weeklyDone;
    final weeklyProgress = controller.progressFor(weekTasks);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            radius: 26,
            child: Row(
              children: [
                RingProgress(value: weeklyProgress, size: 54, strokeWidth: 6),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Weekly Tasks',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const Spacer(),
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _CountPill(
                            value: weeklyDone.toString(),
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 10),
                          _CountPill(
                            value: weeklyPending.toString(),
                            color: AppColors.danger,
                            background: AppColors.dangerSoft,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Text(
                'Today Tasks',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              Text(
                '$todayDone of ${todayTasks.length}',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _RoundedLinearProgress(value: controller.progressFor(todayTasks)),
          const SizedBox(height: 18),
          Expanded(
            child: controller.loading
                ? const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 110),
                    itemCount: todayTasks.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final task = todayTasks[index];
                      return TaskTile(
                        title: task.title,
                        timeLabel: _timeLabel(task),
                        completed: task.isCompleted,
                        onToggle: () => context
                            .read<TasksController>()
                            .toggleCompleted(task),
                        onLongPress: () => _confirmDelete(context, task),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Task task) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: Text('Eliminar "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<TasksController>().deleteById(task.id);
    }
  }

  String _timeLabel(Task task) {
    final due = task.dueTime;
    if (due == null) return '--';
    return TimeFormat.badge(due);
  }

  List<Task> _weekTasks(List<Task> all, DateTime now) {
    final start = _startOfWeek(now);
    final end = start.add(const Duration(days: 7));
    return all
        .where((t) {
          final dt = t.dueTime ?? t.createdAt;
          return !dt.isBefore(start) && dt.isBefore(end);
        })
        .toList(growable: false);
  }

  DateTime _startOfWeek(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final weekday = d.weekday;
    return d.subtract(Duration(days: weekday - DateTime.monday));
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({
    required this.value,
    required this.color,
    this.background = AppColors.surfaceSoft,
  });

  final String value;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 30,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.stroke),
      ),
      alignment: Alignment.center,
      child: Text(
        value,
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: color,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _RoundedLinearProgress extends StatelessWidget {
  const _RoundedLinearProgress({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 10,
        child: LinearProgressIndicator(
          value: clamped,
          backgroundColor: const Color(0xFFE6F3EF),
          color: AppColors.primary,
        ),
      ),
    );
  }
}
