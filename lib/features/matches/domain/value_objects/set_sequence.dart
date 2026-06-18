import 'package:equatable/equatable.dart';

/// A player side within a match. Predictions and real results are both encoded
/// as ordered lists of sides (`1` = player1, `2` = player2), which keeps them
/// order-stable against a match's `player1_id` / `player2_id` and makes scoring
/// a pure comparison of two `int[]`.
enum MatchSide {
  one(1),
  two(2);

  const MatchSide(this.value);

  final int value;

  MatchSide get other => this == one ? two : one;

  static MatchSide fromValue(int value) => switch (value) {
        1 => MatchSide.one,
        2 => MatchSide.two,
        _ => throw ArgumentError.value(value, 'value', 'Side must be 1 or 2'),
      };
}

/// How "complete & legal" a set sequence is, per the domain rules in §4.
enum SequenceStatus {
  /// Nobody has reached `setsToWin` yet — keep picking.
  incomplete,

  /// A side reached `setsToWin` exactly at the final entry — a real result.
  valid,

  /// Impossible: extra sets after the match was already decided, an over-long
  /// sequence, or a bad entry.
  invalid,
}

/// Result of validating a set sequence against a match format.
class SequenceResult extends Equatable {
  const SequenceResult._(this.status, this.winner);

  const SequenceResult.incomplete() : this._(SequenceStatus.incomplete, null);
  const SequenceResult.invalid() : this._(SequenceStatus.invalid, null);
  const SequenceResult.valid(MatchSide winner)
      : this._(SequenceStatus.valid, winner);

  final SequenceStatus status;

  /// The winning side, only when [status] is [SequenceStatus.valid].
  final MatchSide? winner;

  bool get isValid => status == SequenceStatus.valid;
  bool get isIncomplete => status == SequenceStatus.incomplete;
  bool get isInvalid => status == SequenceStatus.invalid;

  @override
  List<Object?> get props => [status, winner];
}

/// Pure domain rules for tennis set sequences.
///
/// This is the heart of the app: the same functions power the live picker, the
/// "validation by construction" gate, and Phase 2 scoring. No Flutter, no I/O —
/// trivially unit-testable.
abstract final class SetRules {
  SetRules._();

  /// Sets required to win a best-of-[bestOf] match: 2 for bo3, 3 for bo5.
  static int setsToWin(int bestOf) {
    assert(bestOf == 3 || bestOf == 5, 'best_of must be 3 or 5');
    return bestOf ~/ 2 + 1;
  }

  /// Sets won by [side] in [sets].
  static int setsWonBy(List<int> sets, MatchSide side) =>
      sets.where((s) => s == side.value).length;

  /// The side that has *reached* `setsToWin` while tallying [sets] in order, or
  /// `null` if neither has. Stops at the moment a side reaches the target, so it
  /// ignores any (illegal) trailing entries — handy for live winner derivation
  /// and for scoring, where the input is already known to be a real result.
  static MatchSide? decidedWinner(List<int> sets, int bestOf) {
    final target = setsToWin(bestOf);
    var won1 = 0;
    var won2 = 0;
    for (final s in sets) {
      if (s == 1) {
        won1++;
      } else if (s == 2) {
        won2++;
      }
      if (won1 >= target) return MatchSide.one;
      if (won2 >= target) return MatchSide.two;
    }
    return null;
  }

  /// Whether the sequence is decided — i.e. the picker should stop offering more
  /// sets. True the instant one side reaches `setsToWin`.
  static bool isComplete(List<int> sets, int bestOf) =>
      decidedWinner(sets, bestOf) != null;

  /// Whether one more set can legally be appended to the current [sets]. False
  /// once the match is decided or the array is already at [bestOf] length.
  static bool canAppend(List<int> sets, int bestOf) =>
      sets.length < bestOf && !isComplete(sets, bestOf);

  /// Full validation of a complete or partial sequence (§4):
  /// 1. every entry is 1 or 2;
  /// 2. the winner reaches `setsToWin` exactly at the last entry;
  /// 3. length is between `setsToWin` and `bestOf`.
  static SequenceResult validate(List<int> sets, int bestOf) {
    if (sets.any((s) => s != 1 && s != 2)) {
      return const SequenceResult.invalid();
    }
    final target = setsToWin(bestOf);
    var won1 = 0;
    var won2 = 0;
    for (var i = 0; i < sets.length; i++) {
      if (sets[i] == 1) {
        won1++;
      } else {
        won2++;
      }
      final reached = won1 == target
          ? MatchSide.one
          : (won2 == target ? MatchSide.two : null);
      if (reached != null) {
        // A winner is decided here; it must be the final entry.
        if (i != sets.length - 1) return const SequenceResult.invalid();
        if (sets.length > bestOf) return const SequenceResult.invalid();
        return SequenceResult.valid(reached);
      }
    }
    // Nobody reached the target: still a legal partial pick, unless we've
    // already used every available set without a winner (impossible).
    return sets.length >= bestOf
        ? const SequenceResult.invalid()
        : const SequenceResult.incomplete();
  }
}
