import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/activity.dart';
import '../../providers/activities_provider.dart';
import '../../providers/auth_provider.dart';
import '../../router/app_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/activity_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Activity>> activities =
        ref.watch(activitiesControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Healthify'),
        actions: <Widget>[
          IconButton(
            onPressed: () =>
                ref.read(authControllerProvider.notifier).logout(),
            icon: const Icon(Icons.logout, color: AppColors.slate500),
            tooltip: 'Sign out',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.addActivity),
        backgroundColor: AppColors.emerald,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Log activity'),
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(activitiesControllerProvider.notifier).refresh(),
        child: activities.when(
          data: _ActivitiesList.new,
          error: (Object error, StackTrace _) => _ErrorView(
            message: error.toString(),
            onRetry: () =>
                ref.read(activitiesControllerProvider.notifier).refresh(),
          ),
          loading: () =>
              const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}

class _ActivitiesList extends ConsumerWidget {
  final List<Activity> activities;
  const _ActivitiesList(this.activities);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (activities.isEmpty) {
      return const _EmptyView();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: activities.length,
      itemBuilder: (BuildContext context, int index) {
        final Activity activity = activities[index];
        return ActivityTile(
          activity: activity,
          onDelete: () => ref
              .read(activitiesControllerProvider.notifier)
              .delete(activity.id),
        );
      },
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(
            Icons.insert_chart_outlined,
            size: 64,
            color: AppColors.slate500,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No activity yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Tap "Log activity" to record your first one.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              message,
              style: const TextStyle(color: AppColors.danger),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
