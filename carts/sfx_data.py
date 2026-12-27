# SFX definitions for koromo, as note lists: (pitch, wave, vol, fx)
# wave: 0 sine, 1 triangle, 2 saw, 3 long square, 4 short square, 5 ringing, 6 noise, 7 ringing sine
def seq(notes, total=32):
    out = list(notes) + [(0, 0, 0, 0)] * (total - len(notes))
    return out[:total]

R = (0, 0, 0, 0)
melody = seq([
    (48,3,4,0),(50,3,4,0),(52,3,4,0),(55,3,4,0),
    (52,3,4,0),(50,3,4,0),(48,3,4,0),(50,3,4,0),
    (43,3,4,0),(45,3,4,0),(48,3,4,0),(50,3,4,0),
    (52,3,4,0),R,(50,3,3,0),R,
    (48,3,4,0),(50,3,4,0),(52,3,4,0),(55,3,4,0),
    (57,3,4,0),(55,3,4,0),(52,3,4,0),(50,3,4,0),
    (48,3,4,0),(50,3,4,0),(52,3,4,0),(50,3,4,0),
    (43,3,4,0),R,(45,3,3,0),R,
])
bass = seq([
    (36,1,5,0),R,R,R, (31,1,5,0),R,R,R,
    (33,1,5,0),R,R,R, (36,1,5,0),R,R,R,
    (36,1,5,0),R,R,R, (31,1,5,0),R,R,R,
    (29,1,5,0),R,(31,1,5,0),R, (36,1,5,0),R,R,R,
])
sale = seq([(48,3,5,0),(52,3,5,0),(55,3,5,0),(60,3,6,0),(60,3,6,0)])
death = seq([(45,2,5,0),(43,2,5,0),(40,2,5,0),(36,2,5,0),(31,2,5,3),(31,2,4,3)])
beep = seq([(52,3,5,0)])
go = seq([(60,3,6,0),(60,3,6,0),(60,3,6,0),(60,3,6,0)])

# id: (speed, loop_start, loop_end, notes)
SFX = {
    0: (11, 0, 32, melody),
    1: (11, 0, 32, bass),
    2: (6, 0, 0, sale),
    3: (8, 0, 0, death),
    4: (4, 0, 0, beep),
    5: (5, 0, 0, go),
}

def sfx_text_lines():
    lines = []
    for i in range(64):
        if i not in SFX:
            lines.append("00" * 84)
            continue
        speed, ls, le, notes = SFX[i]
        b = [0, speed, ls, le]  # editor mode, speed, loop start, loop end
        nyb = []
        for (p, w, v, f) in notes:
            nyb += [p // 16, p % 16, w, v, f]
        assert len(nyb) == 160
        body = []
        for k in range(0, 160, 2):
            body.append(nyb[k] * 16 + nyb[k + 1])
        allb = b + body
        assert len(allb) == 84
        lines.append("".join("%02x" % x for x in allb))
    return lines
