#!/bin/bash
# Eclipse Warden: one full fight to the defeat in one run (spec 09 "Eclipse crystal block", "Warden crystals", "The
# warden", "The fight", "Damage types"; 14 "Eclipse Warden fight"; 01 "Dust shower", "eclipse_shard").
#   bash tools/ingame/features_c_warden.sh
# Order: summoning on peaceful -> lost-warden rescue (the warden removed, 1200 ticks; the rest of the wait passed with
# the vanilla /tick sprint) with the damage-type and crystal checks done while it is gone -> crystal put-back, shield ripple and healing beam -> attack phases (survival player in
# a barrier box on easy, the warden provoked through a crystal hit) -> every crystal broken -> the kill (server ticks
# frozen with the vanilla /tick command so each hit lands where the warden is; /tick step lets the 5-tick hit cooldown
# pass) -> death animation -> defeat (XP, dust, drake heart, boss bar) -> the eclipse crystal mined by a survival player (5 shards, blast).
# Needs a fresh world (the isle at (10000, 80, 0) unfought); about 5 to 6 minutes. The phases are a random weighted
# pick, so the phase list (and which phase pictures exist) differs from run to run; missing ones print SKIP.
# The fight uses only player hits (an eclipse sword, /attribute attack_damage 2048) and vanilla commands; nothing in the
# mod is test-only. The isle is (10000, 80, 0) when untouched, else a fresh grid point.
# Ids: G-CW-<n> (checks of this script; the PARITY.md row each one serves is named in its text).
export MSYS_NO_PATHCONV=1
cd "$(dirname "$0")"
. ./features_lib.sh

SKIP=0
skip() { SKIP=$((SKIP + 1)); echo "SKIP $1 $2"; }
el() { echo $(( $(date +%s) - T0 )); }
is() { local r; r=$(res "execute $1 run time query gametime"); [ -n "$r" ] && [ "$r" != 0 ]; }
gt() { res "time query gametime"; }
cnt() { local r; r=$(res "execute if entity $1"); echo "${r:-0}"; }
hp() { res "data get entity @s Health 100"; }
absorb() { res "data get entity @s AbsorptionAmount 100"; }
near() { python -c "import sys; sys.exit(0 if abs(float('${1:-nan}' or 'nan') - float('$2')) <= ${3:-1} else 1)" 2>/dev/null; }
# minus A B: A - B x 100 (healths are read x 100)
minus() { python -c "print(int('${1:-0}' or 0) - int(round($2 * 100)))"; }
# Creative flight (double jump): a hovering player stays where /tp puts it (frozen server ticks do not stop the
# client's own fall).
flying() { ctl state | python -c "import sys,json; print(json.load(sys.stdin).get('player',{}).get('flying'))"; }
fly() { [ "$(flying)" = True ] && return; ctl key space down > /dev/null; ctl key space up > /dev/null; ctl key space down > /dev/null; ctl key space up > /dev/null; }
NOISY=$(date +%s)
quiet() { local d=$(( 11 - ($(date +%s) - NOISY) )); [ $d -gt 0 ] && sleep $d; }
# Back to the safe state mid-run without safe_world's commands that fail in the End (they print red chat lines).
# The HUD (F1) stays hidden for every picture: no chat lines, hearts or tutorial toast in them.
HUD=1
hud_off() { [ $HUD = 1 ] && { ctl key f1 down > /dev/null; ctl key f1 up > /dev/null; HUD=0; }; }
hud_on() { [ $HUD = 0 ] && { ctl key f1 down > /dev/null; ctl key f1 up > /dev/null; HUD=1; }; }
calm() {
  q "effect clear @s"
  for e in "resistance 900 4" "instant_health 1 4" "saturation 900 4"; do q "effect give @s minecraft:${e%% *} ${e#* } true"; done
  q "gamemode creative"
}

cleanup() {
  hud_on
  q "tick unfreeze"
  q "tick rate 20"
  q "attribute @s minecraft:attack_damage base set 1"
  q "attribute @s minecraft:max_health base set 20"
  q "execute in minecraft:the_end run forceload remove all"
  q "difficulty peaceful"
  q "gamemode creative"
  q "clear @s"
  q "gamerule mob_griefing true"
  q "gamerule natural_health_regeneration true"
  q "gamerule send_command_feedback true"
  q "execute in minecraft:overworld run tp @s 0.5 110 0.5"
}
trap cleanup EXIT

ctl wait-ready > /dev/null 2>&1
safe_world
ctl options-set tutorialStep none > /dev/null 2>&1
q "clear @s"
q "xp set @s 0 levels"; q "xp set @s 0 points"
q "attribute @s minecraft:attack_damage base set 1"
q "gamerule send_command_feedback false"
# Laser and wither explosions then break no blocks (the warden's own power-8 bursts above O + 20 still do, 09).
q "gamerule mob_griefing false"

# Vanilla /tick (freeze, step, query): used for the kill and the death-animation pictures.
q "tick unfreeze"
g1=$(gt); q "tick freeze"; sleep 1; g2=$(gt); sleep 1.5; g3=$(gt)
FROZEN_OK=0
[ -n "$g2" ] && [ "$g2" = "$g3" ] && FROZEN_OK=1
q "tick unfreeze"
echo "  /tick freeze works: $FROZEN_OK (gametime $g1 $g2 $g3)"
# step N: run N ticks while frozen and wait until they ran (or 2 s per 20 ticks passed).
step() {
  local a b n=0; a=$(gt); q "tick step $1"
  while [ $n -lt $(( $1 / 2 + 20 )) ]; do b=$(gt); [ -n "$b" ] && [ -n "$a" ] && [ $((b - a)) -ge "$1" ] && return 0; sleep 0.1; n=$((n + 1)); done
}

