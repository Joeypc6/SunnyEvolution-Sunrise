#!/bin/bash
# Eclipse Isle and Eclipse Warden in the running sunnymain test game (spec 09, 12 "Warden fight / isle", 14 "Eclipse
# Warden fight"; tests.md T-ISL-*, T-VIS-6, T-VIS-7). Checks the isle generation at the spec's grid points in the End,
# then starts one fight: the summoning sequence, the 14 obelisks in order, the warden and its boss bar, crystal and
# warden hits, and every crystal broken.
#   bash tools/ingame/features_warden.sh
# The fight runs at (10000, 80, 0) when that isle has never been triggered, else at a fresh isle further out (a new
# grid point each run), so a rerun never meets a half-fought warden.
# Safety: peaceful + creative the whole time. The fight still runs on peaceful (warden.rs players_near / player_target:
# peaceful only empties the attackable list), and no warden attack reaches creative players (09 "Attackable players",
# "Contact effects", "Burst"), so the warden only circles. Views use spectator.
# Not scripted: T-ISL-2 (the code does not force the biome: no biome-source API, isle.rs), T-ISL-3 (isleVoidMode
# needs a config change and a restart), the roars (no sound log in sunrise-ctl), the kill path (see the SKIP line).
export MSYS_NO_PATHCONV=1
cd "$(dirname "$0")"
. ./features_lib.sh

SKIP=0
skip() { SKIP=$((SKIP + 1)); echo "SKIP $1 $2"; }
el() { echo $(( $(date +%s) - T0 )); }
# is "COND": a server-side execute condition, silent both ways (a plain `execute if` prints "Test failed" in red chat,
# which would show in the screenshots; `execute if ... run X` prints nothing when false).
is() { local r; r=$(res "execute $1 run time query gametime"); [ -n "$r" ] && [ "$r" != 0 ]; }
gt() { res "time query gametime"; }
# Chat lines fade 200 ticks after they were posted: wait until 11 s have passed since the last noisy command.
NOISY=$(date +%s)
quiet() { local d=$(( 11 - ($(date +%s) - NOISY) )); [ $d -gt 0 ] && sleep $d; }

cleanup() {
  q "attribute @s minecraft:attack_damage base set 1"
  q "execute in minecraft:the_end run forceload remove all"
  q "gamemode creative"
  q "clear @s"
  q "gamerule send_command_feedback true"
  q "execute in minecraft:overworld run tp @s 0.5 110 0.5"
}
trap cleanup EXIT

safe_world
q "clear @s"
q "attribute @s minecraft:attack_damage base set 1"
q "gamerule send_command_feedback false"
NOISY=$(date +%s)

echo "== isle generation at the grid points (T-ISL-1)"
q "execute in minecraft:the_end run forceload add 10000 0"
q "execute in minecraft:the_end run forceload add 0 10000"
q "execute in minecraft:the_end run forceload add -10000 0"
q "execute in minecraft:the_end run forceload add 10000 10000"
q "execute in minecraft:the_end run forceload add 0 0"
found=""
for n in $(seq 1 25); do
  found=""
  for p in "10000 80 0" "0 80 10000" "-10000 80 0" "10000 80 10000"; do
    is "in minecraft:the_end if block $p sunnyevolution:eclipse_crystal" && found="$found|$p"
  done
  [ "$(echo "$found" | tr -cd '|' | wc -c)" -ge 4 ] && break
  sleep 1
done
for p in "10000 80 0" "0 80 10000" "-10000 80 0" "10000 80 10000"; do
  check T-ISL-1 "an eclipse crystal at ($p) in the End" "$found" "\|$p(\||$)"
done
if is "in minecraft:the_end if block 0 80 0 sunnyevolution:eclipse_crystal"; then
  fail T-ISL-1 "no eclipse crystal at (0, 80, 0)" "found one there"
else
  pass T-ISL-1 "no eclipse crystal at (0, 80, 0)"
fi
skip T-ISL-2 "biome the_end within 768 blocks: the biome is not forced (no biome-source API, isle.rs / MISSING-APIS)"
skip T-ISL-3 "isleVoidMode: needs a config change and a restart"

