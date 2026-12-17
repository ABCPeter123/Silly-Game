"""Generate the native Roblox model catalog. Coordinates use furniture units (3 studs each)."""
from pathlib import Path
import json
import math

ROOT = Path(__file__).resolve().parents[1]
models = {}
parts = []


def model(name):
    global parts
    parts = []
    models[name] = parts


def shape(kind, position, size, material, radius=0, rotation=(0, 0, 0), detail=False):
    parts.append(dict(kind=kind, pos=position, size=size, color=material,
                      radius=radius, rot=rotation, detail=detail))


def slab(pos, size, color, radius=0.12, rotation=(0, 0, 0), detail=False):
    shape("slab", pos, size, color, radius, rotation, detail)


def box(pos, size, color, detail=False, rotation=(0, 0, 0)):
    shape("box", pos, size, color, 0, rotation, detail)


def round_part(pos, diameter, height, color, rotation=(0, 0, 0), detail=False):
    shape("round", pos, (diameter, height, diameter), color, 0, rotation, detail)


def orb(pos, size, color, rotation=(0, 0, 0), detail=False):
    shape("orb", pos, size, color, 0, rotation, detail)


def legs(width, depth, height, color="wood"):
    for x in (-width / 2, width / 2):
        for z in (-depth / 2, depth / 2):
            round_part((x, height / 2, z), .12, height, color)


def chair(z):
    slab((0, .49, z), (.82, .19, .78), "fabric", .2)
    slab((0, .84, z + (.31 if z > 0 else -.31)), (.85, .16, .66),
         "fabric", .2, (math.pi / 2, 0, 0))
    for x in (-.28, .28):
        for dz in (-.25, .25):
            round_part((x, .22, z + dz), .075, .44, "wood")


model("sofa")
slab((0, .28, 0), (3.32, .32, 1.49), "wood", .18)
legs(2.8, 1.1, .23, "brass")
slab((0, .49, 0), (3.42, .38, 1.59), "fabric", .2)
slab((0, .98, -.61), (3.35, .35, 1.02), "fabric", .19, (math.pi / 2, 0, 0))
for x in (-1.55, 1.55):
    slab((x, .75, 0), (.36, .72, 1.5), "fabric", .16)
for x in (-1.0, 0, 1.0):
    slab((x, .72, .14), (.96, .23, 1.15), "seat", .15)
    slab((x, 1.02, -.43), (.94, .24, .72), "seat", .13, (math.pi / 2, 0, 0))
for x in (-1.12, 1.12):
    slab((x, .99, -.08), (.46, .23, .44), "accent", .11, (1.25, 0, x * .15), True)

model("bed")
slab((0, .28, 0), (3.15, .42, 3.9), "wood", .18)
legs(2.65, 3.3, .21)
slab((0, .63, 0), (3.03, .39, 3.73), "cream", .2)
slab((0, 1.15, -1.86), (3.2, .26, 1.55), "fabric", .22, (math.pi / 2, 0, 0))
for x in (-1.05, -.35, .35, 1.05):
    slab((x, 1.17, -1.69), (.65, .12, 1.22), "seat", .14, (math.pi / 2, 0, 0), True)
slab((0, .88, .52), (3.06, .23, 2.55), "fabric", .16)
slab((0, 1.01, .98), (3.08, .08, .48), "accent", .04, detail=True)
for x in (-.74, .74):
    slab((x, .99, -1.22), (1.25, .32, .79), "cream", .16)

model("table")
round_part((0, .08, 0), 1.02, .16, "dark")
round_part((0, .44, 0), .29, .66, "brass")
round_part((0, .81, 0), 2.0, .16, "wood")
round_part((0, .90, 0), 1.96, .035, "cream", detail=True)
chair(-1.14)
chair(1.14)
round_part((0, 1.02, 0), .24, .24, "accent", detail=True)
orb((0, 1.21, 0), (.29, .29, .29), "leaf", detail=True)

model("bench")
slab((0, .57, 0), (2.7, .18, .85), "wood", .12)
legs(2.22, .58, .53, "dark")
slab((0, .91, -.38), (2.65, .13, .55), "wood", .12, (math.pi / 2, 0, 0))