# ---- the isle -----------------------------------------------------------------------------------------------------
q "execute in minecraft:the_end run forceload add 10000 0"
for n in $(seq 1 60); do is "in minecraft:the_end if block 10000 80 0 sunnyevolution:eclipse_crystal" && break; sleep 1; done
st0=$(res "execute in minecraft:the_end run data get block 10000 80 0 stage")
if is "in minecraft:the_end if block 10000 80 0 sunnyevolution:eclipse_crystal" && [ "${st0:-0}" = 0 ]; then
  OX=10000; OZ=0
else
  q "execute in minecraft:the_end run forceload remove 10000 0"
  OX=$(( (3 + $(date +%s) / 60 % 60) * 10000 )); OZ=$(( (2 + $(date +%s) / 3600 % 40) * 10000 ))
  echo "  (10000, 80, 0) was fought before (stage ${st0:-none}): using the fresh isle at ($OX, 80, $OZ)"
  q "execute in minecraft:the_end run forceload add $OX $OZ"
fi
OY=80; O="$OX $OY $OZ"
dv() { res "data get block $O $1"; }
read -r -a PX <<< "$(python -c "import math;print(' '.join(str($OX+int(math.sin(i*0.45)*90)) for i in range(14)))")"
read -r -a PZ <<< "$(python -c "import math;print(' '.join(str($OZ+int(math.cos(i*0.45)*90)) for i in range(14)))")"
PY=$((OY + 40))
cx() { python -c "print(${PX[$1]}+0.5)"; }
cz() { python -c "print(${PZ[$1]}+0.5)"; }
OCX=$(python -c "print($OX+0.5)"); OCZ=$(python -c "print($OZ+0.5)")
CSEL="@e[type=sunnyevolution:warden_crystal,x=$OCX,y=$OY,z=$OCZ,distance=..200]"
WALL="@e[type=sunnyevolution:eclipse_warden,x=$OCX,y=$OY,z=$OCZ,distance=..400]"
WSEL="@e[type=sunnyevolution:eclipse_warden,x=$OCX,y=$OY,z=$OCZ,distance=..400,limit=1]"
BAR="sunnyevolution:eclipse_warden_${OX}_${OZ}"
plat="$OCX $((OY + 20)) $OCZ"
q "gamemode spectator"
q "execute in minecraft:the_end run tp @s $OCX 150 $(python -c "print($OZ-150)") facing $OCX $OY $OCZ"
ctl wait-ready > /dev/null 2>&1
for n in $(seq 1 25); do is "if block $O sunnyevolution:eclipse_crystal" && break; sleep 1; done
is "if block $O sunnyevolution:eclipse_crystal" || { fail G-CW-0 "the isle's eclipse crystal at ($O)" "$(bs $O)"; echo "  skipped $SKIP"; summary; exit 1; }

# A survival test spot well away from the warden's path (circle radius 70 at O + 40..60, O + 48, O + 80): the glass
# platform at O + 20 over the core chamber.
q "setblock $OX $((OY + 19)) $OZ minecraft:glass"

echo "== summoning on peaceful (09 \"Fight start\") ($(el) s)"
q "gamemode creative"
q "tp @s $plat 0 0"
seen=""; prev=-1
ts=$(date +%s)
while [ $(( $(date +%s) - ts )) -lt 45 ]; do
  st=$(dv stage)
  [ "$st" != "$prev" ] && { seen="$seen $st"; prev=$st; }
  [ "$st" = 4 ] && break
  sleep 0.3
done
check G-CW-1 "on peaceful the summoning runs to the end: stages$seen (09 summoning; peaceful fight)" "$seen" '4$'
for n in $(seq 1 20); do [ "$(cnt "$WALL")" = 1 ] && break; sleep 0.25; done
ph=$(dv w_phase)
check G-CW-2 "the new warden is in Start (1), never Hover (0): Hover is only its state before the manager puts it in Start (row 'Phase: Hover'; phase $ph)" "$ph" '^1$'
wxz() { echo "$(dv w_x) 0 $(dv w_z)"; }   # the saved position (every 20 ticks)
w 2; p1=$(wxz); w 40; p2=$(wxz)
d=$(dist "${p1:-0 0 0}" "${p2:-0 0 0}")
if fgt "$d" 5; then pass G-CW-3 "on peaceful the warden flies (Start circling: moved $d blocks in 40 ticks)"; else fail G-CW-3 "on peaceful the warden flies" "moved $d"; fi
skip G-CW-4 "Hover itself (hangs where it began, climb 1): the warden enters Start in the tick it is made (warden_ai Brain::new), so no game state shows Hover"
q "tp @s $plat 0 0"

echo "== lost-warden rescue (09 \"During the fight\", Q32: 1200 ticks) ($(el) s)"
q "kill $WALL"
k0=$(gt)
sleep 2
check G-CW-5 "/kill removes the warden puppet (no warden 2 s later)" "$(cnt "$WALL")" '^0$'
check G-CW-5 "the fight is still active (stage 4) without its warden" "$(dv stage)" '^4$'
un=$(dv w_unreported)
if [ -n "$un" ] && [ "$un" -gt 0 ]; then pass G-CW-5 "the manager counts ticks without a warden report ($un)"; else fail G-CW-5 "the manager counts ticks without a warden report" "w_unreported '$un'"; fi

