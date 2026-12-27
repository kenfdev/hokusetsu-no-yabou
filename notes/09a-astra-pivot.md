# Hokusetsu no Yabou — Kill the platformer

I'd throw away the combat, jumping, enemy AI, health system, and most of the level design. Keep the world. A sunset over Minoh, a desperate tempura vendor, and a gang of thieving monkeys are a fantastic identity for a game.

I looked at the current Lua source, the original direction notes, and both previous design consultations. The original direction notes contain something important that the subsequent design work seems to have lost.

**The owner wants to experience getting better.** The game should make that improvement visible, immediate, and addictive.

I'd explore three fundamentally different ways to produce that feeling.

| | Concept | Primary skill | The near-miss feeling |
|---|---|---|---|
| 1 | **Minoh Downhill** | Precision driving | “I could have taken that corner faster.” |
| 2 | **Monkey Business** | Timing and nerve | “I pulled it away ONE frame too late.” |
| 3 | **The Last Delivery** | Planning and optimization | “I'm exactly one move short.” |

# 1. MINOH DOWNHILL
### 箕面爆走便 — The downhill delivery time attack

**Pitch:** Ride a runaway food cart down the mountains of northern Osaka, threading impossibly tight corners while racing your own personal best.

### The screen

A top-down, vertically scrolling woodblock landscape. The road snakes through maple trees, stone lanterns, bridges and waterfalls.

```text
┌────────────────────────┐
│  18.42      PB -0.28   │
│ 🍁🍁   ╱       ╱  🍁🍁 │
│ 🍁    ╱       ╱    🍁  │
│      │   ·   │        │
│   ⛩  │  ·    │  ⛩     │
│       ╲ ·     ╲       │
│        ╲ ·     ╲      │
│   🍁    │░░│    │  🍁  │
│         │ 🚚    │      │
│         │       │      │
│ SPEED ████████░░  84   │
└────────────────────────┘
```

The dotted line is your previous best run.

### Controls

| Input | Action |
|---|---|
| ← → | Steer |
| ○ | Brake |
| × | Tuck in and accelerate, reducing steering authority |

The cart accelerates downhill automatically. Steering has momentum. Braking restores cornering ability.

No weapons. No jumping. No enemies to clear.

### Every 10 seconds

- Spot an approaching hairpin.
- Decide how late you dare brake.
- Cut inside a stone lantern.
- Straighten the cart and accelerate out.
- See your ghost disappear behind you.
- Immediately face a narrow bridge.

The road ahead is always visible far enough to make a decision. Every obstacle occupies a fixed position.

**The fundamental decision is how much speed to sacrifice for control.**

A timid player can finish. A skilled player is constantly choosing to put themselves in danger.

### Where the addiction comes from

Imagine this sequence.

> You finish in 42.18 seconds.  
> The gold rank requires 42.00.  
> You remember clipping the outside of the final bend.  
> You know exactly where those 0.18 seconds are.

You press restart before the results animation finishes.

The ghost is critical. It turns an abstract record into a rival you can visibly beat, lose to, and overtake again during the same run.

### Run structure

- **30–60 seconds per course.**
- Light contact scrubs speed.
- Leaving the road crashes the cart and spills the tempura.
- Instant restart, or daruma checkpoint practice.
- Full-route records require an uninterrupted run.

| Course | Distinct challenge |
|---|---|
| Minoh | Mountain hairpins, waterfall bridges |
| Ikeda | Long sweeping hillside turns |
| Toyonaka | Narrow streets and alternating chicanes |
| Suita | High-speed park circuit around the Tower of the Sun |

The Tower gradually comes into view on the final approach.

### Measurement

- Personal best time
- Live split against personal best
- Best individual sectors
- Theoretical best from combined sectors
- Medal thresholds and rank titles

That theoretical best is especially powerful for this owner. It provides evidence that he already possesses the skill required to beat his record.

### What survives

- Sunset palette and environmental artwork
- Food, monkeys, crows, daruma and landmarks as roadside scenery
- Particle effects and results presentation
- Geographic progression