# The fight's isle: (10000, 80, 0) while untouched (stage 0), else a new grid point for this run.
st0=$(res "execute in minecraft:the_end run data get block 10000 80 0 stage")
if echo "$found" | grep -q "|10000 80 0" && [ "${st0:-0}" = 0 ]; then
  OX=10000; OZ=0
else
  OX=$(( (3 + $(date +%s) / 60 % 60) * 10000 )); OZ=$(( (2 + $(date +%s) / 3600 % 40) * 10000 ))
  echo "  (10000, 80, 0) was fought before (stage ${st0:-none}): using the fresh isle at ($OX, 80, $OZ)"
fi
OY=80; O="$OX $OY $OZ"
q "execute in minecraft:the_end run forceload remove 0 10000"
q "execute in minecraft:the_end run forceload remove -10000 0"
q "execute in minecraft:the_end run forceload remove 10000 10000"
q "execute in minecraft:the_end run forceload remove 0 0"
q "execute in minecraft:the_end run forceload add $OX $OZ"
dv() { res "data get block $O $1"; }
# The 14 obelisk positions P_i (09: angle 0.45 i, 90 out truncated, 40 up) and the crystal centres P + (0.5, 1, 0.5).
read -r -a PX <<< "$(python -c "import math;print(' '.join(str($OX+int(math.sin(i*0.45)*90)) for i in range(14)))")"
read -r -a PZ <<< "$(python -c "import math;print(' '.join(str($OZ+int(math.cos(i*0.45)*90)) for i in range(14)))")"
PY=$((OY + 40))
cx() { python -c "print(${PX[$1]}+0.5)"; }
cz() { python -c "print(${PZ[$1]}+0.5)"; }
OCX=$(python -c "print($OX+0.5)"); OCZ=$(python -c "print($OZ+0.5)")
CSEL="@e[type=sunnyevolution:warden_crystal,x=$OCX,y=$OY,z=$OCZ,distance=..200]"
WSEL="@e[type=sunnyevolution:eclipse_warden,x=$OCX,y=$OY,z=$OCZ,distance=..400,limit=1]"
BAR="sunnyevolution:eclipse_warden_${OX}_${OZ}"

# Into the End, 150 blocks south-west of the centre (far from the trigger point O + 15), looking at the isle.
q "gamemode spectator"
q "execute in minecraft:the_end run tp @s $OCX 150 $(python -c "print($OZ-150)") facing $OCX $OY $OCZ"
ctl wait-ready > /dev/null 2>&1
for n in $(seq 1 25); do is "if block $O sunnyevolution:eclipse_crystal" && break; sleep 1; done
NOISY=$(date +%s)

echo "== the isle's crystal and core (T-ISL-4)"
is "if block $O sunnyevolution:eclipse_crystal" && pass T-ISL-1 "the eclipse crystal sits at ($O)" \
  || fail T-ISL-1 "the eclipse crystal sits at ($O)" "$(bs $O)"
parts=0
for dy in -2 -1 1 2; do is "if block $OX $((OY + dy)) $OZ sunnyevolution:eclipse_crystal_part" && parts=$((parts + 1)); done
check G-ISL-1 "eclipse_crystal_part 2 above and 2 below the crystal ($parts of 4)" "$parts" '^4$'
check G-ISL-2 "the fight manager is in the crystal (stage 0, waiting)" "$(dv stage)" '^0$'
cave=0; for d in "3 0 0" "5 0 0" "10 0 0" "3 0 3" "5 0 5" "10 0 10"; do
  set -- $d; is "if block $((OX + $1)) $((OY + $2)) $((OZ + $3)) minecraft:cave_air" && cave=$((cave + 1))