# -- while the warden is gone: damage types (09 "Damage types and how protection applies") on the glass platform.
echo "== damage types (survival, resistance V, diamond armour) ($(el) s)"
q "tp @s $plat 0 0"
q "gamemode survival"
q "effect clear @s"
q "effect give @s minecraft:resistance 300 4 true"
for s in head:diamond_helmet chest:diamond_chestplate legs:diamond_leggings feet:diamond_boots; do q "item replace entity @s armor.${s%%:*} with minecraft:${s#*:}"; done
heal() { q "effect give @s minecraft:instant_health 1 4 true"; w 3; }
q "gamerule natural_health_regeneration false"   # else saturation heals between the readings
q "difficulty normal"; heal
h0=$(hp)
q "damage @s 4 minecraft:generic"; w 1; h1=$(hp)
q "damage @s 4 sunnyevolution:warden"; h2=$(hp)
q "damage @s 4 sunnyevolution:warden"; h3=$(hp)
echo "  (healths x 100) normal: health $h0, after generic 4 $h1, warden 4 $h2, warden 4 again $h3"
if near "$h1" "$h0"; then pass G-CW-6 "(control) vanilla generic 4 does nothing through resistance V ($h0 -> $h1)"; else fail G-CW-6 "(control) generic damage blocked by resistance V" "$h0 -> $h1"; fi
if near "$h2" "$(minus "$h1" 4)"; then pass G-CW-6 "warden 4 lands fully through diamond armour, resistance V and the hurt cooldown of the generic hit ($h1 -> $h2)"
else fail G-CW-6 "warden damage ignores armour, resistance and the hurt cooldown" "$h1 -> $h2 (expected -4)"; fi
if near "$h3" "$(minus "$h2" 4)"; then pass G-CW-6 "a second warden 4 at once also lands (bypasses the hurt cooldown: $h2 -> $h3)"
else fail G-CW-6 "a second warden hit at once also lands" "$h2 -> $h3"; fi
heal; q "difficulty easy"; heal; a=$(hp)
q "damage @s 10 sunnyevolution:warden_laser"; b=$(hp)
if near "$b" "$(minus "$a" 6)"; then pass G-CW-7 "warden_laser scales by difficulty: easy 10 -> min(10/2 + 1, 10) = 6 ($a -> $b)"
else fail G-CW-7 "warden_laser on easy deals min(10/2 + 1, 10) = 6" "$a -> $b"; fi
heal; q "damage @s 4 sunnyevolution:implosion"; a2=$(hp)
if near "$a2" "$(minus "$a" 4)"; then pass G-CW-7 "implosion never scales (easy 4 -> 4: $a -> $a2) and passes resistance V"
else fail G-CW-7 "implosion: easy 4 -> 4 through resistance V" "$a -> $a2"; fi
heal; q "difficulty hard"; heal; a=$(hp)
q "damage @s 4 sunnyevolution:warden_projectile"; b=$(hp)
if near "$b" "$(minus "$a" 6)"; then pass G-CW-7 "warden_projectile on hard: 4 x 1.5 = 6 ($a -> $b)"
else fail G-CW-7 "warden_projectile on hard deals 4 x 1.5 = 6" "$a -> $b"; fi
q "difficulty normal"; heal
q "effect give @s minecraft:absorption 60 0 true"; w 2
a=$(hp); ab=$(absorb)
q "damage @s 3 sunnyevolution:warden"; b=$(hp); ab2=$(absorb)
if near "$b" "$a" && near "$ab2" "$(minus "$ab" 3)"; then pass G-CW-8 "absorption soaks warden damage first (absorption $ab -> $ab2, health $a -> $b)"
else fail G-CW-8 "absorption soaks warden damage" "absorption $ab -> $ab2, health $a -> $b"; fi
q "effect clear @s"; q "clear @s"
q "gamerule natural_health_regeneration true"
q "difficulty peaceful"
calm
q "tp @s $plat 0 0"

# -- still waiting: the crystals (09 "Warden crystals", 14 "Recharge pulse").
echo "== crystal hits while the warden is gone ($(el) s)"
q "item replace entity @s hotbar.0 with sunnyevolution:eclipse_sword"
q "item replace entity @s hotbar.1 with minecraft:air"
hit_crystal() {
  q "gamemode creative"; ctl select "$2" > /dev/null; w 15
  q "tp @s $(cx $1) $((PY + 1)) $(cz $1) 0 0"; w 4
  HIT=$(ctl attack 2>&1 | tr -d '\r' | head -c 200); w 3
  q "tp @s $plat 0 0"
}
c_sh() { dv "c_shield[$1]"; }
c_un() { dv "c_unstable[$1]"; }
c_al() { dv "c_alive[$1]"; }
view_crystal() {  # spectator 16 blocks to the side of crystal $1, looking at a point 6 blocks along its beam to the centre
  q "gamemode spectator"
  q "tp @s $(python -c "import math;a=$1*0.45;print(${PX[$1]}+0.5+16*math.cos(a), $((PY + 3)), ${PZ[$1]}+0.5-16*math.sin(a))") facing $(python -c "import math;a=$1*0.45;print(${PX[$1]}+0.5-6*math.sin(a), $((PY - 1)), ${PZ[$1]}+0.5-6*math.cos(a))")"
}
q "attribute @s minecraft:attack_damage base set 100"
hud_off
hit_crystal 3 2
check G-CW-9 "a plain 100 hit on stable crystal 3 deals nothing (shield 512, stable)" "$(c_sh 3) $(c_un 3)" '^512 0$'
view_crystal 3; shot cw-crystal-pulse-on-hit 0.2
echo "  (judge cw-crystal-pulse-on-hit.png by eye: the plain hit plays crystal 3's recharge pulse, a fading beam to the arena centre)"
# Crystal 2: an eclipse hit of 100 -> shield 412, unstable 200 ticks; then stable and recharging 512/1200 per tick.
hit_crystal 2 1
s=$(c_sh 2); u=$(c_un 2)
check G-CW-10 "an eclipse hit (attack 100 + the sword's own damage) on stable crystal 2 counts fully and makes it unstable (shield 512 -> $s, ~200 ticks left: $u)" "$s $u" '^(3[0-9][0-9]|4[01][0-9]) (1[6-9][0-9]|200)$'
gh=$(gt)
for n in $(seq 1 30); do [ "$(c_un 2)" = 0 ] && break; sleep 0.5; done
w 20
r1=$(c_sh 2); w 40; r2=$(c_sh 2)
if [ -n "$r1" ] && [ -n "$r2" ] && [ "$r2" -gt "$r1" ] && [ "$r2" -lt 512 ]; then
  pass G-CW-11 "once stable again crystal 2 recharges (+512/1200 per tick: $r1 -> $r2 in 40 ticks; row 'Recharge pulses')"