The vendor needs a new cart sprite. The road renderer and physics are new.

**Rewrite cost: High — approximately 85–95% of gameplay code.** A modest physics prototype is relatively cheap. Getting the road readability, steering feel and ghost recording right is the substantial work.

**Biggest risk:** Digital steering on a small handheld could feel slippery or arbitrary. The handling must be enjoyable on an empty road before developing any courses.

---

# 2. MONKEY BUSINESS
### 箕面天ぷら防衛戦 — The game of chicken

**Pitch:** Run a tempura stall surrounded by hungry monkeys, daring them to reach for your food before snatching the tray away at the last possible instant.

This is the most distinctive concept. Everything happens on one beautifully illustrated screen.

### The screen

```text
┌────────────────────────┐
│  02480    ×6    32s    │
│                        │
│       WATERFALL        │
│    🐒          🐒      │
│      ╲        ╱        │
│       ╲      ╱         │
│ 🐒 ──  🍁🍁🍁🍁  ── 🐒 │
│      ┌────────┐        │
│      │ VENDOR │        │
│      └────────┘        │
│     MINOH TEMPURA      │
└────────────────────────┘
```

There is one tray. Monkeys attack from four directions.

### Controls

| Input | Action |
|---|---|
| D-pad | Pull the tray in that direction |
| ○ | Cover the tray completely |
| × | Serve the accumulated order |

A monkey reaching from the left requires pulling right. A monkey reaching from above requires pulling down.

The tray returns to the center when released.

### The twist

**The tempura earns money only while exposed in the center.**

Customers gather. The order value climbs. Monkeys approach.

You can cover the tray whenever you want, but covering interrupts the order multiplier. Directional dodges preserve it. A last-moment directional dodge increases it.

Serving turns the current order into permanent points and resets its multiplier. A theft loses the entire unserved order.

Now every attack creates three legitimate choices.

- Bank the money.
- Play safe and cover.
- Keep the order alive and risk a perfect dodge.

### Every 10 seconds

A monkey raises its hand.

You wait.

Its arm extends. You pull the tray away just before contact.

**PERFECT! ×3**

A second monkey is already winding up. You return to center, let the order grow, then dodge again.

**PERFECT! ×4**

You have ¥1,800 sitting on the tray. The next attack is a rapid double.

Do you serve?

That is the game.

### Fairness rules

- Every attack has a visible anticipation pose, extension and recovery.
- Every monkey uses a consistent timing language.
- Attack sequences are authored and identical on every attempt.
- Simultaneous attacks always have a valid escape.
- The first prototype has no feints.
- On a theft, the game briefly freezes at the contact position.

The player should be able to explain every loss.

### Run structure

- **45-second shifts.**
- Three thefts end the shift.
- A visible sequence of increasingly difficult attack patterns.
- An order left unserved at closing time is lost.
- Instant restart.

Each geographical stage becomes a different stall with its own fixed attack choreography.

| Stage | Challenge |
|---|---|
| Minoh | Basic monkey reaches and double attacks |
| Ikeda | Alternating fast and slow reaches |
| Toyonaka | Crows swooping along clearly marked lanes |
| Suita | Festival rush combining every pattern |

### Measurement

- Revenue
- Longest perfect streak
- Perfect dodge percentage
- Largest single order banked
- Money lost to theft
- Personal best comparison

A results screen might read:

```text
   MINOH EVENING SHIFT

   SALES       ¥18,400
   BEST        ¥18,650

   PERFECT       26/30
   BEST ORDER   ¥4,800
   STOLEN       ¥3,200

   NEXT RANK      ¥600
          SHORT
```

That last stolen order is going to haunt him.

### What survives

- Existing vendor, monkey, crow and food sprites
- Almost the entire visual identity
- Detailed waterfall background
- Popups, particles, feedback and rank titles
- The distinctive Minoh setting

New artwork primarily consists of expressive anticipation poses and reaching arms.

**Rewrite cost: Medium — approximately 75–85% of gameplay code, but probably the smallest finished codebase of the three.** No scrolling collision engine, platform physics, projectile system or large world map.

