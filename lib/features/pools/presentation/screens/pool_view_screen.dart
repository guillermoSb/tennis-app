import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../matches/application/matches_providers.dart';
import '../../../matches/domain/entities/match.dart';
import '../../../matches/domain/value_objects/match_status.dart';
import '../../../players/application/players_providers.dart';
import '../../../players/domain/entities/player.dart';
import '../../../players/domain/value_objects/country_flag.dart';
import '../../../predictions/application/predictions_providers.dart';
import '../../application/pools_providers.dart';

/// The tournament's matches for a pool: confirmed (predictable), tbd, finished.
class PoolViewScreen extends ConsumerWidget {
  const PoolViewScreen({super.key, required this.poolId});

  final String poolId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final poolAsync = ref.watch(poolProvider(poolId));
    return Scaffold(
      appBar: AppBar(
        title: Text(poolAsync.valueOrNull?.name ?? 'Pool'),
      ),
      body: poolAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (pool) {
          if (pool == null) {
            return const Center(child: Text('Pool not found'));
          }
          return _MatchList(poolId: poolId, tournamentId: pool.tournamentId);
        },
      ),
    );
  }
}

class _MatchList extends ConsumerWidget {
  const _MatchList({required this.poolId, required this.tournamentId});

  final String poolId;
  final String tournamentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchesAsync = ref.watch(matchesForTournamentProvider(tournamentId));
    final predictions = ref.watch(myPredictionsForPoolProvider(poolId));
    return matchesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (matches) {
        // Keyed by the stable tournamentId — the id set is derived inside the
        // provider, so this never churns (see tournamentPlayersProvider).
        final players = ref.watch(tournamentPlayersProvider(tournamentId));

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(matchesForTournamentProvider(tournamentId));
            ref.invalidate(myPredictionsForPoolProvider(poolId));
          },
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: matches.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final match = matches[i];
              return _MatchTile(
                poolId: poolId,
                match: match,
                players: players.valueOrNull ?? const {},
                hasPrediction:
                    predictions.valueOrNull?.containsKey(match.id) ?? false,
              );
            },
          ),
        );
      },
    );
}
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({
    required this.poolId,
    required this.match,
    required this.players,
    required this.hasPrediction,
  });

  final String poolId;
  final Match match;
  final Map<int, Player> players;
  final bool hasPrediction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final predictable = match.isPredictable();
    final p1 = match.player1Id == null ? null : players[match.player1Id];
    final p2 = match.player2Id == null ? null : players[match.player2Id];

    return Card(
      child: Opacity(
        opacity: match.status == MatchStatus.tbd ? 0.6 : 1,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: predictable
              ? () => context.goNamed(
                    Routes.predictionName,
                    pathParameters: {'poolId': poolId, 'matchId': match.id},
                  )
              : null,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _StatusBadge(status: match.status),
                    const Spacer(),
                    if (match.round != null)
                      Text(match.round!,
                          style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
                const SizedBox(height: 12),
                _playerRow(theme, p1, match.status, isTbd: p1 == null),
                const SizedBox(height: 6),
                _playerRow(theme, p2, match.status, isTbd: p2 == null),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text('Best of ${match.bestOf}',
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                    const Spacer(),
                    if (match.status == MatchStatus.finished &&
                        match.actualSets != null)
                      Text('Result ${match.actualSets!.join('-')}',
                          style: theme.textTheme.labelMedium)
                    else if (hasPrediction)
                      Row(
                        children: [
                          Icon(Icons.check_circle,
                              size: 16, color: theme.colorScheme.primary),
                          const SizedBox(width: 4),
                          Text('Predicted',
                              style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.primary)),
                        ],
                      )
                    else if (predictable)
                      Text('Tap to predict',
                          style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.primary)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _playerRow(ThemeData theme, Player? player, MatchStatus status,
      {required bool isTbd}) {
    if (isTbd) {
      return Text('Players TBD',
          style: theme.textTheme.titleMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant));
    }
    return Row(
      children: [
        Text(CountryFlag.fromCountryName(player!.country),
            style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(player.name,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
        ),
        if (player.rank != null)
          Text('#${player.rank}',
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final MatchStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, color) = switch (status) {
      MatchStatus.confirmed => ('Confirmed', theme.colorScheme.primary),
      MatchStatus.started => ('In progress', theme.colorScheme.primary),
      MatchStatus.tbd => ('TBD', theme.colorScheme.onSurfaceVariant),
      MatchStatus.finished => ('Finished', theme.colorScheme.tertiary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
          style: theme.textTheme.labelSmall
              ?.copyWith(color: color, fontWeight: FontWeight.w600)),
    );
  }
}