done
check T-ISL-4 "the chamber around the crystal is cave air (x+3/5/10, xz+3/5/10: $cave of 6)" "$cave" '^6$'
co=0; for dy in 4 5 6 8 -4 -6 -8; do is "if block $OX $((OY + dy)) $OZ sunnyevolution:charged_obsidian" && co=$((co + 1)); done
check T-ISL-4 "the filled core above and below is charged_obsidian (dy 4,5,6,8,-4,-6,-8: $co of 7)" "$co" '^7$'
far=0; for d in "0 10 0" "0 -10 0" "10 3 6"; do
  set -- $d; is "if block $((OX + $1)) $((OY + $2)) $((OZ + $3)) sunnyevolution:charged_obsidian" && far=$((far + 1))
done
check T-ISL-4 "no charged_obsidian farther than 9 from the crystal (3 probes: $far)" "$far" '^0$'
is "if block $((OX + 15)) $OY $((OZ + 6)) minecraft:obsidian" && pass T-ISL-4 "the chamber's outer wall is obsidian (x+15, z+6)" \
  || fail T-ISL-4 "the chamber's outer wall is obsidian (x+15, z+6)" "$(bs $((OX + 15)) $OY $((OZ + 6)))"
is "unless entity $CSEL" && pass G-ISL-3 "no warden crystals before the fight" || fail G-ISL-3 "no warden crystals before the fight" "some found"
obs=0; for i in 0 5 13; do is "if block ${PX[$i]} $PY ${PZ[$i]} sunnyevolution:charged_obsidian" && obs=$((obs + 1)); done
check G-ISL-3 "no obelisks before the fight (3 positions: $obs)" "$obs" '^0$'

quiet
w 40
shotcheck G-ISL-4 "the isle from 150 blocks out: island, debris rings" isle-outside 1
q "tp @s $((OX + 7)).5 $OY.5 $OCZ facing $OCX $OY.5 $OCZ"; w 20
shotcheck T-VIS-7 "the eclipse crystal in its chamber (view 1)" isle-crystal-1 1
q "tp @s ~ ~ ~ ~25 ~"; w 5
shotcheck T-VIS-7 "camera turned 25 degrees: the crystal's pattern stays fixed to the world (compare with view 1)" isle-crystal-2 1

echo "== summoning (09 \"Fight start\")"
q "execute unless block $OX $((OY + 19)) $OZ minecraft:glass run setblock $OX $((OY + 19)) $OZ minecraft:glass"
plat="$OCX $((OY + 20)) $OCZ"
q "gamemode creative"
q "tp @s $plat 0 0"
seen=""; prev=-1; ok_order=0; bad_order=""; beam=0
g1=""; g2=""; g3=""; g4=""
ts=$(date +%s)
while [ $(( $(date +%s) - ts )) -lt 45 ]; do
  st=$(dv stage)
  if [ "$st" != "$prev" ]; then
    now=$(gt); seen="$seen $st"; prev=$st
    case "$st" in 1) g1=$now;; 2) g2=$now;; 3) g3=$now;; 4) g4=$now;; esac
  fi
  if [ "$st" = 2 ]; then
    n=$(dv stage_n)
    if [ "${n:-0}" -ge 1 ] && [ "${n:-0}" -le 14 ]; then
      k=$((n - 1)); a=0; b=1
      is "if block ${PX[$k]} $PY ${PZ[$k]} sunnyevolution:charged_obsidian" && a=1
      [ "$n" -lt 14 ] && is "if block ${PX[$n]} $PY ${PZ[$n]} sunnyevolution:charged_obsidian" && b=0
      if [ "$(dv stage_n)" = "$n" ]; then   # the sample counts only if no obelisk was raised meanwhile
        if [ $a = 1 ] && [ $b = 1 ]; then ok_order=$((ok_order + 1)); else bad_order="$bad_order n=$n:P$k=$a,P$n-absent=$b"; fi
      fi
      if [ $beam = 0 ] && [ "$n" -ge 8 ]; then
        beam=1
        q "gamemode spectator"; q "tp @s $OCX $((OY + 32)) $OCZ 0 -12"; w 4
        shotcheck G-WD-1 "crystal spawn beams: each new crystal's beam points at O + 80" warden-spawn-beams 0.5
      fi
    fi
  fi
  [ "$st" = 4 ] && break
  sleep 0.2
