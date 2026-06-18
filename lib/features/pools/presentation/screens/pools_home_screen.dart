import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../application/pools_providers.dart';

/// Pools the user owns or has joined, with entry points to create / join.
class PoolsHomeScreen extends ConsumerWidget {
  const PoolsHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final poolsAsync = ref.watch(myPoolsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your pools'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            icon: const Icon(Icons.brightness_6_outlined),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
          ),
          IconButton(
            tooltip: 'Join a pool',
            icon: const Icon(Icons.group_add_outlined),
            onPressed: () => _showJoinSheet(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.goNamed(Routes.createPoolName),
        icon: const Icon(Icons.add),
        label: const Text('Create pool'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(myPoolsProvider),
        child: poolsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _ErrorState(message: '$e'),
          data: (pools) {
            if (pools.isEmpty) {
              return const _EmptyState();
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: pools.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final pool = pools[i];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    title: Text(pool.name,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('Code ${pool.joinCode}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.goNamed(
                      Routes.poolViewName,
                      pathParameters: {'poolId': pool.id},
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _showJoinSheet(BuildContext context) async {
    final controller = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Join a pool',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Pool code'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                final code = controller.text.trim();
                if (code.isEmpty) return;
                Navigator.of(context).pop();
                context.goNamed(Routes.joinName, pathParameters: {'code': code});
              },
              child: const Text('Join'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      children: [
        const SizedBox(height: 120),
        Icon(Icons.emoji_events_outlined,
            size: 56, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(height: 16),
        Center(
          child: Text('No pools yet',
              style: theme.textTheme.titleMedium),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text('Create one or join with a code.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}