else fail G-CW-11 "crystal 2 recharges once stable" "$r1 -> $r2 (unstable $(c_un 2))"; fi
view_crystal 2
shot cw-crystal-recharge-1 0.3; shot cw-crystal-recharge-2 0.5
pass G-CW-11 "recharge pulse pictures (visual: cw-crystal-recharge-1/2.png, judge by eye: every 20 ticks a beam to the arena centre fades in and out)"

# -- the rescue itself.
q "gamemode creative"; q "tp @s $plat 0 0"
# Vanilla /tick sprint runs the rest of the wait as fast as the server can, stopping 30 ticks short of the rescue.
left=$(( 1170 - $(gt) + k0 ))
[ $left -gt 20 ] && { q "tick sprint $left"; echo "  /tick sprint $left (to gametime $((k0 + 1170)))"; }
k1=""
while [ $(( $(gt) - k0 )) -lt 1500 ]; do
  [ "$(cnt "$WALL")" = 1 ] && { k1=$(gt); break; }
  sleep 0.5
done
if [ -n "$k1" ]; then
  d=$((k1 - k0))
  check G-CW-12 "a fresh warden comes back 1200 ticks after the loss (+-40 poll and kill slack: $d ticks; row 'Lost-warden rescue')" "$d" '^(11[6-9][0-9]|12[0-3][0-9]|1240)$'
  is "if entity @e[type=sunnyevolution:eclipse_warden,x=$OCX,y=$((OY + 80)),z=$OCZ,distance=..30]" && pass G-CW-12 "it appears at O + 80" || fail G-CW-12 "it appears at O + 80" "not within 30 of O + 80"
  w 2
  check G-CW-12 "with full health and in Start" "$(dv w_health) $(dv w_phase)" '^1000 1$'
else
  fail G-CW-12 "a fresh warden comes back 1200 ticks after the loss" "none after 1500 ticks"
fi

echo "== the eclipse crystal while the warden lives (09 \"Eclipse crystal block\") ($(el) s)"
q "setblock $O minecraft:air"; w 3
is "if block $O sunnyevolution:eclipse_crystal" && pass G-CW-13 "/setblock air on the centre crystal: it puts itself back" || fail G-CW-13 "/setblock air on the centre crystal: it puts itself back" "$(bs $O)"
w 20
check G-CW-13 "the fight carries on: stage 4, one warden, health $(dv w_health)" "$(dv stage) $(cnt "$WALL")" '^4 1$'
q "tp @s $((OX + 3)).5 $((OY - 1)) $OCZ facing $OCX $OY.5 $OCZ"
q "setblock $((OX + 3)) $((OY - 2)) $OZ minecraft:barrier"; w 5
ctl mouse left click > /dev/null; w 5
is "if block $O sunnyevolution:eclipse_crystal" && pass G-CW-13 "a creative break: it puts itself back" || fail G-CW-13 "a creative break: it puts itself back" "$(bs $O)"
w 20
check G-CW-13 "and the fight carries on (stage 4, one warden)" "$(dv stage) $(cnt "$WALL")" '^4 1$'
q "setblock $((OX + 3)) $((OY - 2)) $OZ minecraft:air"

echo "== the warden's look with its crystals (14 shield ripple, healing beam) ($(el) s)"
for n in $(seq 1 20); do s=$(dv w_shield); [ "${s:-0}" -ge 15000 ] && break; sleep 0.5; done
q "gamemode spectator"
[ $FROZEN_OK = 1 ] && q "tick freeze"
q "execute at $WSEL run tp @s ~-24 ~6 ~-24 facing entity $WSEL"
shotcheck G-CW-14 "warden with a full shield ($(dv w_shield)): red shield ripple (row 'Warden shield ripple')" cw-warden-shield 0.6
q "execute at $WSEL run tp @s ~ ~45 ~ facing entity $WSEL"
shotcheck G-CW-15 "warden from above: healing beam from 2 above it to the nearest crystal (row 'Recharge pulses and healing beam')" cw-warden-healbeam 0.6
[ $FROZEN_OK = 1 ] && q "tick unfreeze"
skip G-CW-15 "healing in numbers (+1 health every 10 ticks with a healer): health only drops once every crystal is gone, and then no healer is left (09), so the heal can never show"