**Biggest risk:** It could devolve into a repetitive reaction test. The exposed-tray economy and decision to bank must generate genuine temptation. If covering constantly is optimal, the design has failed.

---

# 3. THE LAST DELIVERY
### 北摂最後の一枚 — A deterministic heist puzzle

**Pitch:** Navigate a tiny network of Osaka streets with one precious piece of tempura while every monkey advances exactly one step whenever you move.

Think of a miniature turn-based pursuit puzzle. The whole situation fits on one screen.

### The screen

```text
┌────────────────────────┐
│ MOVES  09/14    PB 13  │
│                        │
│  ⛩───●───●   ●───🚩  │
│  │   │   │   │   │    │
│  ●   🐒──●───●   ●    │
│  │       │       │    │
│  ●───●───●───🐒──●    │
│      │       │        │
│  ●───●───🍁──●───●    │
│  │       │       │    │
│  ●───●───●───●───●    │
│                        │
│  ○ WAIT     × UNDO     │
└────────────────────────┘
```

### Controls

| Input | Action |
|---|---|
| D-pad | Move one intersection |
| ○ | Wait one turn |
| × | Undo one turn |

No real-time pressure. The world moves when you move.

### The central mechanic

Monkeys chase according to simple, visible rules.

- A red monkey moves horizontally toward you first, then vertically if blocked or aligned.
- A blue monkey prioritizes vertical movement.
- A crow patrols a fixed route.
- A daruma tile makes pursuing monkeys wait one turn when first visited.

Monkeys cannot pass through walls. Entering an occupied intersection or crossing a monkey head-on loses the delivery.

Before committing a move, the player can inspect the predicted enemy destinations using a brief directional hold and release to confirm.

### Every 10 seconds

You need to cross a bridge. A monkey is guarding it.

Moving directly toward the bridge gets you caught.

You take two steps away from your destination, drawing the monkey down a side street. You slip around a building and cross behind it.

Then you realize the second monkey is going to intercept you one intersection before the shrine.

Undo three turns.

Try the other alley.

### Where the addiction comes from

The near miss is spatial and intellectual.

> “I reached the exit in 15 moves. The master solution is 14. Where did I waste that step?”

Or:

> “If I hadn't activated that daruma so early, the monkey would be one square farther away.”

Nothing is hidden. The player owns every consequence.

### Run structure

- **20–90 seconds per puzzle** once the rules are familiar.
- Each puzzle has a fixed move budget.
- Capture or exhausting the budget fails the delivery.
- Unlimited undo during practice.
- Clean solutions receive separate records.
- Four districts, approximately five carefully designed puzzles each.

The final Suita puzzle is arranged around the silhouette of the Tower of the Sun, with three routes corresponding to its arms and central body.

### Measurement

- Fewest moves
- Difference from the verified optimal solution
- Fewest undos
- First clean completion
- Full-district speedrun

I would build a small offline solver during development to verify that every puzzle is solvable and establish genuine optimal move counts. The solver doesn't need to live inside the cartridge.

### What survives

- Nearly all character sprites and food icons
- Palette and miniature environmental tiles
- Daruma imagery
- Geography, rank titles and results framework

The side-view backgrounds would need substantial adaptation.

**Rewrite cost: Medium for the engine, high for content design.** Approximately 85–95% of the gameplay code changes. Creating genuinely excellent puzzles is the expensive part.

**Biggest risk:** It may satisfy the owner's optimization instinct while losing the physical excitement he wanted from a handheld action game.

---

# Verdict — Prototype MONKEY BUSINESS first

My ranking:

| Criterion | Downhill | Monkey Business | Last Delivery |
|---|:---:|:---:|:---:|
| Near-miss intensity | 5/5 | **5/5** | 4/5 |
| Measurable improvement | **5/5** | 5/5 | 5/5 |
| Deterministic fairness | 4/5 | 5/5 | **5/5** |
| Handheld suitability | 4/5 | **5/5** | 4/5 |
| Distinctive identity | 4/5 | **5/5** | 4/5 |
| Existing art reuse | 3/5 | **5/5** | 3/5 |
| Cheap to test | 3/5 | **5/5** | 4/5 |