done
echo "  stages seen:$seen (gametime 1:$g1 2:$g2 3:$g3 4:$g4)"
check G-WD-2 "a player within 15 of O + 15 starts the sequence: Preparing, Raising, Summoning, Active" "$seen" '1 2 3 4$'
span() { [ -n "$1" ] && [ -n "$2" ] && echo $(( $2 - $1 )) || echo none; }
d=$(span "$g1" "$g2"); check G-WD-2 "Preparing lasts 70 ticks (+-20 poll slack: $d)" "$d" '^([5-8][0-9]|90)$'
d=$(span "$g2" "$g3"); check G-WD-3 "raising the obelisks lasts 14 x 15 = 210 ticks (+-20: $d)" "$d" '^(19[0-9]|2[0-2][0-9]|230)$'
d=$(span "$g3" "$g4"); check G-WD-4 "summoning lasts 50 ticks before the warden appears (+-20: $d)" "$d" '^([3-6][0-9]|70)$'
if [ $ok_order -ge 3 ] && [ -z "$bad_order" ]; then pass G-WD-3 "obelisks rise in order i = 0..13 ($ok_order samples)"
else fail G-WD-3 "obelisks rise in order i = 0..13" "ok $ok_order, bad:$bad_order"; fi
skip G-WD-5 "the summon roars (ticks 0, 20-22, 65-69 and at O + 80): sunrise-ctl has no sound log"

echo "== the warden and its crystals"
is "if entity @e[type=sunnyevolution:eclipse_warden,x=$OCX,y=$((OY + 80)),z=$OCZ,distance=..30]" \
  && pass G-WD-6 "the warden appears at O + 80" || fail G-WD-6 "the warden appears at O + 80" "none within 30 of O + 80"
q "gamemode spectator"
q "tp @s $OCX $((OY + 70)) $(python -c "print($OZ-40)")"
q "tp @s ~ ~ ~ facing entity $WSEL"
shotcheck G-WD-7 "the Eclipse Warden just after it appears (boss bar at the top)" warden-boss 0.3
check G-WD-6 "one warden" "$(res "execute if entity @e[type=sunnyevolution:eclipse_warden,x=$OCX,y=$OY,z=$OCZ,distance=..400]")" '^1$'
check G-ISL-5 "14 warden crystals" "$(res "execute if entity $CSEL")" '^14$'
ob=0; cr=0
for i in $(seq 0 13); do
  x=${PX[$i]}; z=${PZ[$i]}
  is "if block $x $PY $z sunnyevolution:charged_obsidian if block $x $((PY + 1)) $z minecraft:fire if block $((x + 2)) $PY $z minecraft:iron_bars if block $((x - 2)) $((PY + 3)) $((z + 2)) minecraft:iron_bars if block $x $((PY + 4)) $z minecraft:nether_brick_slab" && ob=$((ob + 1))
  is "if entity @e[type=sunnyevolution:warden_crystal,x=$(cx $i),y=$((PY + 1)),z=$(cz $i),distance=..1.5]" && cr=$((cr + 1))
done
check G-ISL-5 "each obelisk: charged_obsidian at P, fire above, iron-bar cage, nether-brick-slab roof ($ob of 14)" "$ob" '^14$'
check G-ISL-5 "each crystal at P + (0.5, 1, 0.5) (angle 0.45 i, 90 out, O + 40: $cr of 14)" "$cr" '^14$'
check G-WD-8 "full health 1000" "$(dv w_health)" '^1000$'
ph=$(dv w_phase); check G-WD-8 "the warden is in Start (phase 1)" "$ph" '^1$'
s1=$(dv w_shield); w 20; s2=$(dv w_shield)
if [ -n "$s2" ] && { fgt "$s2" "$s1" || [ "$s2" = 16000 ]; }; then pass G-WD-8 "its shield regenerates while crystals live ($s1 -> $s2)"
else fail G-WD-8 "its shield regenerates while crystals live" "$s1 -> $s2"; fi
check G-WD-9 "boss bar $BAR is visible" "$(res "bossbar get $BAR visible")" '^1$'
check G-WD-9 "the player sees the boss bar" "$(res "bossbar get $BAR players")" '^[1-9]'
check G-WD-9 "boss bar value = health fraction x 1000" "$(res "bossbar get $BAR value")" '^1000$'
st=$(ctl state | tr -d '\r')
if echo "$st" | grep -qi 'boss'; then check G-WD-9 "state shows the warden's boss bar" "$st" '[Ee]clipse[ _.][Ww]arden'
else skip G-WD-9 "state lists no boss bars (checked with /bossbar instead)"; fi

