import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../tournaments/application/tournaments_providers.dart';
import '../../application/pools_providers.dart';

/// Pick a tournament, name the pool → generates a join code.
class CreatePoolScreen extends ConsumerStatefulWidget {
  const CreatePoolScreen({super.key});

  @override
  ConsumerState<CreatePoolScreen> createState() => _CreatePoolScreenState();
}

class _CreatePoolScreenState extends ConsumerState<CreatePoolScreen> {
  final _nameController = TextEditingController();
  String? _tournamentId;
  bool _busy = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _nameController.text.trim();
    final tournamentId = _tournamentId;
    if (name.isEmpty || tournamentId == null) return;
    setState(() => _busy = true);
    try {
      final pool = await ref
          .read(poolsRepositoryProvider)
          .createPool(tournamentId: tournamentId, name: name);
      ref.invalidate(myPoolsProvider);
      if (!mounted) return;
      context.goNamed(Routes.poolViewName, pathParameters: {'poolId': pool.id});
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tournamentsAsync = ref.watch(tournamentsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Create pool')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            tournamentsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('$e'),
              data: (tournaments) => DropdownButtonFormField<String>(
                initialValue: _tournamentId,
                decoration: const InputDecoration(labelText: 'Tournament'),
                items: [
                  for (final t in tournaments)
                    DropdownMenuItem(value: t.id, child: Text(t.name)),
                ],
                onChanged: (v) => setState(() => _tournamentId = v),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Pool name'),
            ),
            const Spacer(),
            FilledButton(
              onPressed: _busy ? null : _create,
              child: _busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Create & get join code'),
            ),
          ],
        ),
      ),
    );
  }
}
