import 'package:flutter/material.dart';

import '../models/activity.dart';
import '../theme/app_theme.dart';

class ActivityTile extends StatelessWidget {
  final Activity activity;
  final VoidCallback? onDelete;

  const ActivityTile({super.key, required this.activity, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey<String>(activity.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => onDelete?.call(),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          leading: _ActivityIcon(type: activity.type),
          title: Text(
            activity.type.label,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          subtitle: Text(
            _formatDateTime(activity.recordedAt),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          trailing: Text(
            '${_formatValue(activity.value)} ${activity.type.unit}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.emerald,
                ),
          ),
        ),
      ),
    );
  }

  static String _formatValue(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(1);
  }

  static String _formatDateTime(DateTime dt) {
    final DateTime local = dt.toLocal();
    final String h = local.hour.toString().padLeft(2, '0');
    final String m = local.minute.toString().padLeft(2, '0');
    return '${local.day}.${local.month.toString().padLeft(2, '0')} $h:$m';
  }
}

class _ActivityIcon extends StatelessWidget {
  final ActivityType type;
  const _ActivityIcon({required this.type});

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    switch (type) {
      case ActivityType.steps:
        icon = Icons.directions_walk;
      case ActivityType.water:
        icon = Icons.water_drop_outlined;
      case ActivityType.sleep:
        icon = Icons.bedtime_outlined;
      case ActivityType.workout:
        icon = Icons.fitness_center;
    }
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.emerald.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Icon(icon, color: AppColors.emerald, size: 20),
    );
  }
}