for name in ("kitchen", "counter"):
    model(name)
    width = 6.8 if name == "kitchen" else 5
    slab((0, .47, 0), (width, .94, 1.26), "fabric", .1)
    slab((0, 1.0, 0), (width + .12, .15, 1.41), "cream", .08)
    for i in range(5):
        x = (i - 2) * width / 5
        slab((x, .48, .635), (width / 5 - .05, .065, .76), "wood", .07, (math.pi / 2, 0, 0))
        box((x, .77, .69), (.25, .045, .055), "brass", True)
    if name == "kitchen":
        slab((-1.65, 1.085, 0), (1.03, .04, .7), "dark", .08)
        round_part((-1.65, 1.28, -.32), .07, .4, "brass")
        slab((1.6, 1.09, 0), (1.24, .05, .82), "dark", .07)
        for x in (1.3, 1.9):
            for z in (-.2, .2):
                round_part((x, 1.13, z), .24, .035, "metal", detail=True)
    else:
        slab((-1.3, 1.24, 0), (.72, .42, .58), "dark", .09)
        for x in (.4, .9, 1.4):
            round_part((x, 1.23, 0), .25, .28, "cream", detail=True)

for name in ("desk", "tv"):
    model(name)
    slab((0, .83, 0), (2.7, .17, 1.32), "wood", .14)
    legs(2.32, .98, .76, "dark")
    slab((-.2, 1.48, -.23), (1.65, .17, .86), "dark", .1, (math.pi / 2, 0, 0))
    slab((-.2, 1.48, -.125), (1.48, .035, .69), "screen", .08, (math.pi / 2, 0, 0))
    round_part((-.2, 1.07, -.23), .16, .33, "metal")
    slab((-.2, .94, .3), (.84, .08, .29), "cream", .06)
    if name == "desk":
        chair(1.03)

model("shelf")
for x in (-1.05, 1.05):
    box((x, 1.1, 0), (.13, 2.2, .72), "wood")
for i in range(4):
    y = .12 + i * .6
    box((0, y, 0), (2.22, .12, .72), "wood")
    for j in range(6):
        box((-.82 + j * .29, y + .28, 0), (.22, .44 + j % 2 * .08, .38),
            ("accent", "fabric", "cream")[j % 3], True)

model("arcade")
slab((0, .92, 0), (1.32, 1.84, 1.23), "dark", .13)
slab((0, 1.53, .63), (1.1, .1, .73), "screen", .07, (math.pi / 2, 0, 0))
slab((0, 2.0, 0), (1.39, .25, 1.25), "accent", .12)
slab((0, .97, .71), (1.2, .18, .5), "fabric", .08)
round_part((-.34, 1.1, .77), .08, .2, "metal")
orb((-.34, 1.22, .77), (.19, .19, .19), "accent")
for x in (.05, .3):
    round_part((x, 1.08, .78), .13, .06, "cream", detail=True)

model("airhockey")
slab((0, .81, 0), (3.1, .24, 1.68), "fabric", .18)
slab((0, .95, 0), (2.87, .07, 1.42), "cream", .13)
legs(2.62, 1.18, .74, "dark")
box((0, 1.0, 0), (.045, .02, 1.25), "accent", True)
for x in (-.9, .9):
    round_part((x, 1.08, 0), .3, .15, "accent")

model("car")
slab((0, .52, 0), (2.83, .76, 4.75), "fabric", .4)
slab((0, .91, 0), (2.65, .25, 4.43), "fabric", .32)
slab((0, 1.21, -.32), (2.04, .61, 2.52), "glass", .31)
slab((0, 1.55, -.45), (1.94, .18, 1.85), "fabric", .28)
for x in (-1.32, 1.32):
    for z in (-1.5, 1.5):
        round_part((x, .46, z), .92, .31, "dark", (0, 0, math.pi / 2))
        round_part((x * 1.12, .46, z), .48, .04, "metal", (0, 0, math.pi / 2), True)
    slab((x * .78, .75, 2.28), (.54, .14, .18), "light", .06)

model("tires")
for i in range(3):
    round_part((0, .18 + i * .32, 0), 1.27, .3, "dark")
    round_part((0, .34 + i * .32, 0), .66, .025, "metal", detail=True)

