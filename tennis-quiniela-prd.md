# PRD — Tennis Quiniela (Pools Build)

**Author:** (you)
**Date:** 2026-06-17 (rev. 2 — adds tournaments, pools, TBD matches, scoring)
**Build window:** Originally one weekend; pools + scoring push this to ~3–4 focused days
**Goal type:** Polished core feature, now reachable through a real pool/tournament flow
**Stack:** Flutter (client) + Supabase (auth, Postgres, RLS)

---

## 0. What changed in this revision

This rev folds in two structural changes on top of the original weekend cut:

1. **Tournaments → Pools.** Tournaments (e.g. US Open) live in Supabase. A user creates a **pool** based on a tournament; a **join link/code** is generated so friends can join. Matches for the tournament are pre-created in Supabase, but only **confirmed** matches carry player info — the rest are **TBD**. When a match finishes, you fill in `actual_sets` by hand, which implies the winner.
2. **Scoring is now in.** Within a pool, a correct **winner** earns **1 point**; a correct **whole outcome** (the exact set sequence, e.g. `[1,2,1]` for best-of-3) earns **3 points**. The data model and a scoring function are specced here; the live leaderboard is still the last thing to build.

The polished heart of the app is unchanged: **the per-set prediction entry experience.** Everything else exists to make it reachable inside a real pool.

---

## 1. One-liner

A *quiniela* for tennis: friends join a pool for a tournament and predict each confirmed match **set by set**. The per-set picks automatically imply the match winner. Predicting Alcaraz vs Sinner as `[Alcaraz, Sinner, Alcaraz, Alcaraz]` means you called the match 3–1 for Alcaraz.

## 2. The core feature (read this twice)

The single feature being polished is still the **per-set prediction entry experience**:

> A signed-in friend, who is a member of a pool, opens a **confirmed, not-yet-started** match and submits a per-set prediction. The app builds the set sequence as they tap, **derives the match winner live**, **prevents impossible sequences**, and **persists the prediction to Supabase** so it can't be edited after the match starts.

Pools, tournaments, TBD handling, and scoring are the scaffolding that makes this a real game with friends. Scoring *computation* and the leaderboard UI are the last things built (Phase 2 below) — but the schema supports them from day one so nothing has to be reworked.

## 3. Scope

### Phase 1 — must ship, polished
- Minimal auth so predictions belong to a person (Supabase anonymous or magic-link sign-in), with a one-time `display_name`.
- **Tournaments** read from Supabase (you seed these).
- **Create a pool** for a tournament → generates a shareable **join code/link**.
- **Join a pool** by code/link.
- A **pool view** listing the tournament's matches: `confirmed` (predictable), `tbd` (shown, not predictable), `finished` (shows the actual result).
- Player names/flags on confirmed matches, sourced from an imported players table.
- The **per-set prediction screen**: tap a winner for each set, live winner derivation, sequence validation, save.
- Predictions persisted, one per `(pool, user, match)`, **locked** once the match start time passes or the match isn't confirmed.

### Phase 2 — planned, build after Phase 1 is solid
- **Scoring computation** against `actual_sets` (1 pt winner / 3 pts exact sequence — see §9 and Appendix A).
- **Leaderboard / standings** within a pool.

### Out of scope (still cut)
- Live score updates or any external live data feed (you fill results by hand).
- Editing or deleting a prediction **after the match has started** (before start, editing is allowed — see §4). Deleting is never offered; you can only overwrite.
- Push notifications, profile editing, avatars.
- Doubles, tiebreak-level detail, predicting game scores.
- Bracket auto-advancement (TBD matches are filled in by you manually, not derived from prior results).

## 4. Core domain rules (the part that bites you)

Tennis matches are **best-of-3** or **best-of-5**. Store this per match (`best_of`).

- best_of = 3 → first to **2** sets wins; 2 or 3 sets played.
- best_of = 5 → first to **3** sets wins; 3, 4, or 5 sets played.

Define `sets_to_win = best_of ÷ 2 + 1` (integer): 2 for bo3, 3 for bo5.

**Prediction representation.** Store the prediction as an ordered array of side picks, where each entry is `1` (player1) or `2` (player2), e.g. `[1,2,1,1]`. Using sides (not player IDs) keeps it order-stable with the match's `player1_id` / `player2_id`. `actual_sets` uses the **same encoding**, so scoring is a pure comparison of two `int[]`.