These are design judgments, not playtest results.

I think **Downhill** has the strongest potential for long-term mastery. But **Monkey Business** is the game I'd bet the next development session on.

It makes the vendor's profession, the food, the monkeys and the location inseparable from the gameplay. You could describe it to someone in ten seconds, and they'd understand why it's set in Minoh.

It also gives the player responsibility for creating their own near misses. Every additional fraction of a second they leave the tray exposed is a voluntary gamble.

## The smallest possible prototype

**One screen. Two monkeys. One tray. Twenty seconds.**

Strip everything else away.

### Prototype specification

- One monkey on the left, one on the right.
- The existing vendor at the bottom.
- A tray of tempura in the middle.
- Left and right move the tray between three discrete positions.
- ○ banks the current order.
- No cover button yet.
- No stages, story, upgrades, lives or title screen.
- Fixed sequence of 12 attacks.
- Immediate restart with × after failure or completion.

### Initial tuning at 60 FPS

| Parameter | Starting value |
|---|---:|
| Monkey wind-up | 36 frames / 600 ms |
| Fast wind-up | 24 frames / 400 ms |
| Tray travel | 4 frames / 67 ms |
| Perfect dodge window | Last 9 frames before impact, with enough time to clear |
| Exposed income | ¥100 per second × multiplier |
| Perfect dodge | +1 multiplier |
| Early successful dodge | Retain current multiplier |
| Banking | 12-frame commitment, reset multiplier |
| Theft | Lose unbanked order and end attempt |
| Restart delay | Under 0.3 seconds |

These are deliberately untested starting values. I'd tune them by feel.

A successful last-second dodge needs disproportionate audiovisual satisfaction. A sharp sound, a tiny freeze, the monkey's hand closing on empty air, and a large multiplier popping out of the tray.

The failure animation needs to be equally expressive. The monkey sits there happily eating your tempura while your lost revenue appears above its head.

### Do not spend time polishing it

Give the owner the prototype without explaining the intended psychology. Let him play for five minutes.

Watch for three behaviors:

1. **He voluntarily restarts immediately** after getting caught.
2. **He deliberately waits longer** before dodging, despite already knowing how to survive.
3. **He starts forming personal strategies** about when to bank an order.

The second behavior is the most important. It demonstrates that the game has made danger desirable.

### The exact question the prototype must answer

> **When the player already knows how to avoid a monkey's hand, does he voluntarily risk getting caught because pulling the tray away at the last possible instant feels that good?**

If yes, build the game.

If he simply moves early, banks mechanically, and loses interest after three attempts, kill the concept and prototype Downhill.

Do not spend another week adding mechanics to rescue an uninteresting core.

---

# Anti-pitch — A roguelite survivor game

The obvious fashionable pivot would be a top-down arena full of monkeys, automatic tempura attacks, experience pickups, randomized weapon upgrades and escalating enemy waves.

I would reject it for this owner.

- Random upgrade quality muddies comparisons between attempts.
- Early waves become compulsory repetition before the interesting challenge.
- Death in a crowded 128×128 screen can be difficult to attribute to a specific mistake.
- Permanent upgrades make it harder to distinguish player improvement from character improvement.
- A ten-minute run creates a substantial cost for retrying one difficult encounter.

It would also be dangerously easy to mistake increasing numbers and spectacular effects for an enjoyable core interaction.

---

**My strongest recommendation:** Preserve the current cartridge as an art and asset library. Start a separate experimental cartridge called `minoh_tray.p8`. Give the new game twenty seconds to earn another twenty seconds of the owner's time.

Everything else can wait.

*Basis: I inspected the [current Lua implementation](workspace/pico8-first-game/carts/hokusetsu_v1.lua), [original direction notes](workspace/pico8-first-game/notes/01-direction.md), [stage plan](workspace/pico8-first-game/notes/03-stages-hokusetsu.md), and existing design consultations. These are independent design proposals. I haven't commissioned a fresh external model review, implemented the prototypes, or measured their cartridge sizes.*