# ---- attack phases ------------------------------------------------------------------------------------------------
echo "== attack phases (survival player in a barrier box on easy) ($(el) s)"
# The box: 7 x 7 x 7 inside, barrier all round (blast-proof, dragon-immune: no eating; the beam and the bursts stop at
# it, 3 blocks from the player, so the beam and its blasts are in view).
BX=$OX; BY=$((OY + 56)); BZ=$((OZ + 30))
q "fill $((BX - 4)) $((BY - 1)) $((BZ - 4)) $((BX + 4)) $((BY + 7)) $((BZ + 4)) minecraft:barrier hollow"
box() { q "tp @s $BX.5 $BY $BZ.5"; q "tp @s ~ ~ ~ facing entity $WSEL"; }
q "gamemode survival"
q "effect clear @s"
q "attribute @s minecraft:max_health base set 1024"
q "effect give @s minecraft:resistance 900 4 true"
q "effect give @s minecraft:regeneration 900 9 true"
q "effect give @s minecraft:instant_health 1 8 true"
q "effect give @s minecraft:saturation 900 4 true"
q "effect give @s minecraft:fire_resistance 900 0 true"
box
q "difficulty easy"
NOISY=$(date +%s)
names=(Hover Start Approach CoverFire Bombard Charge Laser GroundEffect AerialBombard Dying)
PROV=(4 5 6 7 8)
np=0
provoke() {  # an eclipse 250 hit on a fresh crystal while in Start: aggression +2400 (aggressive weights), clock full
  local i=${PROV[$np]}; np=$((np + 1))
  q "attribute @s minecraft:attack_damage base set 250"
  ctl select 1 > /dev/null; w 12
  q "tp @s $(cx $i) $((PY + 1)) $(cz $i) 0 0"; w 3
  ctl attack > /dev/null
  box
  echo "  provoked through crystal $i at $(el) s (its shield $(c_sh $i))"
}
declare -A T; declare -A SH
phases=""; last=-1; laser_done=0; impacts=0; min_hp=1024; lastprov=-99999
shoot() { [ -n "${SH[$1]}" ] && return; SH[$1]=1; q "tp @s ~ ~ ~ facing entity $WSEL"; shot "$1" 0.1; }
# The beam ends at the player, so from the player's eyes it is seen end-on. Third-person back view (F5) with the
# player turned 40 degrees off the warden puts the camera 4 blocks off the beam line: the beam crosses the picture.
f5() { ctl key f5 down > /dev/null; ctl key f5 up > /dev/null; }
shoot_off() { [ -n "${SH[$1]}" ] && return; SH[$1]=1; q "tp @s ~ ~ ~ facing entity $WSEL"; q "tp @s ~ ~ ~ ~40 ~"; f5; shot "$1" 0.3; f5; f5; }
E_END=$(( $(el) + 100 ))
while :; do
  now=$(el)
  ph=$(dv w_phase); g=$(gt)
  [ -z "$ph" ] || [ -z "$g" ] && { sleep 0.3; continue; }
  if [ "$ph" != "$last" ]; then phases="$phases ${names[$ph]:-$ph}"; T[$ph]=$g; last=$ph; fi
  dt=$(( g - ${T[$ph]:-$g} ))
  case $ph in
    1) { [ $laser_done = 1 ] && [ $impacts -ge 1 ]; } && break
       [ $now -ge $E_END ] && break
       if [ $np -lt ${#PROV[@]} ] && [ $dt -ge 20 ] && [ $((g - lastprov)) -ge 120 ]; then provoke; lastprov=$(gt); fi ;;
    3) [ $dt -ge 10 ] && { shoot cw-impact-coverfire; impacts=1; } ;;
    4) [ $dt -ge 30 ] && { shoot cw-impact-bombard; impacts=1; } ;;
    5) [ $dt -ge 20 ] && shoot cw-charge-attack ;;
    6) [ $dt -ge 40 ] && shoot cw-laser-chargeup
       [ $dt -ge 150 ] && { shoot_off cw-laser-beam; laser_done=1; }
       [ $dt -ge 205 ] && shoot_off cw-laser-secondary ;;
    7) [ $dt -ge 50 ] && shoot cw-ground-chargeup
       q "kill @e[type=minecraft:wither,x=$OCX,y=$OY,z=$OCZ,distance=..400]" ;;
    8) [ $dt -ge 50 ] && shoot cw-aerial-chargeup
       [ $dt -ge 125 ] && { shoot cw-impact-aerial-1; impacts=1; }
       [ $dt -ge 165 ] && shoot cw-impact-aerial-2 ;;
  esac
  h=$(res "data get entity @s Health"); [ -n "$h" ] && [ "$h" -lt $min_hp ] && min_hp=$h
  # Hard stop (only Start is a safe place to leave survival: an aerial bombard without an attackable target never ends).
  [ $now -ge $((E_END + 60)) ] && [ "$ph" != 8 ] && break
  [ $now -ge $((E_END + 120)) ] && break
  sleep 0.25
done
echo "  phases seen:$phases (lowest health $min_hp of 1024; $(el) s)"
q "gamemode creative"; q "difficulty peaceful"
q "attribute @s minecraft:max_health base set 20"
calm
q "kill @e[type=minecraft:wither,x=$OCX,y=$OY,z=$OCZ,distance=..400]"
for p in Approach Laser AerialBombard GroundEffect Bombard Charge CoverFire; do
  if echo "$phases" | grep -qw "$p"; then pass G-CW-16 "phase $p seen in game"; else skip G-CW-16 "phase $p not chosen in this run (random weighted pick)"; fi
done
echo "$phases" | grep -qE 'Laser|AerialBombard|GroundEffect' && ! echo "$phases" | grep -qE 'Approach (Laser|AerialBombard|GroundEffect)' \
  && fail G-CW-16 "charged attacks start only through Approach" "$phases"
