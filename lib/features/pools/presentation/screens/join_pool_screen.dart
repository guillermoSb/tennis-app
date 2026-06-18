import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../application/pools_providers.dart';

/// Resolves a `/join/<code>` deep link: joins the pool then opens its view.
class JoinPoolScreen extends ConsumerStatefulWidget {
  const JoinPoolScreen({super.key, required this.code});

  final String code;

  @override
  ConsumerState<JoinPoolScreen> createState() => _JoinPoolScreenState();
}

class _JoinPoolScreenState extends ConsumerState<JoinPoolScreen> {
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _join());
  }

  Future<void> _join() async {
    try {
      final pool =
          await ref.read(poolsRepositoryProvider).joinByCode(widget.code);
      ref.invalidate(myPoolsProvider);
      if (!mounted) return;
      context.goNamed(Routes.poolViewName, pathParameters: {'poolId': pool.id});
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Joining pool')),
      body: Center(
        child: _error == null
            ? const CircularProgressIndicator()
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("Couldn't join with code “${widget.code}”.",
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => context.goNamed(Routes.poolsName),
                      child: const Text('Back to pools'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
