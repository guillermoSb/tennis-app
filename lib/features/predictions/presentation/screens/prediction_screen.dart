import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../matches/application/matches_providers.dart';
import '../../../matches/domain/entities/match.dart';
import '../../../matches/domain/value_objects/set_sequence.dart';
import '../../../players/application/players_providers.dart';
import '../../../players/domain/entities/player.dart';
import '../../../players/domain/value_objects/country_flag.dart';
import '../../application/predictions_providers.dart';

/// The per-set prediction entry experience — the polished heart of the app.
///
/// This is a functional baseline: it builds the set sequence by construction
/// (impossible picks are simply never offered), derives the winner live, and
/// upserts on save. The visual polish budget goes here next.
class PredictionScreen extends ConsumerWidget {
  const PredictionScreen({
    super.key,
    required this.poolId,
    required this.matchId,
  });

  final String poolId;
  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchAsync = ref.watch(matchProvider(matchId));
    return Scaffold(
      appBar: AppBar(title: const Text('Your prediction')),
      body: matchAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (match) {
          if (match == null) {
            return const Center(child: Text('Match not found'));
          }
          final existing = ref
              .watch(myPredictionProvider(
                  (poolId: poolId, matchId: matchId)))
              .valueOrNull;
          return _Picker(
            poolId: poolId,
            match: match,
            initialPicks: existing?.predictedSets,
          );
        },
      ),
    );
  }
}

class _Picker extends ConsumerStatefulWidget {
  const _Picker({
    required this.poolId,
    required this.match,
    this.initialPicks,
  });

  final String poolId;
  final Match match;
  final List<int>? initialPicks;

  @override
  ConsumerState<_Picker> createState() => _PickerState();
}

class _PickerState extends ConsumerState<_Picker> {
  late List<int> _picks = [...?widget.initialPicks];
  bool _saving = false;

  Match get _match => widget.match;
  int get _bestOf => _match.bestOf;

  void _pickSet(int index, int side) {
    setState(() {
      if (index < _picks.length) {
        // Editing an earlier set invalidates everything after it.
        _picks = [..._picks.sublist(0, index), side];
      } else {
        _picks = [..._picks, side];
      }
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(predictionsRepositoryProvider).upsert(
            poolId: widget.poolId,
            matchId: _match.id,
            predictedSets: _picks,
          );
      ref.invalidate(myPredictionsForPoolProvider(widget.poolId));
      ref.invalidate(
          myPredictionProvider((poolId: widget.poolId, matchId: _match.id)));
      if (!mounted) return;
      context.pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Stable, tournamentId-keyed — avoids the fresh-Set family-key loop.
    final players =
        ref.watch(tournamentPlayersProvider(_match.tournamentId)).valueOrNull ??
            const {};
    final p1 = players[_match.player1Id];
    final p2 = players[_match.player2Id];

    final result = SetRules.validate(_picks, _bestOf);
    final canAppend = SetRules.canAppend(_picks, _bestOf);
    final rowCount = _picks.length + (canAppend ? 1 : 0);

    return Column(
      children: [
        _Header(match: _match, p1: p1, p2: p2),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rowCount,
            itemBuilder: (context, i) {
              final selected = i < _picks.length ? _picks[i] : null;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _SetRow(
                  setNumber: i + 1,
                  label1: p1?.name ?? 'Player 1',
                  label2: p2?.name ?? 'Player 2',
                  selectedSide: selected,
                  onPick: (side) => _pickSet(i, side),
                ),
              );
            },
          ),
        ),
        _ResultBar(
          result: result,
          picks: _picks,
          p1Name: p1?.name ?? 'Player 1',
          p2Name: p2?.name ?? 'Player 2',
          bestOf: _bestOf,
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: FilledButton(
              onPressed: result.isValid && !_saving ? _save : null,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Save prediction'),
            ),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.match, this.p1, this.p2});

  final Match match;
  final Player? p1;
  final Player? p2;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _name(theme, p1, 'Player 1'),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text('vs',
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          _name(theme, p2, 'Player 2'),
          const SizedBox(height: 8),
          Text('Best of ${match.bestOf}',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _name(ThemeData theme, Player? player, String fallback) {
    final flag =
        player == null ? '' : '${CountryFlag.fromCountryName(player.country)} ';
    return Text('$flag${player?.name ?? fallback}',
        style:
            theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600));
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.setNumber,
    required this.label1,
    required this.label2,
    required this.selectedSide,
    required this.onPick,
  });

  final int setNumber;
  final String label1;
  final String label2;
  final int? selectedSide;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Set $setNumber',
            style: theme.textTheme.labelMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _SideButton(
                label: label1,
                selected: selectedSide == 1,
                onTap: () => onPick(1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SideButton(
                label: label2,
                selected: selectedSide == 2,
                onTap: () => onPick(2),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected
          ? theme.colorScheme.primary
          : theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 52,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: selected
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultBar extends StatelessWidget {
  const _ResultBar({
    required this.result,
    required this.picks,
    required this.p1Name,
    required this.p2Name,
    required this.bestOf,
  });

  final SequenceResult result;
  final List<int> picks;
  final String p1Name;
  final String p2Name;
  final int bestOf;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = switch (result.status) {
      SequenceStatus.incomplete =>
        'Keep picking — ${SetRules.setsToWin(bestOf)} sets to win.',
      SequenceStatus.invalid => 'That sequence isn\'t possible.',
      SequenceStatus.valid => _validText(),
    };
    final color = result.isValid
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return Container(
      width: double.infinity,
      color: theme.colorScheme.surfaceContainerLow,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.titleSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }

  String _validText() {
    final winner = result.winner!;
    final winnerName = winner == MatchSide.one ? p1Name : p2Name;
    final won = SetRules.setsWonBy(picks, winner);
    final lost = SetRules.setsWonBy(picks, winner.other);
    return 'You predict $winnerName in ${picks.length} — $won–$lost';
  }
}