for f in cw-laser-chargeup:"charge-up: charging beam to the arena centre, red spiral orbs (row 'Warden charge-up, laser and impact effects')" \
         cw-laser-beam:"laser beam, third-person view 40 degrees off the beam: red spark particles from the head point to the box (obstructed: blasts at the barrier)" \
         cw-laser-secondary:"laser secondary: beam colour shifting to cyan-white" \
         cw-aerial-chargeup:"aerial bombard charge-up: charging beam, orbs, trap clouds, purple haze" \
         cw-ground-chargeup:"ground effect charge-up: charging beam, orbs, trap clouds" \
         cw-impact-coverfire:"cover fire impact bursts (orange spark balls + huge explosion)" \
         cw-impact-bombard:"bombard impact bursts" cw-impact-aerial-1:"aerial volley impact bursts on the box" \
         cw-impact-aerial-2:"aerial volley impact bursts (later)" cw-charge-attack:"charge (bite) run"; do
  n=${f%%:*}; t=${f#*:}
  [ -f "$OUT/$n.png" ] && pass G-CW-17 "$t (visual: $n.png, judge by eye)"
done
ls "$OUT"/cw-laser-beam.png > /dev/null 2>&1 || skip G-CW-17 "no laser beam picture (the laser was not chosen in this run)"
ls "$OUT"/cw-impact-*.png > /dev/null 2>&1 || skip G-CW-17 "no impact picture (no projectile phase in this run)"

# ---- every crystal broken ----------------------------------------------------------------------------------------
echo "== breaking every crystal ($(el) s)"
for n in $(seq 1 40); do ph=$(dv w_phase); [ "$ph" = 1 ] || [ "$ph" = 2 ] || [ "$ph" = 3 ] || [ "$ph" = 4 ] || [ "$ph" = 5 ] && break; sleep 0.5; done
q "attribute @s minecraft:attack_damage base set 2048"
q "gamemode creative"; ctl select 1 > /dev/null; w 15
for i in $(seq 0 13); do
  [ "$(c_al $i)" = 0 ] && continue
  q "tp @s $(cx $i) $((PY + 1)) $(cz $i) 0 0"; w 4
  ctl attack > /dev/null; w 6
done
w 10
alive=0; for i in $(seq 0 13); do [ "$(c_al $i)" = 0 ] || alive=$((alive + 1)); done
check G-CW-18 "every crystal broken (saved alive: $alive, entities $(cnt "$CSEL"))" "$alive $(cnt "$CSEL")" '^0 0$'
s1=$(dv w_shield); w 40; s2=$(dv w_shield)
check G-CW-18 "without crystals the shield stops regenerating ($s1 -> $s2)" "$s1" "^$s2$"
q "tp @s $plat 0 0"
q "kill @e[type=minecraft:item,x=$OCX,y=$OY,z=$OCZ,distance=..300]"
q "xp set @s 0 levels"; q "xp set @s 0 points"

# ---- the kill -----------------------------------------------------------------------------------------------------
echo "== the kill (head hits; ticks frozen: $FROZEN_OK) ($(el) s)"
hits=0; killed=0
# The eye inside the head box (1 x 1, its centre 6.5 ahead of W along the facing (sin h, -cos h), 2.5 up, 1.5 while
# stationary): the ray meets the head at distance 0 whatever the look (warden_ai part_hit), and the eye is inside the
# 16 x 8 puppet, so the crosshair picks it.
aim() { q "execute at $WSEL rotated as $WSEL positioned ^ ^ ^-6.5 run tp @s ~ ~$(python -c "print($1-1.62)") ~ ~ 0"; }
# The glass at O + 19 goes, so a falling drake heart would show (09: no gravity).
q "setblock $OX $((OY + 19)) $OZ minecraft:air"
q "gamemode creative"; q "tp @s $OCX $((OY + 60)) $OCZ"; w 5; fly; w 5
[ $FROZEN_OK = 1 ] && q "tick freeze"
KILL_END=$(( $(el) + 150 ))
while [ $(el) -lt $KILL_END ]; do
  ph=$(dv w_phase); hy=2.5
  case $ph in 6|7|8|0) hy=1.5;; esac
  if [ "$(dv w_dying)" = 1 ] || [ "$(dv w_death)" -ge 0 ] 2>/dev/null; then killed=1; break; fi
  if [ "$ph" = 7 ] || [ "$ph" = 8 ]; then [ $FROZEN_OK = 1 ] && step 20 || sleep 1; continue; fi
  aim $hy
  sleep 0.35
  r=$(ctl attack 2>&1 | tr -d '\r' | head -c 160); hits=$((hits + 1))
  [ $hits -le 2 ] && echo "  attack reply: $r"
  [ $FROZEN_OK = 1 ] && step 6 || sleep 0.3
  [ $((hits % 10)) = 0 ] && echo "  $hits hits: shield $(dv w_shield), health $(dv w_health), phase $(dv w_phase) ($(el) s)"
done
[ "$(dv w_dying)" = 1 ] || [ "$(dv w_death)" -ge 0 ] 2>/dev/null && killed=1
echo "  after $hits attacks: shield $(dv w_shield), health $(dv w_health), dying $(dv w_dying), death tick $(dv w_death)"
if [ $killed = 1 ]; then pass G-CW-19 "player hits bring the warden down (shield, then health; $hits attacks)"
else fail G-CW-19 "player hits bring the warden down" "after $hits attacks: shield $(dv w_shield), health $(dv w_health)"; fi

