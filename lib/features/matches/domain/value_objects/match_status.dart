/// Lifecycle of a match, mirroring the Supabase `status` enum.
///
/// * [tbd] — players not yet known (`player1_id`/`player2_id` are null).
/// * [confirmed] — both players set and a `starts_at` exists; predictable
///   while that time is still in the future.
/// * [started] — playing; `actual_sets` is not filled in, but the match is in progress.
/// * [finished] — played; `actual_sets` filled in, scoring can read it.
enum MatchStatus {
  tbd,
  confirmed,
  started,
  finished;

  static MatchStatus fromValue(String value) => switch (value) {
        'tbd' => MatchStatus.tbd,
        'confirmed' => MatchStatus.confirmed,
        'finished' => MatchStatus.finished,
        _ => throw ArgumentError.value(value, 'value', 'Unknown match status'),
      };

  String get value => name;
}
