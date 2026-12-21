#!/bin/sh
# The scene's consoles as the game shows them: the map with its tour
# (tests/wc3.bni built to tests/build/ui-tour.w3x) run in wc3-run, each
# kind of unit selected in turn, the game's frames (WC3RUN_INSPECT)
# written for each to <out>/<name>.json: what the editor's console is
# checked against (README, the plan's step 7). Then the examples
# (src/examples.j), each box clicked on and off with the Paladin
# selected: on, its frames are where it puts them; off, the game's are
# as they were.
#   tests/consoles.sh <the game's folder> <out folder>
game=$1
out=$2
tour=${UI_TOUR:-ui-tour} # moved.sh's: ui-moved
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$game/Maps/Test" "$game/Logs/ui-tour" "$out"
cp "$here/build/$tour.w3x" "$game/Maps/Test/$tour.w3x"
rm -f "$game/Logs/ui-tour/"*.txt "$out/"*.json
exec python3 -I - "$game" "$out" "${WC3_RUN:-$(cd "$here/../../wc3-run" && cargo metadata --no-deps --format-version 1 < /dev/null | python3 -I -c 'import json, sys; print(json.load(sys.stdin)["target_directory"])')/release/wc3-run}" "$tour" <<'PY'
import json, os, socket, subprocess, sys, time
game, out, run, tour = sys.argv[1:]
listen = socket.create_server(("127.0.0.1", 0))
env = dict(os.environ, WC3RUN_INSPECT=str(listen.getsockname()[1]), WC3RUN_ACTIVE="1")
p = subprocess.Popen([run, f"{game}/War3.exe", "-window", "-loadfile", f"Maps\\Test\\{tour}.w3x"], env=env, stdout=open(f"{out}/wc3-run.log", "w"), stderr=subprocess.STDOUT)
said = f"{game}/Logs/ui-tour"
life = 0
tree, now, since, done, seen, end = None, None, 0, False, set(), time.time() + 420
try:
    listen.settimeout(60)
    s, _ = listen.accept()
    s.settimeout(0.2)
    rest = b""
    while not done and time.time() < end and p.poll() is None:
        try:
            got = s.recv(1 << 20)
            if got == b"":
                break
            rest += got
        except socket.timeout:
            pass
        *lines, rest = rest.split(b"\n")
        for line in lines:
            v = json.loads(line)
            if v.get("event") == "tree":
                tree = v["frames"]
        # The one up now: its tree, 1.7 s after it's selected (it's sent
        # twice a second).
        if now and time.time() > since + 1.7:
            json.dump(tree, open(f"{out}/{now}.json", "w"), indent=1)
            now = None
        for f in sorted(os.listdir(said), key=lambda f: os.path.getmtime(f"{said}/{f}")):
            if f not in seen:
                seen.add(f)
                name = f[:-4]
                done = done or name == "end"
                if name.startswith("life-"):
                    life = int(name[5:])
                elif name != "end":
                    now, since = name, time.time()
finally:
    p.terminate()
names = sorted(f for f in os.listdir(out) if f.endswith(".json"))
for f in names:
    t = json.load(open(f"{out}/{f}"))
    by = {x["id"]: x for x in t}
    def shown(x):
        while x:
            if not x["visible"]:
                return False
            x = by.get(x["parent"])
        return True
    print(f[:-5], sum(map(shown, t)), "frames shown,", sum(x["class"] == "CCommandButton" and shown(x) for x in t), "command buttons,", next((x.get("text") for x in t if x["name"] in ("SimpleNameValue", "SimpleBuildingNameValue") and shown(x) and x.get("text")), None))
if tour == "ui-moved":
    # The examples put the game's places back, not the moved ones.
    sys.exit(not done)
def what(name):
    """The game's frames by how code reaches them: where, shown, the text."""
    t = json.load(open(f"{out}/{name}.json"))
    by = {x["id"]: x for x in t}
    def key(x):
        o = x["origin"]
        return (o["kind"], o["index"]) if o else (x["name"], x["context"]) if x["name"] else None
    return {key(x): (x["rect"], x["visible"], x.get("text")) for x in t if key(x)}
bad = 0
def check(ok, said):
    global bad
    bad += not ok
    print("ok " if ok else "BAD", said)
before = what("before")
near = lambda a, b: all(abs(x - y) < 2e-4 for x, y in zip(a, b))
on = {i: what(f"example-{i}-on") for i in range(1, 8)}
O = "ORIGIN_FRAME_"
check(("ScenePanel", 0) in before and before["SceneRowText", 7][2] == "A button of the map's own", "the panel, its rows by their contexts")
check(all(near(on[1][O + "COMMAND_BUTTON", i][0][:2], [0.14 + 0.0436 * i, 0.152]) for i in range(12)), "1: the command buttons in a row")
check(on[2]["SimpleNameValue", 0][2] == "|cff80ff80Held by the map|r", "2: the name held")
check(not on[3][O + "MINIMAP", 0][1] and not any(on[3][O + "MINIMAP_BUTTON", i][1] for i in range(5)), "3: the minimap hidden")
check(all(near(on[4][O + "ITEM_BUTTON", i][0][::3], [0.05, 0.5 - i * (0.03125 + 0.004)]) for i in range(6)), "4: the items in a column")
check((on[6].get(("SceneHeroLife", 0)) or [0, 0, ""])[2].isdigit(), f"6: the hero's life: {on[6].get(('SceneHeroLife', 0))}")
check(on[7].get(("SceneHeal", 0), [0, False])[1] and not on[7]["SceneHealTip", 0][1], "7: the button made, its tooltip hidden")
check(life == 850, f"7: its click heals: {life}")
for i in range(1, 8):
    off = what(f"example-{i}-off")
    # Texts change by themselves (gold, life): where and whether shown.
    other = [k for k in before if k not in off or not near(before[k][0], off[k][0]) and before[k][2] == off[k][2] or before[k][1] != off[k][1]]
    check(not other and set(off) == set(before), f"{i} off: as it was{': not ' + str(other[:4]) if other else ''}")
if bad or not done:
    print(bad, "bad")
if not done:
    print("the tour didn't end")
sys.exit(bool(bad) or not done)
PY