echo "== crystal hits (09 \"Warden crystals\")"
q "item replace entity @s hotbar.0 with sunnyevolution:eclipse_sword"
q "item replace entity @s hotbar.1 with minecraft:air"
# Stand inside crystal i (feet on its charged obsidian, eye inside its 2 x 3 box: the crosshair picks it at distance 0).
hit_crystal() {
  q "gamemode creative"; ctl select "$2" > /dev/null; w 15
  q "tp @s $(cx $1) $((PY + 1)) $(cz $1) 0 0"; w 4
  HIT=$(ctl attack 2>&1 | tr -d '\r' | head -c 200); w 3
  q "tp @s $plat 0 0"
}
c_sh() { dv "c_shield[$1]"; }
c_un() { dv "c_unstable[$1]"; }
c_al() { dv "c_alive[$1]"; }
hit_crystal 0 2; w 25          # empty hand: not eclipse tier
check G-WD-10 "a plain hit on a stable crystal does nothing (shield 512)" "$(c_sh 0) $(c_un 0)" '^512 0$'
hit_crystal 0 1; w 25          # eclipse sword
u=$(c_un 0); sa=$(c_sh 0)
check G-WD-11 "an eclipse_sword hit makes the crystal unstable (~200 ticks left: $u)" "$u" '^(1[5-9][0-9]|200)$'
if [ -n "$sa" ] && [ "$sa" -lt 512 ]; then pass G-WD-11 "the eclipse hit counts fully (shield 512 -> $sa)"; else fail G-WD-11 "the eclipse hit counts fully" "shield $sa ($HIT)"; fi
hit_crystal 0 2; w 25
sb=$(c_sh 0)
if [ -n "$sb" ] && [ -n "$sa" ] && [ "$sb" -lt "$sa" ]; then pass G-WD-12 "an unstable crystal takes a plain hit fully ($sa -> $sb)"; else fail G-WD-12 "an unstable crystal takes a plain hit fully" "$sa -> $sb ($HIT)"; fi
q "gamemode spectator"
q "tp @s $(python -c "import math;a=0;print(${PX[0]}+0.5-8*math.sin(a), $((PY + 3)), ${PZ[0]}+0.5-8*math.cos(a))") facing $(cx 0) $((PY + 2)) $(cz 0)"; w 5
shotcheck T-VIS-6 "unstable crystal 0: no steady beam, firework flicker" crystal-unstable 0.5
q "tp @s $(python -c "import math;a=0.9;print(${PX[2]}+0.5-8*math.sin(a), $((PY + 3)), ${PZ[2]}+0.5-8*math.cos(a))") facing $(cx 2) $((PY + 2)) $(cz 2)"; w 5
shotcheck T-VIS-6 "stable crystal 2: red shield ripple" crystal-stable 0.5

echo "== warden hits while crystals live"
# Onto the warden's position, facing along its heading (~180 = the head side, 09 "Heading"; ~0 the tail side).
hit_warden() {
  q "gamemode creative"
  q "execute at $WSEL rotated as $WSEL run tp @s ~ ~0.5 ~ ~$1 0"
  HIT=$(ctl attack 2>&1 | tr -d '\r' | head -c 200)
}
ctl select 2 > /dev/null; w 10
landed=0; h0=$(dv w_health)
for n in 1 2 3 4 5 6; do
  [ "$(dv w_phase)" = 1 ] || { w 10; continue; }
  a0=$(dv w_aggr)
  hit_warden $([ $((n % 2)) = 1 ] && echo 180 || echo 0)
  q "tp @s $plat 0 0"; w 25
  a1=$(dv w_aggr)
  if [ -n "$a1" ] && [ "$a1" -gt $(( ${a0:-0} + 150 )) ]; then landed=1; break; fi
