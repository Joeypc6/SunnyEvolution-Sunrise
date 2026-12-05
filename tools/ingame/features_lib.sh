#!/bin/bash
# Shared helpers for the features_*.sh in-game checks (sourced, not run). Every check prints one line:
#   PASS <test id> <what>     or     FAIL <test id> <what> (<evidence>)
# and `summary` prints the counts at the end. Ids: tests.md ids (T-RX-11 ...) where one fits, else G-<area>-<n>
# for a STATUS.md "Not run yet" check that has no tests.md id.
export MSYS_NO_PATHCONV=1  # else Git Bash turns "/command" style arguments into Windows paths
# The game's control socket: SUNRISE_CONTROL (as `sunrise-mod run -- --control-socket PATH` makes it). CTL may name
# another control tool (a script taking `sunrise-ctl`-style words); the default is ctl.py beside this file.
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
C=${CTL:-$HERE/ctl.sh}
OUT=${SE_OUT:-${OUT:-$PWD/ingame-out}}
mkdir -p "$OUT"
W=$OUT
command -v cygpath > /dev/null && W=$(cygpath -w "$OUT")
PASS=0; FAIL=0
T0=$(date +%s)

ctl() { bash $C "$@"; }
# A server command; the raw JSON reply.
c() { bash $C command "$1"; }
q() { bash $C command "$1" > /dev/null; }
w() { bash $C wait "$1" > /dev/null; }
# The command's feedback lines as one string.
chat() { c "$1" | python -c "import sys,json
try: d=json.load(sys.stdin)
except Exception: print(''); sys.exit()
print(' | '.join(x if isinstance(x,str) else json.dumps(x) for x in d.get('chat',[])))"; }
# The command's integer result (execute if entity ... gives the count), empty when it never ran.
res() { c "$1" | python -c "import sys,json
try: d=json.load(sys.stdin); r=d.get('result')
except Exception: r=None
print('' if r is None else r)"; }
# A block entity's NBT at a path: `nbt X Y Z PATH` -> the SNBT value after "block data:" (empty when none).
nbt() { chat "data get block $1 $2 $3 $4" | python -c "import sys,re
t=sys.stdin.read(); m=re.search(r'block data: (.*)',t)
v=m.group(1).split(' | ')[0].strip() if m else ''
print(v.strip('\"'))"; }
# A number out of SNBT (2500.0d, 12L, 3b -> plain number); 0 when empty.
num() { echo "${1:-0}" | sed 's/^"//; s/"$//; s/[dDfFlLbBsS]$//' | grep -oE '^-?[0-9.E+-]+' | head -1 | sed 's/^$/0/'; }
# Float compare: `fge A B` true when A >= B.
fge() { python -c "import sys; sys.exit(0 if float('${1:-0}' or 0) >= float('${2:-0}' or 0) else 1)"; }
fgt() { python -c "import sys; sys.exit(0 if float('${1:-0}' or 0) > float('${2:-0}' or 0) else 1)"; }
# The block state text of `block X Y Z` (holds id[prop=value,...]).
bs() { bash $C block "$1" "$2" "$3"; }
# The player's position "x y z" from state.
pos() { ctl state | python -c "import sys,json
d=json.load(sys.stdin); p=d.get('position') or d.get('player',{}).get('position')
if isinstance(p,dict): p=[p.get('x'),p.get('y'),p.get('z')]
print(' '.join('%.2f'%float(v) for v in p) if p else '')"; }
# The open screen's name ('' when none).
screen() { ctl state | python -c "import sys,json
d=json.load(sys.stdin); s=d.get('screen')
print('' if s in (None,'','none','null') else (s if isinstance(s,str) else json.dumps(s)))"; }
# Distance between "x y z" strings.
dist() { python -c "import math; a=[float(v) for v in '$1'.split()]; b=[float(v) for v in '$2'.split()]; print('%.2f'%math.dist(a,b))"; }
# Messages (chat, title, action bar) as one string.
msgs() { ctl messages "${1:-10}" | tr -d '\r'; }
# The count of an item in the player's inventory (by id).
count_item() { ctl inventory | python -c "import sys,json
d=json.load(sys.stdin); n=0
def walk(o):
    global n
    if isinstance(o,dict):
        if o.get('item') in ('$1','minecraft:$1') or o.get('id') in ('$1','minecraft:$1'): n+=int(o.get('count',1))
        else:
            for v in o.values(): walk(v)
    elif isinstance(o,list):
        for v in o: walk(v)
walk({k:v for k,v in d.items() if k not in ('counts','items','totals')})
print(n)"; }
# The GUI origin of the open menu screen from its first inventory slot (slot-9 at INV_X, INV_Y): `origin 12 138`.
origin() { ctl ui | python -c "import sys,json
d=json.load(sys.stdin); w=[x for x in d.get('widgets',[]) if x.get('id')=='slot-9']
print('%d %d'%(w[0]['bounds'][0]-$1, w[0]['bounds'][1]-$2) if w else '')" | tr -d '\r'; }
# Sneaking right-click with the mouse (interact and use-item release held keys).
sneak_click() { ctl key shift down > /dev/null; w 2; ctl mouse right click > /dev/null; w 2; ctl key shift up > /dev/null; }
right_click() { ctl mouse right click > /dev/null; }

pass() { PASS=$((PASS + 1)); echo "PASS $1 $2"; }
fail() { FAIL=$((FAIL + 1)); echo "FAIL $1 $2 ($(echo "$3" | tr '\n' ' ' | head -c 300))"; }
# check ID WHAT EVIDENCE PATTERN: PASS when EVIDENCE matches the grep -E PATTERN.
check() { if echo "$3" | grep -qE -- "$4"; then pass "$1" "$2"; else fail "$1" "$2" "$3"; fi; }
# checkn ID WHAT EVIDENCE PATTERN: PASS when EVIDENCE does NOT match.
checkn() { if echo "$3" | grep -qE -- "$4"; then fail "$1" "$2" "$3"; else pass "$1" "$2"; fi; }
# shot NAME [SLEEP]: screenshot to $OUT/NAME.png; a visual check is judged by eye from the picture.
shot() { rm -f "$OUT/$1.png"; sleep "${2:-1}"; local r; r=$(ctl screenshot "$W\\$1.png" 2>&1); [ -f "$OUT/$1.png" ] && echo "  shot $OUT/$1.png" || echo "  shot $1 failed: $(echo "$r" | tail -c 120)"; }
# shotcheck ID WHAT NAME: a visual check; PASS means the picture was written (judge it by eye).
shotcheck() { shot "$3" "${4:-1}"; if [ -f "$OUT/$3.png" ]; then pass "$1" "$2 (visual: $3.png, judge by eye)"; else fail "$1" "$2" "no screenshot $3.png"; fi; }

# The safe test world (memory: test-world-safety): no time, day, peaceful, no mob spawns, clear, healed.
safe_world() {
  ctl release > /dev/null
  for x in "gamerule advance_time false" "time set day" "difficulty peaceful" "gamerule spawn_mobs false" \
           "weather clear" "gamemode creative" "effect give @s minecraft:instant_health 1 4 true" \
           "effect give @s minecraft:saturation 5 4 true" "effect give @s minecraft:resistance 600 4 true"; do q "$x"; done
}
# arena X0 Z0 X1 Z1 [H]: a stone floor at y 99 and air above (y 100..100+H), the chunks force-loaded.
arena() {
  q "forceload add $1 $2 $3 $4"
  q "fill $1 99 $2 $3 99 $4 minecraft:stone"
  q "fill $1 100 $2 $3 $((100 + ${5:-12})) $4 minecraft:air"
  q "kill @e[type=item,x=$1,y=99,z=$2,dx=$(($3 - $1)),dy=20,dz=$(($4 - $2))]"
}
summary() {
  echo "SUMMARY $(basename "$0" .sh): $PASS passed, $FAIL failed ($(( $(date +%s) - T0 )) s)"
  ctl release > /dev/null 2>&1
  ctl close > /dev/null 2>&1
}