echo "== death animation (09 \"Death\", 14 \"Death animation\") ($(el) s)"
dying_seen=$(dv w_dying)
q "gamemode spectator"
if [ $killed = 1 ]; then
  if [ $FROZEN_OK = 1 ]; then
    for n in $(seq 1 40); do [ "$(dv w_death)" -ge 0 ] 2>/dev/null && break; step 10; done
  else
    for n in $(seq 1 40); do [ "$(dv w_death)" -ge 0 ] 2>/dev/null && break; sleep 0.5; done
  fi
  dt0=$(dv w_death); dg=$(gt)
  echo "  death animation from death tick $dt0 (dying flight before it: $dying_seen)"
  wy() { q "execute at $WSEL run tp @s ~ ~ ~"; pos | awk '{print $2 * 10}'; }
  y0=$(wy)
  if [ $FROZEN_OK = 1 ]; then
    step $(( 120 - ${dt0:-0} > 1 ? 120 - ${dt0:-0} : 1 ))
    q "execute at $WSEL run tp @s ~30 ~8 ~30 facing entity $WSEL"; sleep 0.8
    shotcheck G-CW-20 "death tick ~120: dissolving body, red light rays (row 'Warden death animation')" cw-death-rays-120 0.3
    y1=$(wy)
    step 50
    q "execute at $WSEL run tp @s ~30 ~8 ~30 facing entity $WSEL"; sleep 0.8
    shotcheck G-CW-20 "death tick ~170: more and longer rays, explosion particles" cw-death-rays-170 0.3
    step 18
    q "execute at $WSEL run tp @s ~30 ~8 ~30 facing entity $WSEL"; sleep 0.5
    shotcheck G-CW-20 "death tick ~188: rays fading (z > 0), huge explosion emitters" cw-death-rays-188 0.3
    q "tick unfreeze"
  else
    sleep 5; q "execute at $WSEL run tp @s ~30 ~8 ~30 facing entity $WSEL"; y1=$(wy)
    shotcheck G-CW-20 "death animation: rays" cw-death-rays 0.3
  fi
  if [ -n "$y0" ] && [ -n "$y1" ]; then
    r=$(python -c "print(round((float('$y1')-float('$y0'))/10,1))")
    check G-CW-20 "the body rises 0.1 block per tick while dying (~120 ticks: +$r)" "$r" '^(1[0-3]|9)\.[0-9]$'
  fi
else
  q "tick unfreeze"
  skip G-CW-20 "no death animation (not killed)"
fi

