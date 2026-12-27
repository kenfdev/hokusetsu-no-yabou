I did this myself and didn't consult Codex or Claude Code (your standing rule for hard design calls), so treat it as a single-designer opinion. My read of the problem is that the old formula has a slow feedback loop. You walk for 20 seconds, die, and walk the same 20 seconds again. A near miss only works as a hook when the retry takes under a second and the result is measurable. All three pivots are built around that.

---

## 3 PIVOT CONCEPTS

### 1. "Saru no Ato" (猿の跡, *Trail of the Monkey*): ghost time-attack micro-courses
**Pitch:** The vendor sprints down the Minoh trail in 15–25 second one-screen rooms. Your best run replays as a monkey ghost that always seems one step ahead of you.

- **Core loop (every 10 seconds):** Jump and dash through a fixed room. It has gaps, a crow on a deterministic patrol line, and a waterfall ledge that drifts on a loop. There is no combat. One death costs about 0.4 seconds, because you respawn at the room start. The tempura on your back is the clock, and "cooling" is the timer.
- **Where the near miss comes from:**
  - The monkey ghost is visible on screen, so you see exactly where you lost time.
  - A par-time bar shows "+0.07s" at the finish.
  - Crow hitboxes are generous but readable, so you can clip past one by a pixel.
  - Every clear is a near miss against something: the ghost, par, or the previous record.
- **Session/run:**
  - A trail is 8 rooms, 2–4 minutes if you clear them cleanly.
  - There is no lives system. The fail state is only a slow time.
  - Each room ends at a daruma. Clearing it paints one eye. Beating par paints the second eye.
  - A full trail gives a total time and a rank title.
  - A session is mostly one room attempted 10–30 times.
- **Why it fits the owner:**
  - Near miss: the ghost is a near miss you can see.
  - Measurable improvement: milliseconds, ghost, and par, with no padding.
  - Fairness: everything is fixed and learnable, and every death is attributable to a specific mistake.
  - Randomness: none.
  - Busywork: none, because the retry cost is under a second.
- **What survives:**
  - Almost all the art, with a monkey-ghost palette swap.
  - The tuned movement (coyote time, buffers, ground probe), which is finally the star of the game instead of a supporting feature.
  - Daruma checkpoints (now the eye mechanic), stats and ranks, and stage geography.
  - **Rewrite cost:** low–medium. Roughly 4–6KB of new code (room loader, ghost record/playback, timer, instant respawn) and a small number of new rooms. The map pipeline is reused.

### 2. "Saru Kassen" (猿合戦, *Monkey Duels*): Punch-Out-style pattern boss duels
**Pitch:** Each stage is one tense counter-duel at your stall against a famous tempura-thieving monkey with a scripted move set.

- **Core loop:** A single fixed screen. The monkey telegraphs a move: a swipe left, a lunge, or a leap over the counter. You answer with the matching deflect (B) or a counter-throw (A). Counter-throws are only available after a clean deflect. The d-pad shifts you between 2–3 counter positions.
- **Where the near miss comes from:** A "graze" is a deflect in the last 3 frames. It is explicitly rewarded and shown with a freeze-frame and a "危機一髪" flash, so the near miss is a feature you chase. You also win or lose by one hit on the final move of the phase.
- **Session/run:**
  - Each duel is 45–90 seconds in 3 scripted phases.
  - Each town has 3–4 duels and then a boss. The finale is the Tower of the Sun.
  - You die after 2 hits. A retry restarts the current phase.
  - Stats per duel: hits taken, grazes, and time.
- **Why it fits the owner:** The patterns are fully deterministic and every move is telegraphed, so there are no unfair deaths. Learning a pattern is the measurable improvement, and grazes give the near-miss feeling in every 10-second window.
- **What survives:**
  - The monkey, crow, and tempura art.
  - The 2-hit system.
  - Checkpoints and the stats/rank framework.
  - **Rewrite cost:** medium–high. Each monkey needs about 8–10 animation poses, which is a real art cost on top of ~6KB of new state-machine code. The pattern scripting is the main engineering work.

### 3. "Agetate Rush" (揚げたてラッシュ, *Fresh-Fried Rush*): the stall as a rhythm service
**Pitch:** You work a three-fryer tempura stall during a 90-second sunset rush. You pull each item at its golden moment while monkeys try to steal from the counter.

- **Core loop:**
  - Three fryers each have a visible ring that fills as the tempura cooks.
  - Press A in the golden window to serve. Too early gives a weak score, and too late burns it.
  - Meanwhile a monkey approaches along a lane with a one-beat telegraph. You shoo it with B at the right moment.
- **Where the near miss comes from:** Pulling a tempura with 2 frames of golden left. Shooing a monkey as its paw reaches the counter. Finishing the day 5 yen short of the quota.
- **Session/run:** Each "day" is 90 seconds and fully scripted, so every attempt sees the same customers and monkeys. You fail the day if you miss the yen quota. A town is 5 days, and a retry restarts the day instantly.
- **Why it fits the owner:** It's the best fit for the fiction (he *is* a vendor). Scores are exact: yen, perfect-golden %, and shoo count. There's no randomness.
- **What survives:** The tempura, monkey, and daruma art, plus stats, ranks, and geography.
- **Rewrite cost:** high. Almost everything is new: the fryer UI, order scripting, and ring feedback. The biggest risk is that it drifts into management and busywork, which he hates.

---

## VERDICT

**Winner: #1, "Saru no Ato" (ghost time-attack).**

It's the only concept that reuses the movement work you already tuned, and it has the shortest retry loop. It also puts the owner's stated engine, "I almost had it", in the most direct form. #2 is more novel but costs a lot of art before you can tell if it's fun. #3 has the most theme but the most risk of busywork.

**Smallest prototype:** One room (a 128x128 screen) that takes about 20 seconds. It needs:
- 3 hazards: a gap, one crow on a fixed patrol line, and one looping waterfall ledge.
- A timer.
- Instant respawn at the room start.
- Best-run ghost recording and playback, drawn as the monkey.
- A par-time display with the delta against par on every finish.
- A daruma at the end.

You can build it in an afternoon using the current movement code and sprites.

**The exact question the prototype must answer:**
> After missing par by under 0.5 seconds, does the owner voluntarily retry the same room at least 10 times in a row without prompting, and does he describe his deaths as *his own mistakes* rather than *the game's*?

Kill criteria:
- If he stops before attempt 5, the loop isn't the problem and #2 is the next prototype.
- If he retries many times but calls the deaths unfair, fix the hazard telegraphing and don't change the loop.

---

## ANTI-PITCH

I would **not** make a roguelite with random upgrades, which is the popular direction: procedural runs, random power-ups, and synergy builds. This owner hates randomness deciding outcomes. A run lost to a bad draw is the opposite of "I almost had it", and it also makes his time and rank stats meaningless. It also invites the padding he hates, where you grind unlocks to reach the fun part. His engine is a fair, repeatable challenge he can measure himself against, and roguelite randomness removes both properties.
