# Hokusetsu no Yabou — Design consultation

**My recommendation is to make throwing at the last possible moment the most satisfying thing in the game.** Give the player a reason to let a monkey get dangerously close, even when they could safely kill it from a distance.

I inspected the actual [hokusetsu_v1.lua](workspace/pico8-first-game/carts/hokusetsu_v1.lua) and its matching `.p8` cartridge. The recommendations below are tailored to the existing implementation.

Two findings matter immediately.

- Both weapons currently kill every enemy in one hit. Takoyaki has a 9-frame cooldown versus tempura's 20, so its supposed weakness barely exists.
- Ground detection is inconsistent. The current collision resolution can leave enough space beneath the player for the next frame to register as airborne. That can swallow jump and direction inputs.

The second issue may explain a significant portion of the owner's movement complaint.

---

# A. THE TWIST

## 🥇 1. 出来たて！ — Fresh Out of the Fryer

**The mechanic**

A projectile that hits during its first **4 frames** is still piping hot. It kills the enemy, flashes yellow, and continues horizontally through subsequent enemies at 3.5 px/frame for another 14 frames.

A normal throw behaves exactly as it does today.

```text
NORMAL THROW

  🧑  → → →  🐒     🐒     🐒
             💥     🐒     🐒


FRESH THROW

  🧑 🐒     🐒     🐒
     💥━━━━━💥━━━━━💥
          ATSU! ×3
```

**Why it creates one more try**

The player sees three monkeys approaching. They can safely eliminate them individually, or wait until the first is almost touching them and wipe out the entire group with one throw.

They die.

*"I threw two frames too late. I can absolutely do that."*

That's the emotional response I want.

**How it deepens mastery**

- Early throws remain safe and reliable.
- Late throws become spectacular and efficient.
- Jumping into a group becomes a calculated offensive maneuver.
- Enemy alignment matters alongside enemy timing.
- The existing throw count and clear-time scoring immediately reward mastery.

Allow piercing throws to hit multiple enemies, but increment `hitshots` only once per projectile to preserve the existing accuracy calculation.

**Weapon differentiation**

| Property | Momiji tempura | Takoyaki |
|---|---:|---:|
| Fresh window | 5f | 3f |
| Piercing duration | 16f | 8f |
| Piercing distance | 56px | 28px |
| Normal cooldown | 20f | 9f |
| Role | Crowd destruction | Rapid precision |

This gives the starter weapon a genuine reason to exist after the player discovers takoyaki.

**Theme fit**

A vendor defeating monkeys with dangerously fresh, scorching-hot food is an Osaka-specific visual joke that also makes mechanical sense. Use the existing popup system for `ATSU!`.

**Implementation cost — approximately 14–20 lines, 300–450 minified source bytes.**

Add a `hot` field to shots, branch inside the existing enemy collision, disable gravity during piercing, and recolor the projectile using `pal()`.

No new enemy AI, buttons, sprites, or map systems.

---

## 🥈 2. おかわり！ — Seconds, Please!

**The mechanic**

Every enemy killed launches a small golden food token upward with initial velocity `(1.0,-2.8)` in the direction of the throw and gravity `0.24`. Catch it before it falls to the ground to immediately reset the throwing cooldown and increment a consecutive-catch chain.

Missing a token resets the chain without inflicting damage.

**Why it creates one more try**

You catch four consecutive tokens, then watch the fifth fall two pixels behind your committed jump.

The next run has a concrete personal objective. Catch all five.

**How it deepens mastery**

The player must calculate where they will be **after** killing an enemy.

- Kill from too far away and the token lands before you arrive.
- Kill too late and the token flies behind your jump.
- Kill at the right position and catch it while maintaining full speed.

The optimal route becomes a sequence of throws and catches choreographed across the stage.

**Theme fit**

The monkeys are carrying stolen food. The vendor is recovering merchandise while fighting through the mountain, and consecutive recoveries earn a merchant-themed rank.

**Implementation cost — approximately 24–34 lines, 500–750 minified source bytes.**

Reuse the existing particle loop, item collision logic and food sprites. Add two counters for current and best chain.

**Weakness:** It introduces another moving object demanding visual attention in an already dangerous game. It also risks turning the game into collectible chasing.

---

## 🥉 3. 横取り — Let Them Fight Over It

**The mechanic**

A tempura projectile that hits the ground remains edible for **60 frames**. Walking monkeys within 40px pursue the food instead of the player, then spend 24 frames eating when they reach it.

Takoyaki retains its existing straight-shot behavior.

**Why it creates one more try**

The player discovers they can deliberately miss, gather three monkeys around one piece of food, and jump over the entire group.

Then they attempt to do it without slowing down.

**How it deepens mastery**

The tempura arc becomes a positioning tool. The player learns which takeoff positions and throwing heights deposit bait in exactly the right place.

A missed throw can become a planned maneuver.

**Theme fit**

This is arguably the strongest narrative joke of the three. The monkeys are hungry, the hero sells food, and the player weaponizes their appetite.

**Implementation cost — approximately 20–28 lines, 400–600 minified source bytes.**