echo "== the defeat (09 \"Defeat\", 01 dust shower) ($(el) s)"
# A spectator high above (picks nothing up) until the dust has been counted.
q "gamemode spectator"
q "tp @s $OCX $((OY + 70)) $((OZ + 20)).5"
df=""; for n in $(seq 1 40); do df=$(dv defeated); [ "$df" = 1 ] && break; sleep 0.5; done
check G-CW-21 "the fight is defeated (crystal block flag)" "$df" '^1$'
w 10
check G-CW-21 "no warden, no crystals left" "$(cnt "$WALL") $(cnt "$CSEL")" '^0 0$'
bv=$(chat "bossbar get $BAR visible")
check G-CW-21 "the boss bar is removed ($bv)" "$bv" 'No bossbar exists'
HN='nbt={Item:{id:"sunnyevolution:drake_heart"}}'
HSA="@e[type=minecraft:item,x=$OCX,y=$OY,z=$OCZ,distance=..300,$HN]"; HS="@e[type=minecraft:item,x=$OCX,y=$OY,z=$OCZ,distance=..300,$HN,limit=1]"
check G-CW-22 "one drake_heart item" "$(cnt "$HSA")" '^1$'
hy=$(res "data get entity $HS Pos[1] 100"); hx=$(res "data get entity $HS Pos[0] 100"); hz=$(res "data get entity $HS Pos[2] 100")
echo "  heart at x100: $hx $hy $hz; NoGravity '$(chat "data get entity $HS NoGravity")', Invulnerable '$(chat "data get entity $HS Invulnerable")', Age '$(chat "data get entity $HS Age")'"
check G-CW-22 "the heart sits at the centre of O + 20 ($hx $hy $hz x100; wanted $((OX * 100 + 50)) $((OY * 100 + 2050)) $((OZ * 100 + 50)))" "$hx $hy $hz" "^$((OX * 100 + 50)) $((OY * 100 + 2050)) $((OZ * 100 + 50))$"
check G-CW-22 "the heart has no gravity (NoGravity 1b)" "$(res "data get entity $HS NoGravity")" '^1$'
check G-CW-22 "the heart is invulnerable (Invulnerable 1b)" "$(res "data get entity $HS Invulnerable")" '^1$'
check G-CW-22 "the heart never despawns (Age -32768)" "$(res "data get entity $HS Age")" '^-32768$'
eg=$(res "fill $((OX - 8)) $((OY - 10)) $((OZ - 8)) $((OX + 8)) $((OY + 70)) $((OZ + 8)) minecraft:air replace minecraft:dragon_egg")
check G-CW-22 "no dragon egg (the egg rule is the Ender Dragon's, 01; none within 8 of the arena column: ${eg:-0})" "${eg:-0}" '^0$'
eggs=$(cnt "@e[type=minecraft:item,x=$OCX,y=$OY,z=$OCZ,distance=..300,nbt={Item:{id:\"minecraft:dragon_egg\"}}]")
check G-CW-22 "no dragon egg item" "$eggs" '^0$'
# Dust: the sum of the counts of every solarium dust item (before any pickup).
DN='nbt={Item:{id:"sunnyevolution:solarium_dust"}}'
q "gamerule send_command_feedback true"   # (data get prints its value only with feedback on)
dust=$(chat "execute as @e[type=minecraft:item,x=$OCX,y=$OY,z=$OCZ,distance=..300,$DN] run data get entity @s Item.count" | python -c "import sys,re
print(sum(int(x) for x in re.findall(r'entity data: (\d+)', sys.stdin.read())))")
q "gamerule send_command_feedback false"
nd=$(cnt "@e[type=minecraft:item,x=$OCX,y=$OY,z=$OCZ,distance=..300,$DN]")
if [ "${dust:-0}" -ge 57 ] && [ "${dust:-0}" -le 70 ]; then pass G-CW-24 "solarium dust shower on the warden's death: $dust dust in $nd item stacks (0.9 x 64 .. 1.1 x 64 = 57..70; row 'Dust shower on Eclipse Warden death')"
else fail G-CW-24 "solarium dust shower on the warden's death (57..70)" "$dust dust in $nd item stacks"; fi
# XP: every orb brought to the player, who picks them up.
q "clear @s"
q "gamemode creative"; q "tp @s $OCX $((OY + 26)) $((OZ + 6)).5"; w 3; fly
for n in $(seq 1 14); do
  q "tp @e[type=minecraft:experience_orb,x=$OCX,y=$OY,z=$OCZ,distance=..300] @s"
  q "tp @e[type=minecraft:item,x=$OCX,y=$OY,z=$OCZ,distance=..300,nbt={Item:{id:\"sunnyevolution:solarium_dust\"}}] @s"
  sleep 1
done
lv=$(res "xp query @s levels"); pt=$(res "xp query @s points")
tot=$(ctl state | python -c "import sys,json
print(json.load(sys.stdin).get('player',{}).get('xp',{}).get('total',''))")
echo "  XP: level $lv + $pt points = $tot"
check G-CW-23 "XP 24,000 (8 % every 5 ticks after death tick 150 + 20 % at 200; level $lv + $pt = $tot; row 'Defeat: XP 24,000')" "$tot" '^24000$'

echo "== the eclipse crystal after the defeat (09 \"Eclipse crystal block\", 01 eclipse_shard) ($(el) s)"
q "clear @s"
q "kill @e[type=minecraft:item,x=$OCX,y=$OY,z=$OCZ,distance=..30,nbt=!{Item:{id:\"sunnyevolution:drake_heart\"}}]"
q "setblock $((OX - 3)) $OY $OZ minecraft:end_stone"
co=0; for dy in 4 -4; do is "if block $OX $((OY + dy)) $OZ sunnyevolution:charged_obsidian" && co=$((co + 1)); done
SN='nbt={Item:{id:"sunnyevolution:eclipse_shard"}}'
SHA="@e[type=minecraft:item,x=$OCX,y=$OY,z=$OCZ,distance=..16,$SN]"
# A survival player breaks it (diamond pickaxe, Haste 255: a few ticks for hardness 100), standing on a barrier.
q "setblock $((OX + 2)) $((OY - 2)) $OZ minecraft:barrier"
q "gamemode survival"
q "effect give @s minecraft:haste 120 255 true"
q "item replace entity @s hotbar.0 with minecraft:diamond_pickaxe"
ctl select 1 > /dev/null
lk=""
for n in 1 2 3 4; do
  q "tp @s $((OX + 2)).5 $((OY - 1)) $OCZ"; w 4; ctl look-at block $O > /dev/null; w 2
  lk=$(ctl state | python -c "import sys,json; print(((json.load(sys.stdin).get('looking_at') or {}).get('block') or {}).get('pos'))")
  [ "$lk" = "[$OX, $OY, $OZ]" ] && break
done
echo "  looking at block $lk"
# With server ticks frozen the shards can be counted before the blast, which waits for the next server tick
# (warden.rs Pending::Shatter). If mining does not progress while frozen, it is mined with ticks running.
b0=""; n0=""; c0=""
if [ $FROZEN_OK = 1 ]; then
  q "tick freeze"
  ctl mouse left down > /dev/null; sleep 2.5; ctl mouse left up > /dev/null; sleep 0.5
  b0=$(bs $O | python -c "import sys,json; print(json.load(sys.stdin).get('block'))" 2>/dev/null)
  n0=$(cnt "$SHA"); c0=$(res "data get entity ${SHA%]},limit=1] Item.count")
  echo "  ticks frozen: the crystal position holds $b0 after 2.5 s of mining; shard items $n0, count ${c0:-none}"
  q "tick unfreeze"
fi
if ! is "if block $O minecraft:air"; then
  ctl mouse left down > /dev/null; sleep 2.5; ctl mouse left up > /dev/null
fi
w 10
is "if block $O minecraft:air" && pass G-CW-25 "after the defeat a survival player can mine the crystal" || fail G-CW-25 "after the defeat the crystal can be mined" "$(bs $O)"
pr=0; for dy in -2 -1 1 2; do is "if block $OX $((OY + dy)) $OZ sunnyevolution:eclipse_crystal_part" && pr=$((pr + 1)); done
check G-CW-25 "its four part blocks are removed ($pr left)" "$pr" '^0$'
is "if block $((OX - 3)) $OY $OZ minecraft:end_stone" && fail G-CW-26 "the shatter blast breaks the end stone 3 blocks away (power 10)" "still there"   || pass G-CW-26 "the shatter blast broke the end stone 3 blocks away (power-10 explosion; row 'Crystal shatter after defeat')"
co2=0; for dy in 4 -4; do is "if block $OX $((OY + dy)) $OZ sunnyevolution:charged_obsidian" && co2=$((co2 + 1)); done
check G-CW-26 "charged_obsidian 4 above and below survives the blast ($co -> $co2 of 2; explosion proof, 01)" "$co $co2" '^2 2$'
n1=$(cnt "$SHA"); c1=$(res "data get entity ${SHA%]},limit=1] Item.count")
echo "  eclipse_shard items: before the blast $n0 entity(s), count ${c0:-none}; after it $n1 entity(s), count ${c1:-none}"
[ "$b0" = minecraft:air ] && check G-CW-27 "breaking it drops 5 eclipse_shard (counted with ticks frozen, before the blast: ${c0:-none}; row 'Eclipse shards dropped ...')" "$c0" '^5$'
check G-CW-27 "the 5 shards are still there after the shatter blast (${c1:-none}; row 'Crystal shatter after defeat (5 shards, ...)')" "$c1" '^5$'
q "setblock $((OX + 2)) $((OY - 2)) $OZ minecraft:air"
q "gamemode creative"

skip G-CW-28 "fight sounds (roars, shield strike, beam loops, dragon death): sunrise-ctl has no sound log"
skip G-CW-28 "isleVoidMode and the End-biome rule: need a config change and restart / no biome-source API"
echo "  ran $(el) s; skipped $SKIP"
summary