for name in ("plant", "planter"):
    model(name)
    large = name == "planter"
    if large:
        slab((0, .28, 0), (2.72, .55, 2.1), "wood", .2)
        slab((0, .56, 0), (2.49, .05, 1.87), "soil", .15)
    else:
        round_part((0, .3, 0), .65, .6, "cream")
        round_part((0, .59, 0), .71, .09, "wood")
    for i in range(7 if large else 4):
        a = i * 2.399
        x = math.sin(a) * (.82 if large else .13)
        z = math.cos(a) * (.58 if large else .13)
        h = .68 + i % 3 * .14
        round_part((x, .56 + h / 2, z), .045, h, "leaf")
        for j in range(2):
            angle = a + j * math.pi
            orb((x + math.sin(angle) * .13, .6 + h - j * .18,
                 z + math.cos(angle) * .13), (.21, .55, .11),
                "leaf" if j else "leafLight", (.65, angle, .32), True)

model("fountain")
round_part((0, .2, 0), 2.7, .4, "cream")
round_part((0, .42, 0), 2.4, .06, "water")
round_part((0, .78, 0), .35, .7, "brass")
round_part((0, 1.14, 0), 1.12, .13, "cream")
orb((0, 1.37, 0), (.34, .46, .34), "water")

model("treadmill")
slab((0, .16, 0), (1.8, .3, 3.3), "dark", .14)
slab((0, .34, .12), (1.49, .09, 2.83), "fabric", .08)
for x in (-.73, .73):
    box((x, .91, -1.1), (.13, 1.2, .14), "metal")
slab((0, 1.48, -1.1), (1.63, .2, .48), "dark", .09)
slab((0, 1.59, -1.1), (.78, .04, .29), "screen", .05, detail=True)

model("weights")
slab((0, .12, 0), (2.1, .23, 1.3), "dark", .14)
for x in (-.66, 0, .66):
    box((x, .44, 0), (.12, .63, .15), "metal")
    round_part((x, .8, 0), .11, .66, "metal", (0, 0, math.pi / 2))
    for dx in (-.25, .25):
        round_part((x + dx, .8, 0), .43, .14, "dark", (0, 0, math.pi / 2))

model("lounge")
slab((0, .25, 0), (1.53, .4, 3.18), "wood", .17)
slab((0, .49, .45), (1.42, .21, 2.12), "fabric", .16)
slab((0, .76, -.99), (1.42, .21, 1.32), "fabric", .15, (-.4, 0, 0))
for z in (-.25, .2, .65, 1.1):
    box((0, .61, z), (1.18, .015, .06), "seat", True)

model("umbrella")
round_part((0, .1, 0), 1.14, .18, "cream")
round_part((0, 1.52, 0), .09, 2.9, "wood")
orb((0, 2.9, 0), (3.15, .63, 3.15), "fabric")
round_part((0, 3.2, 0), .22, .16, "brass")

model("exhibit")
slab((0, .23, 0), (2.15, .46, 2.15), "dark", .2)
round_part((0, .49, 0), 1.43, .12, "brass")
orb((0, 1.23, 0), (1.06, 1.06, 1.06), "screen")
for x in (-.62, .62):
    round_part((x, 1.19, 0), .09, 1.35, "metal")
model("rocket")
round_part((0, .18, 0), 1.44, .35, "dark")
round_part((0, 1.25, 0), 1.08, 1.9, "cream")
orb((0, 2.18, 0), (1.07, 1.02, 1.07), "fabric")
orb((0, 1.65, .51), (.45, .45, .22), "screen")
for x in (-.63, .63):
    slab((x, .67, 0), (.2, .62, .82), "accent", .08)

def lua(value):
    if isinstance(value, str):
        return json.dumps(value)
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, (int, float)):
        return str(round(value, 5))
    if isinstance(value, (list, tuple)):
        return "{" + ",".join(map(lua, value)) + "}"
    return "{" + ",".join(k + "=" + lua(v) for k, v in value.items()) + "}"


if __name__ == "__main__":
    output = ROOT / "src/server/World/ModelCatalog.lua"
    output.write_text("-- Generated by art/generate_models.py. Edit the source and regenerate.\nreturn {\n" +
                      "".join(name + "={\n" + "".join(lua(p) + ",\n" for p in items) + "},\n"
                              for name, items in models.items()) + "}\n")