**A prediction (and a real result) is valid only if:**
1. The winning side reaches `sets_to_win` **exactly at the last entry** (no sets after the match would already be over).
2. The losing side has fewer than `sets_to_win`.
3. Array length is between `sets_to_win` and `best_of`.

Examples for best_of = 5 (`sets_to_win = 3`):
- `[1,2,1,1]` ✅ side 1 reaches 3 at index 4 → 3–1 win, valid.
- `[1,1,1]` ✅ 3–0, valid.
- `[1,1,1,2]` ❌ side 1 already won at set 3; set 4 can't exist.
- `[1,2,1,2]` ❌ nobody reached 3.

**Winner derivation:** the side that reaches `sets_to_win` is the winner. Derive it; don't ask separately. The same derivation runs twice in the app's life:
- On the **prediction** array → `predicted_winner_side` (the live "magic" while picking).
- On the **`actual_sets`** array → the real winner, used by scoring.

**Predictability gate (NEW).** A match is predictable — meaning a pick can be **created or edited** — only when **all** hold:
- `status = 'confirmed'` (both `player1_id` and `player2_id` are set — it's not TBD),
- `starts_at` is in the future (the lock),
- the current user is a **member of the pool** the prediction is filed under.

The moment `starts_at` passes, the existing pick freezes exactly as it was; no further edits.

**UX consequence:** the picker disables further set inputs the instant one side reaches `sets_to_win`, and surfaces the derived result ("You predict Alcaraz in 4 — 3 sets to 1"). TBD matches render in the pool list but their tile is disabled with a "Players TBD" label; finished matches show the real scoreline.

## 5. Players data — import plan

**One-time CSV load (not a live API).** Use the provided `tennisATPRanking.csv` — ~500 ranked ATP players, already trimmed, so no pre-filtering needed.

- Columns: `<index>, Name, Rank, Points, Country, Tournaments_Played, Best_Rank`.
- `Name` is a **single full-name field** ("Carlos Alcaraz"), not split into first/last.
- `Country` is the **full country name** ("Spain", "United Kingdom", "Czechia") — **not** a 3-letter IOC code. This changes the flag plan: map full country names → emoji, or normalize to ISO codes on import (see §10).
- `Rank` / `Points` come baked in, so there's **no separate rankings join** — you can show seeds directly.

**Steps:**
1. Use `tennisATPRanking.csv` as-is (the leading unnamed column is just a row index — ignore it or map it to `player_id`).
2. Load into the Supabase `players` table via the dashboard's CSV import, or a ~20-line `supabase-py` / JS script. ~500 rows is small enough to drop straight into the picker.
3. Done. No API integration needed.

**License note:** verify the source/license of this CSV before any non-commercial vs commercial use. If it derives from a dataset like Jeff Sackmann's `tennis_atp` (CC BY-NC-SA 4.0 — attribution, non-commercial), those terms carry over. Fine for a friends' project regardless; sort licensing before shipping commercially.

## 6. Tournament & match data — manual entry plan

You seed tournaments and matches directly in the Supabase table editor.

**Tournaments:** one row per event (e.g. "US Open 2026"), optionally with surface.

**Matches:** pre-create the tournament's slots. A match starts life as **TBD**:
- TBD match → `status = 'tbd'`, `player1_id`/`player2_id` `NULL`, `starts_at` may be `NULL`.
- Once players are known → set both player IDs and `starts_at`, flip `status = 'confirmed'`. It's now predictable.
- After it's played → fill `actual_sets` (e.g. `{1,2,1,1}`) and flip `status = 'finished'`. The winner is implied by the array; scoring reads it.

Seed at least one tournament with a few confirmed, one TBD, and one finished match so the pool view shows all three states during a demo.

## 7. Data model (Supabase / Postgres)

```
profiles
  id            uuid pk  (= auth.uid())
  display_name  text

players                           -- from tennisATPRanking.csv (~500 rows)
  player_id     int pk            -- row index from CSV, or a generated id
  name          text              -- full name, e.g. "Carlos Alcaraz"
  country       text              -- full country name, e.g. "Spain" (not IOC)
  rank          int   null        -- current ATP rank (from CSV)
  points        int   null        -- ranking points
  tournaments_played int null
  best_rank     int   null

tournaments                       -- now first-class
  id            uuid pk
  name          text              -- "US Open 2026"
  surface       text  null
  starts_at     timestamptz null

pools                             -- NEW
  id            uuid pk
  tournament_id uuid fk -> tournaments(id)
  owner_id      uuid fk -> profiles(id) default auth.uid()
  name          text
  join_code     text unique       -- short code (e.g. 6 chars); the link embeds it
  created_at    timestamptz default now()
  updated_at    timestamptz default now()   -- bump via trigger on update

pool_members                      -- NEW
  pool_id       uuid fk -> pools(id)
  user_id       uuid fk -> profiles(id) default auth.uid()
  joined_at     timestamptz default now()
  primary key (pool_id, user_id)

matches                           -- now belongs to a tournament; players nullable; tbd/confirmed/finished
  id            uuid pk
  tournament_id uuid fk -> tournaments(id)
  round         text null
  player1_id    int  null fk -> players     -- NULL while TBD
  player2_id    int  null fk -> players     -- NULL while TBD
  best_of       int  check (best_of in (3,5))
  starts_at     timestamptz null            -- set when confirmed; drives the lock
  status        text default 'tbd'
                  check (status in ('tbd','confirmed','finished'))
  actual_sets   int[] null                  -- {1,2,1,1} once finished; implies real winner
  created_at    timestamptz default now()
  updated_at    timestamptz default now()   -- bump on every manual edit (confirm players, mark finished)

predictions                       -- now scoped to a pool
  id                    uuid pk
  pool_id               uuid fk -> pools(id)
  user_id               uuid fk -> profiles(id) default auth.uid()
  match_id              uuid fk -> matches(id)
  predicted_sets        int[]                -- {1,2,1,1}
  predicted_winner_side int                  -- 1 or 2, derived on insert
  created_at            timestamptz default now()
  updated_at            timestamptz default now()   -- bumps when a pick is edited before lock
  unique (pool_id, user_id, match_id)
```

**Decision — prediction scope (flag this).** Predictions are keyed by `(pool, user, match)`, so each pool is its own contest. Cost: a user in two pools on the same tournament predicts each match twice. The simpler alternative is global `(user, match)` predictions that count in every pool you're in — less typing, but you can't have different picks per pool. Per-pool is the recommended default because it matches the "a pool is the game" mental model and makes leaderboards trivially pool-scoped.

**Timestamps note.** `created_at` defaults to `now()` on insert and is set-and-forget. `updated_at` is **not** auto-maintained by Postgres — it only changes if you set it. Add one tiny shared trigger and attach it to `pools`, `matches`, (and `predictions` if you keep it):

```sql
create or replace function set_updated_at() returns trigger as $$
begin new.updated_at = now(); return new; end;
$$ language plpgsql;

create trigger trg_pools_updated   before update on pools   for each row execute function set_updated_at();
create trigger trg_matches_updated before update on matches for each row execute function set_updated_at();
```

For `matches`, `updated_at` is genuinely useful — it timestamps your manual edits (confirming players, marking finished). For `predictions`, `updated_at` is now meaningful too: a user can overwrite their pick any time before the match starts, and the trigger records when. Attach the trigger to `predictions` as well:

```sql
create trigger trg_predictions_updated before update on predictions for each row execute function set_updated_at();
```

**RLS policies (this is your auth correctness):**
- `profiles`: select all; update only own row.
- `players`, `tournaments`, `matches`: read-only to authenticated users (you write via dashboard / service role).
- `pools`:
  - SELECT to authenticated (so a `join_code` can be resolved when someone follows a link).
  - INSERT only when `owner_id = auth.uid()`.
- `pool_members`:
  - INSERT only when `user_id = auth.uid()` and the target `pool_id` exists (this is "join"). 
  - SELECT memberships for pools the user belongs to.
- `predictions`:
  - INSERT allowed only when **all**: `auth.uid() = user_id`; the user is a member of `pool_id`; the match belongs to that pool's `tournament_id`; `matches.status = 'confirmed'`; `matches.starts_at > now()`. Enforce with a `with check` that joins `pool_members` and `matches`.
  - UPDATE allowed under the **same conditions** (own row, still confirmed, `starts_at > now()`) — this is the "edit my pick until the match starts" rule. Use the **identical predicate** in both `using` (the row as it is) and `with check` (the row after edit) so a user can't move a prediction to a different match/pool or sneak an edit through after lock.
  - **Saving = upsert.** The client writes with `on conflict (pool_id, user_id, match_id) do update`, so the unique constraint turns a re-save into an edit rather than a duplicate. Upsert needs **both** the INSERT and UPDATE policies to pass.
  - SELECT (Phase 1): a user reads their own predictions.
  - SELECT (Phase 2 / leaderboard): pool members read each other's predictions **for finished matches only**, so picks stay hidden pre-match.
  - No DELETE policy → predictions can be overwritten before start, but never removed.

Set-sequence validation (§4) happens **client-side for UX** and ideally also as a **Postgres check/trigger** for integrity; the trigger is optional if the UI guarantees validity by construction. The predictability gate (confirmed + future + membership) must live in RLS regardless of the UI.

## 8. Screens

1. **Sign-in** — Supabase anonymous sign-in (one tap) or magic link. Capture `display_name` once.
2. **Pools home** — pools you own or joined. Actions: **Create pool**, **Join pool** (paste code / open link).
3. **Create pool** — pick a tournament, name the pool → generates a `join_code` and shareable link to send friends.
4. **Pool view** (the old "matches list") — the tournament's matches for this pool:
   - `confirmed` & future → tappable; badge if you've predicted. e.g. "Alcaraz 🇪🇸 vs Sinner 🇮🇹 · best of 5 · Sat 14:00".
   - `tbd` → shown, disabled, "Players TBD".
   - `finished` → shows the real scoreline; in Phase 2 also your points for it.
   - Tap a predictable match → prediction screen.
5. **Prediction screen (the polished one)** —
   - Header: both players, flags, format ("Best of 5").
   - **If a pick already exists and the match hasn't started**, the picker opens **pre-filled** with it so the user can adjust and re-save.
   - Per-set picker: Set 1 / Set 2 / … each a two-option toggle (player1 | player2). Sets appear progressively; locked once someone reaches `sets_to_win`.
   - Live derived result line.
   - Save button (disabled until a valid, complete sequence exists). On save → **upsert** to Supabase (new pick or edit of the existing one), return to pool view.
   - If `starts_at` has passed → read-only state showing the frozen prediction (or "locked, no prediction made"). No edit affordance.
6. **Leaderboard** *(Phase 2)* — standings within the pool, summed from scoring.

## 9. Scoring (Phase 2 logic, schema-ready now)

Computed per `(pool, user, match)` only for `finished` matches, comparing `predicted_sets` against `actual_sets` (same `int[]` encoding).

- **3 points** — exact whole outcome: `predicted_sets == actual_sets` (ordered, element by element). Example bo3: predicted `[1,2,1]`, actual `[1,2,1]`.
- **1 point** — correct **winner** only: `predicted_winner_side` equals the side derived from `actual_sets`, but the sequence isn't exact.
- **0 points** — wrong winner.

**Tiers are exclusive** (a perfect call scores 3, not 1+3). *Tunable:* if you'd rather they be additive (1 for the winner **plus** 3 for the exact sequence = 4 on a perfect call), that's a one-line change in the function. *Also tunable:* "whole outcome" here means the **ordered** sequence; if you want to reward the right scoreline regardless of set order (e.g. 2–1 either way), compare sorted/aggregated counts instead.

Implement as a Dart helper for the UI and/or a Postgres function over the two arrays; a **pool leaderboard** sums each member's points across the tournament's finished matches.

```
points(predicted_sets, actual_sets, best_of):
  if actual_sets is null: return null          # not finished yet
  if predicted_sets == actual_sets: return 3   # exact ordered match
  if winner(predicted_sets) == winner(actual_sets): return 1
  return 0
  # winner(seq) = side that first reaches sets_to_win(best_of)
```

## 10. Tech notes

- `supabase_flutter` for auth + DB.
- State: `flutter_riverpod` if you like it, but `setState` is sufficient at this scope — don't over-architect.
- Routing: with ~6 screens, `go_router` is now worth it — and it makes the **join link → pool** deep link clean (e.g. `/join/<code>`). Plain `Navigator` still works if you prefer.
- Join link: encode `join_code` in the URL; opening it (or pasting the code) resolves the pool via the `pools` SELECT policy, then inserts a `pool_members` row.
- `google_fonts` + a tight color theme. Spend the polish budget on the prediction picker animation/feedback, not scaffolding.
- Flag emojis: your CSV has full country names, not IOC codes, so use a `country_name → flag emoji` map (or normalize names → ISO-3166 alpha-2 → regional-indicator emoji). A small lookup covering the ~40 countries actually present in the data is enough.

## 11. Acceptance criteria (definition of done)

**Phase 1**
- [ ] I can sign in and my predictions are attributed to me.
- [ ] I can create a pool for a tournament and get a shareable join link/code.
- [ ] A friend can join my pool via that link/code and see the same matches.
- [ ] The pool view shows `confirmed`, `tbd`, and `finished` matches distinctly; only confirmed-and-future matches are tappable.
- [ ] On a best-of-5 confirmed match I can build `[1,2,1,1]`; the app shows "player1 in 4 (3–1)" and lets me save.
- [ ] The app makes it **impossible** to create an invalid sequence (extra sets after a winner is decided are blocked).
- [ ] The same works for a best-of-3 match (`sets_to_win = 2`).
- [ ] After saving, the prediction is in Supabase with the derived winner side and the correct `pool_id`.
- [ ] Re-saving a pick on the same `(pool, match)` before the match starts **updates** my existing prediction (upsert), never creates a duplicate, and bumps `updated_at`.
- [ ] I cannot predict a TBD match, and once `starts_at` is in the past I can neither submit nor **edit** a pick (all enforced by RLS, not just UI).
- [ ] The prediction screen looks clean and intentional on a real phone.

**Phase 2**
- [ ] After I fill `actual_sets` on a match and mark it `finished`, each member's points compute correctly: 3 for an exact sequence, 1 for winner-only, 0 otherwise.
- [ ] A pool leaderboard sums points per member and ranks them.
- [ ] Members can see each other's predictions only for finished matches.

## 12. Suggested timeline

**Day 1 AM:** Supabase project. Tables (incl. `tournaments`, `pools`, `pool_members`, updated `matches`/`predictions`), RLS. Import players CSV. Seed a tournament with confirmed/TBD/finished matches.
**Day 1 PM:** Flutter skeleton, Supabase auth, Pools home + create/join flow, pool view reading real matches with the three states.
**Day 2 AM:** Prediction screen — the picker, live winner derivation, validation-by-construction, predictability gate.
**Day 2 PM:** Save + lock logic, RLS verification (try to predict a TBD/started match and confirm it's rejected), visual polish, test on device.
**Day 3 (Phase 2):** Scoring function + leaderboard once a couple of matches are marked finished.

---

## Appendix A — Scoring rationale & variants

The 1/3 model keeps the game readable: calling the winner is worth something, nailing the exact set sequence is worth a lot. Because `predicted_sets` and `actual_sets` are both `int[]` in the same side-encoding, scoring is a pure function of the two arrays plus `best_of`.

Variants to tune with your friends (*quinielas* live or die by whether scoring feels fair):
- **Additive** instead of exclusive: 1 (winner) + 3 (exact) = 4 on a perfect call.
- **Scoreline tier** between the two: award a middle value for the right number of sets (e.g. 2–1) even if the order differs.
- **Per-set credit:** +1 for each set whose winner you placed correctly by position, up to sets actually played — the finer-grained model from the original draft.

## Appendix B — Leaderboard (Phase 2)

The `predictions` SELECT policy lets pool members read each other's predictions **for finished matches only** (picks stay hidden pre-match). Sum `points(...)` per user over the tournament's finished matches → standings, scoped to the pool. A "pool" already is the group, so no extra grouping entity is needed — the `join_code` is the invite.

## Appendix C — Data source

Players/rankings: Jeff Sackmann, *Tennis ATP* — github.com/JeffSackmann/tennis_atp — CC BY-NC-SA 4.0 (attribution required, non-commercial). WTA equivalent: `tennis_wta`.
