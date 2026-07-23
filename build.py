#!/usr/bin/env python3
"""Render a screenshot for each module and emit catalog.json.

Each .lua is run through the host runner (scratchpad/luarun), which mirrors the
panel's sandbox and drawing API, so the screenshot is the module actually
running -- not an artist's impression of it. `frames` per module is chosen so
the shot catches the effect with something on screen (crystals need time to
grow, fireworks need a burst in the air).
"""
import json, os, struct, subprocess, sys, zlib

HERE = os.path.dirname(os.path.abspath(__file__))
LUARUN = sys.argv[1] if len(sys.argv) > 1 else "luarun"

# slug: (display name, description, frames to render before the shot)
MODS = [
 ("plasma",            "Plasma",             "Animated multi-sine plasma / colour field", 90),
 ("rainbow",           "Rainbow",            "Diagonal scrolling rainbow", 40),
 ("bouncing-balls",    "Bouncing Balls",     "Coloured balls bouncing around the canvas", 60),
 ("starfield",         "Starfield",          "Warp starfield rushing out from the centre", 120),
 ("fire",              "Fire",               "Doom-style rising fire", 200),
 ("matrix-rain",       "Matrix Rain",        "Green digital rain columns", 160),
 ("game-of-life",      "Game of Life",       "Conway's Life, cells tinted by age", 120),
 ("julia",             "Julia Set",          "Animated Julia fractal, morphing c", 200),
 ("wireframe-cube",    "Wireframe Cube",     "Rotating 3D wireframe cubes", 70),
 ("tunnel",            "Tunnel",             "Demoscene checkerboard tunnel", 60),
 ("metaballs",         "Metaballs",          "Organic merging and splitting blobs", 90),
 ("water-ripples",     "Water Ripples",      "Height-field water with raindrops", 220),
 ("fireworks",         "Fireworks",          "Rockets that burst into fading sparks", 260),
 ("lissajous",         "Lissajous",          "Glowing Lissajous curves that morph", 200),
 ("vortex",            "Vortex",             "Hypnotic rotating multi-arm spiral", 60),
 ("flow-field",        "Flow Field",         "Particles streaming along a noise field", 150),
 ("boids",             "Boids",              "Flocking swarm: separation, alignment, cohesion", 300),
 ("langtons-ant",      "Langton's Ant",      "Automaton building emergent highways", 260),
 ("voronoi",           "Voronoi",            "Animated Voronoi cells with glowing edges", 60),
 ("kaleidoscope",      "Kaleidoscope",       "6-fold mirrored, folded plasma", 80),
 ("color-wheel",       "Color Wheel",        "Rotating angular hue with pulsing rings", 60),
 ("ant-colony",        "Ant Colony",         "Ants forage on pheromone trails, feed the queen", 700),
 ("reaction-diffusion","Reaction-Diffusion", "Gray-Scott Turing patterns", 500),
 ("forest-fire",       "Forest Fire",        "Trees grow, lightning ignites, fronts sweep", 400),
 ("wa-tor",            "Wa-Tor",             "Fish/shark predator-prey population waves", 300),
 ("dla",               "Crystal (DLA)",      "Diffusion-limited aggregation crystal", 900),
 ("city",              "City",               "Top-down city: traffic, blocks, day/night", 600),
 ("blackboard",        "Blackboard",         "Chalk doodles on a slowly panning slate", 260),
 ("mine",              "Mine",               "Side-view dig: headframe, shaft, miners, ore", 500),
 ("orbital-colony",    "Orbital Colony",     "A modular station spins above a planet", 400),
 ("space-explorer",    "Space Explorer",     "AI ship roams, mines planets, fights", 700),
 ("dungeon-scroll",    "Dungeon",            "Autonomous roguelike with a scrolling camera", 400),
  ("color-bars",         "Color Bars",         "Scrolling rainbow bars (args: count, speed)", 90),
]

def png(path, w, h, rgb):
    raw = b"".join(b"\x00" + rgb[y*w*3:(y+1)*w*3] for y in range(h))
    def chunk(tag, data):
        c = tag + data
        return struct.pack(">I", len(data)) + c + struct.pack(">I", zlib.crc32(c) & 0xffffffff)
    hdr = struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", hdr) +
                chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))

# Each mode lives in its own directory: catalog/<slug>/<slug>.lua (+ .png).
# script/shot in the manifest are paths relative to catalog.json, which the app
# resolves against the manifest URL.
mods, failed = [], []
for slug, name, desc, frames in MODS:
    lua = os.path.join(HERE, slug, slug + ".lua")
    ppm = "/tmp/_shot.ppm"
    r = subprocess.run([LUARUN, lua, ppm, str(frames)], capture_output=True, text=True)
    if r.returncode != 0:
        failed.append((slug, r.stderr.strip()))
        continue
    ms = r.stdout.split()[1]
    data = open(ppm, "rb").read()
    parts = data.split(b"\n", 3)
    w, h = map(int, parts[1].split())
    png(os.path.join(HERE, slug, slug + ".png"), w, h, parts[3])
    mods.append({"id": slug, "name": name, "desc": desc,
                 "script": "%s/%s.lua" % (slug, slug), "shot": "%s/%s.png" % (slug, slug)})
    print("%-20s %6s ms/frame" % (slug, ms))

with open(os.path.join(HERE, "catalog.json"), "w") as f:
    json.dump({"name": "Built-in modes as Lua", "modules": mods}, f, indent=1)
print("\n%d modules -> catalog.json" % len(mods))
if failed:
    print("FAILED:")
    for s, e in failed: print(" ", s, e)
    sys.exit(1)
