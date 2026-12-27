I haven't seen your code, and I didn't run this by Codex or Claude Code. The constants below are targets to compare against what you have now. Byte costs are my estimates, so measure them with `info`.

# A. THE TWIST

**1. Feed, Don't Kill (fed monkeys become platforms). ~30 lines, ~450 compressed bytes.**
- **Mechanic:** A momiji tempura hit on a walking monkey doesn't kill it. The monkey sits and eats for 240 frames. Its head is a one-way platform 10px above the ground, and you can walk through its sides. After 240 frames it runs off harmlessly and never returns. Takoyaki still kills, but needs 2 hits because it's weak, and monkeys snub it, which is the Osaka rivalry gag.
- **One more try:** Each monkey becomes a puzzle: where do I feed it so it sits under my next jump arc? The top routes (+10px reaches ledges the plain jump can't) hold checkpoint shortcuts and pickups. A failed feed is one clean retry, because the patterns are fixed.
- **Depth:** It makes the slow tempura arc worth its slowness. You need to read the monkey's walk cycle, lead the throw, and then time a commit-jump onto a moving timer. Weapon choice becomes a real decision: kill fast (takoyaki) or build terrain (tempura). Nothing is random.
- **Theme:** A vendor feeding the Minoh monkeys is exactly the right fiction.
- **Scoring:** A "fed" count can unlock a rank title like "Monkey Whisperer".

**2. Graze → Sizzle. ~15 lines, ~220 bytes.**
- **Mechanic:** Passing within 5px of an enemy hitbox without touching it, once per enemy, adds 1 sizzle. At 3 sizzle your next tempura is "fresh from the fryer": it pierces and does double damage. Sizzle resets on any hit.
- **One more try:** It rewards near-misses directly.
- **Weakness:** It only rewards what good players already do. It adds no new decisions, and it can pull players off safe, readable play.

**3. Daruma Eyes. ~12 lines, ~180 bytes.**
- **Mechanic:** At each checkpoint, a daruma gets its left eye painted. It gets its right eye if you clear the stage with no deaths after that checkpoint.
- **One more try:** It's a clear "just once more, clean" goal.
- **Weakness:** It's a meta-layer. It doesn't change what you do in a given screen.

**Winner: #1.** Graze scoring rewards skill the player already has, while Feed gives every monkey on screen a new question to answer, so the same level becomes a different game. It also fixes the "no second layer" complaint at its root: enemies stop being only obstacles and become tools, which Graze never does. Graze is cheap enough to add afterwards as a bonus if budget allows.

**Safeguards for Feed:**
- Fed monkeys are never solid from the side, so they can't block the path.
- Crows and baby monkeys can't be fed.
- Place feedable monkeys only where the fed position is predictable from the fixed patrol.

**Budget:** Feed (~450 bytes) plus the movement changes below (~150 bytes) is about 600 bytes, which is your entire remaining margin. Free 300–500 bytes first. Move enemy and spawn data into map or sfx memory, or into one packed string. Shorten repeated names and merge near-identical update loops.

# B. MOVEMENT FEEL (60fps, px/frame)

Stiffness usually comes from four things: slow input response, landing lag, a camera that lags, and a sprite that doesn't match the physics. Fix those. Leave the arc itself alone.

| Item | Spec |
|---|---|
| **Run speed** | 1.25 px/f max. Start at 0.6 on the first frame of input, then +0.15/f, so full speed in 5 frames. |
| **Stop** | Decel 0.35/f, about 4 frames. No skid lockout. |
| **Turning on ground** | Face flips instantly. vx snaps to 0.6 in the new direction, then accelerates. |
| **Jump launch** | vy = −3.2. Takeoff vx is whatever you had on the ground (−1.25, 0, or +1.25), locked for the whole jump. |
| **Rise gravity** | 0.16/f. Height is about 32px and rise takes about 20 frames. |
| **Apex** | While \|vy\| < 0.6, gravity is 0.08. That gives about 6 frames of hang, so the top of the arc reads as a decision point. Peak is about 34px. |
| **Fall gravity** | 0.28/f, terminal 4.2. Fall takes about 15 frames, so the whole jump is about 36 frames (0.6s). |
| **Horizontal reach** | About 45px at full speed. Keep designed gaps to 32–36px. |
| **Coyote time** | 5 frames after walking off a ledge, and the jump still launches. |
| **Jump buffer** | 6 frames. A jump press just before landing fires on the landing frame. |
| **Landing** | 0 frames of movement lock. You can run, throw or jump on the landing frame. The squash is cosmetic only: sprite 1px lower and 2px wider for 3 frames, plus 2 dust particles. |
| **Throw** | Never stops movement. The projectile spawns on frame 2 of a 6-frame animation. Cooldown is 14 frames for tempura and 8 for takoyaki, with a 4-frame input buffer. |
| **Hitstop** | 3 frames of freeze when your throw connects. |
| **Camera** | Lerp toward `p.x + facing*16` at 0.08/f. A hard lock feels stiff. |
| **Run animation** | 4 frames, `anim += abs(vx)*0.2`. That is one cycle per 20px, so the feet match the ground speed. |
| **Jump sprites** | Rising if vy < −0.6, apex if \|vy\| ≤ 0.6, falling if vy > 0.6. The sprite follows the physics. |

**Where I draw the line:**
- **Kept (identity):** No air control. A fixed jump height with no variable cut. Fixed takeoff vx. Every arc is identical every time, so patterns stay learnable.
- **Allowed (invisible):** Coyote time, jump buffer, apex hang, zero landing lag. They remove the sense of the game fighting you without changing any arc.
- **Allowed (one soft exception):** You can flip facing in the air, which changes throw direction only and leaves your velocity alone. If you think this dilutes the commit feel, drop it. It is the one item I'm less sure about.

# C. ONE SMALL THING: death freeze, shred and landmarks (~12 lines)

On death the game freezes 10 frames with a white flash. Then 12 coat-shred particles in sunset colors burst out, and you respawn within 20 frames. Your last 6 death positions stay on the stage as small faded leaf marks. Seeing three leaves bunched at one spot makes you want to beat it.

```lua
dm={} shk=0 frz=0
function die()
 add(dm,p.x) if #dm>6 then deli(dm,1) end
 frz=10 shk=6
 for i=1,12 do
  add(pt,{x=p.x,y=p.y,dx=rnd(4)-2,dy=-rnd(3),c=({8,9,2,14})[i%4+1],l=30})
 end
end
-- top of _update60:  if frz>0 then frz-=1 return end
-- in _draw, before drawing the world:
camera(cx+rnd(shk)-shk/2,cy) shk*=.85
if frz>7 then for i=1,15 do pal(i,7) end end
-- after the stage, before the hero:
for x in all(dm) do spr(LEAF,x-4,gy(x)-8) end
```

Draw `LEAF` with a dither or low alpha, so it reads as a memory and not as an object.