done
if [ $landed = 1 ]; then
  pass G-WD-13 "a hit on the warden in Start raises its aggression by 240 (${a0:-0} -> $a1)"
  check G-WD-13 "while crystals live the hit is blocked (health $h0 -> 1000)" "$(dv w_health)" '^1000$'
else
  skip G-WD-13 "no hit landed on the moving warden in 6 tries (aggression ${a0:-?} -> ${a1:-?}; $HIT)"
fi

echo "== breaking crystals (09: lower protection)"
q "attribute @s minecraft:attack_damage base set 2048"
hit_crystal 1 1; w 25
check G-WD-14 "a 2048 eclipse hit destroys crystal 1 (alive 0)" "$(c_al 1)" '^0$'
is "unless entity @e[type=sunnyevolution:warden_crystal,x=$(cx 1),y=$((PY + 1)),z=$(cz 1),distance=..3]" \
  && pass G-WD-14 "crystal 1 is gone" || fail G-WD-14 "crystal 1 is gone" "still there"
check G-WD-14 "13 crystals left" "$(res "execute if entity $CSEL")" '^13$'
left=13
for i in 0 2 3 4 5 6 7 8 9 10 11 12 13; do
  [ "$(el)" -gt 175 ] && break
  hit_crystal $i 1
  is "if entity @e[type=sunnyevolution:warden_crystal,x=$(cx $i),y=$((PY + 1)),z=$(cz $i),distance=..3]" || left=$((left - 1))
done
w 25
alive=0; for i in $(seq 0 13); do [ "$(c_al $i)" = 0 ] || alive=$((alive + 1)); done
if [ $left -gt 0 ]; then
  fail G-WD-14 "every crystal breaks the same way" "$left left after the time cap ($(el) s), saved alive $alive"
else
  check G-WD-14 "every crystal broken (saved alive: $alive)" "$alive" '^0$'
  s1=$(dv w_shield); w 40; s2=$(dv w_shield)
  check G-WD-15 "without crystals the warden's shield stops regenerating ($s1 -> $s2)" "$s1" "^$s2$"
  landed=0
  for n in 1 2 3 4 5 6; do
    [ "$(el)" -gt 205 ] && break
    hit_warden $([ $((n % 2)) = 1 ] && echo 180 || echo 0)
    q "tp @s $plat 0 0"; w 25
    s3=$(dv w_shield)
    if [ -n "$s3" ] && [ -n "$s2" ] && [ "$s3" -lt "$s2" ]; then landed=1; break; fi
  done
  if [ $landed = 1 ]; then
    pass G-WD-15 "a hit now goes into the shield (capped 500: $s2 -> $s3)"
    check G-WD-15 "the shield absorbs it: health stays 1000" "$(dv w_health)" '^1000$'
  else
    skip G-WD-15 "no hit landed on the moving warden (shield $s2 -> ${s3:-?}; $HIT)"
  fi
fi
skip G-WD-16 "kill path (death animation, XP 8 % x 24,000 every 5 ticks + 20 %, dragon death sound, drake_heart): the puppets take no /kill or /damage (warden.rs: only attack_entity and projectile_impact reach them) and the fight state lives in memory, not the NBT; a kill needs a full 16,000 shield at 500 a hit plus 10 head hits of 100 on a 34 block/s flier"

echo "== the eclipse crystal while the warden lives (09 \"Eclipse crystal block\")"
q "setblock $O minecraft:air"; w 5
is "if block $O sunnyevolution:eclipse_crystal" && pass G-WD-17 "broken before the defeat, the crystal puts itself back" \
  || fail G-WD-17 "broken before the defeat, the crystal puts itself back" "$(bs $O)"
check G-WD-17 "with its fight (stage 4, Active)" "$(dv stage)" '^4$'

echo "  skipped $SKIP"
summary