Maintain one active bait location, replace the walking monkey's horizontal target when applicable, and reuse the existing food sprite and timer fields.

**Weakness:** Manipulating enemy positions complicates the fixed-pattern identity and may generate dominant strategies that trivialize encounters.

---

## Winner — 出来たて！

Fresh Out of the Fryer produces its tension **before the kill**, when the player is in immediate danger, while Seconds, Please produces its tension after the kill. It rewards the exact behavior this owner enjoys, deliberately approaching the boundary between success and death. It also has the lowest implementation cost and gives both existing weapons distinct identities.

### How I would introduce it in Stage 1

Make three small changes to the existing enemy placements.

| Location | Encounter | Intended discovery |
|---|---|---|
| Tiles 15–22 | Isolated monkeys | Accidental first `ATSU!` |
| Tiles 45–48 | Two aligned walking monkeys | First double kill |
| Tiles 66, 68, 70 | Existing three-monkey formation | Deliberate triple kill |

For the second encounter, move the existing tile-52 walking monkey to tile 48, subject to checking the terrain there.

The existing triple formation is particularly valuable because it comes after the takoyaki pickup at tile 62. Give the player an opportunity to regret abandoning tempura.

Add a small end-screen statistic:

```text
TIME          0:38
DEATHS           3
THROWS          21
ACCURACY       81%
BEST SERVE      x3
```

**The secondary objective is clearing Stage 1 with a triple serve and zero deaths.** No additional stage content required.

---

# B. MOVEMENT FEEL

## First, fix the actual input problem

In the current `_update60()` implementation, the player is considered grounded only when downward movement collides with terrain.

The collision solver resolves in 0.5px increments, while gravity is 0.35px/frame². Consequently, a stationary player can briefly lose their grounded state.

During those frames:

- Jump presses can be discarded.
- Turning can be delayed.
- Walking can continue after releasing the direction.
- The sprite can briefly enter its airborne animation.

**Fix this before tuning physics.** Otherwise you're tuning around a potentially intermittent input bug.

After vertical collision resolution, establish ground contact with a separate foot probe:

```lua
p.ground=p.vy>=0 and box_hit(p.x,p.y+0.5)
if p.ground then p.vy=0 end
```

Keep the probe conditional on downward or stationary movement so it cannot cancel takeoff.

## Recommended movement specification

All values are for 60fps.

| Parameter | Current | Recommended |
|---|---:|---:|
| Maximum running speed | 1.5px/f | **1.5px/f** |
| Ground acceleration | Instant | **0.75px/f²** |
| Time to full speed | 1f | **2f** |
| Release braking | Instant | **1f** |
| Reverse direction | Instant when grounded | **1f** |
| Coyote time | 0f | **4f** |
| Jump input buffer | 0f | **5f** |
| Throw input buffer | 0f | **3f** |
| Jump launch velocity | −5.4 | **−5.55** |
| Rising gravity | 0.35 | **0.37** |
| Apex gravity | 0.35 | **0.22** |
| Falling gravity | 0.35 | **0.43** |
| Terminal velocity | 4.5 | **4.5** |
| Landing recovery | 0f nominal | **0f guaranteed** |
| Air steering | None | **None** |
| Airborne facing changes | None | **None** |

### 1. Ground movement

Use a two-frame acceleration from rest.

```text
Frame           1      2      3      4
Velocity       0.75   1.50   1.50   1.50
```

Release stops immediately. Reversing direction immediately produces full movement in the opposite direction.

Crucially, **a directional jump always launches at full speed**, even if the player presses the direction and jump simultaneously from a standstill.

```lua
p.lockvx=move*1.5
```

Never inherit a partially accelerated velocity for a committed jump.

This retains exactly three jump trajectories:

```text
       LEFT           NEUTRAL           RIGHT

         ╭──╮            ╭╮            ╭──╮
       ╭─╯  ╰╮           ││           ╭╯  ╰─╮
     ╭─╯     │           ││           │     ╰─╮
─────●───────┴───────────●┴───────────●───────┴──
```

The player should never accidentally produce a half-distance jump.

### 2. Coyote time — 4 frames

For four frames after walking off a ledge, allow a jump.

At full speed, that's at most **6px of horizontal forgiveness**.

Rules:

- Preserve the horizontal direction established when leaving the ledge.
- Consume the grace period immediately upon jumping.
- Clear it when taking damage.
- Never activate it following an intentional jump.

This rescues an attempted edge jump without permitting midair reversals.

### 3. Jump buffering — 5 frames

Remember a fresh jump press for five frames.

```lua
if btn(4) and not held then jb=5 end
held=btn(4)
```

Consume it upon the first eligible grounded update or during coyote time.

Use a rising-edge check so holding the button doesn't produce automatic repeated jumping.

The important case:

```text
Frame              -3   -2   -1    0   +1
Jump pressed        X
Feet touch ground                  X
Next takeoff                           X
```

This is especially important for a game with consecutive committed jumps. A player who knows the route should be able to execute it rhythmically.

### 4. Gravity — preserve the existing geometry

The current jump is already a reasonable size. Avoid changing the stage's jump requirements unnecessarily.

Use:

```lua
local g=abs(p.vy)<0.6 and 0.22
 or p.vy<0 and 0.37 or 0.43
p.vy=min(4.5,p.vy+g)
```

Launch with `p.vy=-5.55`.

I numerically simulated both trajectories using the existing gravity-before-position update order.

| Measurement | Current | Proposed |
|---|---:|---:|
| Peak height | 39px | 39px |
| Peak frame | 15 | 15 |
| Same-height return | 31f | 31f |
| Full-speed horizontal travel | 46.5px | 46.5px |

The revised trajectory gives a slightly more pronounced apex and more decisive descent while preserving the existing jump envelope.

These are free-flight calculations. Terrain collision and actual controller feel still need cartridge playtesting.

### 5. Landing — immediate control

On the first grounded frame:

- Allow turning.
- Allow throwing.
- Allow a buffered jump.
- Clear airborne horizontal commitment.
- Apply zero mandatory recovery frames.

For visual weight, offset the character sprite downward by **1px for two frames** on landing. Cancel that offset immediately if another jump begins.

The hitbox never changes.

### 6. Throw responsiveness

The current game discards throw presses during cooldown. That's especially frustrating when the cooldown differs by weapon.

Add a **3-frame input buffer** to the existing cooldown.

| Weapon | Cooldown | Accepted early press |
|---|---:|---:|
| Tempura | 20f | Last 3f |
| Takoyaki | 9f | Last 3f |

Keep projectile spawning on the first eligible frame. No windup delay.

This matters even more with the proposed Fresh mechanic. The player must trust that a throw will happen when expected.

### 7. Animation synchronization

The game already has sufficient character sprites for a better movement impression.

| State | Animation rule |
|---|---|
| Idle | Existing neutral sprite |
| Walk | Advance every 5px of actual displacement |
| Takeoff | Airborne sprite immediately |
| Rise | Existing airborne sprite |
| Apex | Same sprite, 1px upward visual offset |
| Descent | Existing alternate walking pose, if visually suitable |
| Landing | 1px squash for 2f |
| Throw | Throwing pose for 5f, currently 8f |

Measure walking animation from actual displacement, so pushing against walls doesn't animate running feet.

The current eight-frame throwing pose occupies almost the entire nine-frame takoyaki cooldown. Reducing it to five frames should make rapid throwing feel less visually frozen.

---

## Where I draw the line on commitment

| Feature | Decision |
|---|---|
| Coyote time | Yes |
| Jump buffering | Yes |
| Throw buffering | Yes |
| Instant grounded reversal | Yes |
| Variable jump height | **No** |
| Air braking | **No** |
| Midair reversal | **No** |
| Midair facing change | **No** |
| Automatic ledge correction | **No** |
| Homing projectiles | **No** |

The design principle is simple.

**Be generous about when the player makes a decision. Be strict about what happens once they've made it.**

That's the distinction between demanding controls and awkward controls.

---

# C. ONE SMALL THING — Death impact freeze

When the player takes the fatal hit, freeze the world for **6 frames (100ms)** and flash the player's silhouette white before the existing death explosion.

```text
Frame 0      Fatal collision
Frames 1–6   Frozen white silhouette at impact
Frame 7      Existing particle explosion begins moving
Frame 46     Existing retry screen
```

The current implementation immediately hides the player during `dying`. That removes the single most informative image in the entire attempt.

The player should see exactly where they were when they died.

### Implementation

Using the existing `deathfx` timer, which starts at 46, insert the following immediately after decrementing it in the dying update:

```lua
if deathfx>=40 then return end
```

Then add this after the existing player drawing block, before the camera resets:

```lua
if state=="dying" and deathfx>=40 then
 for i=1,15 do pal(i,7) end
 spr(6,p.x,p.y,2,2,p.face<0)
 pal()
end
```

**Cost — 6 additional code lines.** No new timer, sprite, particle type, or additional retry delay.

The existing particle updates resume automatically. The naked vendor's white silhouette against the sunset should produce a particularly striking death image.

---

# Implementation priority

With approximately 600 bytes of reported headroom, I would implement in this order:

| Priority | Change | Estimated net source bytes |
|---|---|---:|
| 1 | Reliable ground detection | 40–80 |
| 2 | Jump buffer and coyote time | 130–200 |
| 3 | Fresh throw mechanic | 300–450 |
| 4 | Death impact freeze | 100–150 |
| 5 | Gravity and animation adjustments | 40–100 |
| 6 | Throw buffer and acceleration | 100–180 |

These are source-size estimates, not measured PICO-8 compressed cartridge sizes. The entire package will probably require reclaiming some space. The current source has duplicated particle-update logic and an empty conditional after vertical physics that are worth removing first.

I would defer acceleration before sacrificing the jump buffer. The existing instantaneous acceleration is already responsive when ground detection works.

**The first playable build should contain reliable grounding, jump forgiveness, and Fresh throws.** Test the existing stage with those three changes before adding any more content.

The success criterion is that the owner reaches the waterfall, sees a clear screen, and voluntarily presses retry because he knows he could have gotten that triple kill.