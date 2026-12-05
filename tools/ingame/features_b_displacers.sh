#!/bin/bash
# Displacers, parity audit B (spec 10): the basic displacer's health cost, cooldown and cross-dimension trips; the
# advanced displacer's place list (add, lock, rename, the 256 cap), blink, fuel and pearls; portal cascade removal;
# the displacer key binds. Built at x = 2500..2560 (and x 2500 in the Nether).
#   bash tools/ingame/features_b_displacers.sh
# Ids G-B-DSP-*. Not scripted: energy through paired receptacles (needs paired displacers in two open receptacles and
# linked energy nodes), the arrival hide effect, riders on cross-dimension trips.
cd "$(dirname "$0")"
. ./features_lib.sh

safe_world
arena 2496 0 2562 22 8
q "clear @s"
q "kill @e[type=!minecraft:player,x=2496,y=95,z=0,dx=66,dy=20,dz=22]"
A="2500.5 100 4.5"; B="2510.5 100 16.5"
at() { q "tp @s $1 $2 $3 0 -60"; w 5; }          # stand there looking up (no block under the crosshair)
health() { ctl state | python -c "import sys,json; print(json.load(sys.stdin)['player']['health'])"; }
dim() { ctl state | python -c "import sys,json; print(json.load(sys.stdin)['dimension'])"; }
held_data() { chat "data get entity @s Inventory[{Slot:0b}]"; }
hand() { q "clear @s"; q "give @s $1"; ctl select 1 > /dev/null; w 2; }

echo "== basic displacer: health cost and cooldown (survival)"
hand sunnyevolution:displacer
at $A; sneak_click; w 5                          # bind at A
q "gamemode survival"; q "effect clear @s"; q "effect give @s minecraft:instant_health 1 4 true"; w 5
at $B; h0=$(health)
right_click; right_click; w 3                       # two uses at once: the second falls in the 20-tick cooldown
h1=$(health)
d=$(dist "$(pos)" "$A")
if fgt 1.0 "$d"; then pass G-B-DSP-1 "control: the use teleports to A"; else fail G-B-DSP-1 "control: the use teleports to A" "at $(pos)"; fi
# Two health for one use; regeneration may give back at most 1 in these 3 ticks, two uses would leave <= 17.
if python -c "import sys; sys.exit(0 if 17.5 <= $h1 <= 18.5 else 1)"; then pass G-B-DSP-1 "it costs 2 health ($h0 -> $h1)"; else fail G-B-DSP-1 "it costs 2 health" "$h0 -> $h1"; fi
if fge "$h1" 17.5; then pass G-B-DSP-2 "the second use inside the 20-tick cooldown did nothing (health $h1)"; else fail G-B-DSP-2 "the second use inside the 20-tick cooldown did nothing" "health $h1: two uses paid"; fi
check G-B-DSP-2 "one charge used (damage 1)" "$(held_data)" 'damage"?: *1[,} ]'
# No regeneration for this check: Easy, and an empty food bar (Easy starvation stops at 10 health).
q "difficulty easy"; q "effect give @s minecraft:hunger 10 255 true"; w 210; q "effect clear @s"
echo "  diag: food $(ctl state | python -c "import sys,json; print(json.load(sys.stdin)['player']['food'])")" >&2
at $B; h=$(health)
q "damage @s $(python -c "print(round($h - 1, 2))") minecraft:generic"; right_click; w 5   # health 1
check G-B-DSP-3 "with health <= 2: 'health too low' (health $(health))" "$(msgs 5)" '[Hh]ealth (is )?too low|health_low|too_low'
d=$(dist "$(pos)" "$B")
if fgt 1.0 "$d"; then pass G-B-DSP-3 "and no teleport"; else fail G-B-DSP-3 "and no teleport" "at $(pos)"; fi
q "effect give @s minecraft:instant_health 1 4 true"; q "effect give @s minecraft:saturation 2 10 true"
q "difficulty peaceful"; q "gamemode creative"; w 5

echo "== basic displacer: cross-dimension"
q "execute in minecraft:the_nether run forceload add 2496 0 2512 16"
q "execute in minecraft:the_nether run fill 2498 99 6 2504 99 12 minecraft:obsidian"
q "execute in minecraft:the_nether run fill 2498 100 6 2504 110 12 minecraft:air"
q "execute in minecraft:the_nether run tp @s 2501.5 100 9.5 0 -60"; w 40
check G-B-DSP-4 "control: in the Nether" "$(dim)" 'the_nether'
hand sunnyevolution:displacer
sneak_click; w 5
check G-B-DSP-4 "bound in the Nether" "$(held_data)" 'the_nether'
q "execute in minecraft:overworld run tp @s $B"; w 40
check G-B-DSP-4 "control: back in the Overworld" "$(dim)" 'overworld'
q "tp @s $B 0 -60"; w 3
right_click; w 60
check G-B-DSP-5 "a use in the Overworld sends the player to the Nether place" "$(dim)" 'the_nether'
d=$(dist "$(pos)" "2501.5 100 9.5")
if fgt 1.5 "$d"; then pass G-B-DSP-5 "at the stored position ($d)"; else fail G-B-DSP-5 "at the stored position" "at $(pos)"; fi
# A cow in the Overworld, the displacer bound in the Nether: left-click sends it across.
q "execute in minecraft:overworld run tp @s $A"; w 40
q "summon minecraft:cow 2503.5 100 4.5 {NoAI:1b,PersistenceRequired:1b}"; w 25
cow=$(ctl entities 12 cow | python -c "import sys,json
d=json.load(sys.stdin); l=d if isinstance(d,list) else d.get('entities',[]); print(l[0].get('id','') if l else '')")
ctl look-at entity "$cow" > /dev/null; w 2; ctl attack > /dev/null; w 10
check G-B-DSP-6 "left-click sends a cow to the Nether place" "$(res 'execute in minecraft:the_nether if entity @e[type=minecraft:cow,x=2496,y=95,z=4,dx=12,dy=10,dz=12]')" '^1$'
q "execute in minecraft:the_nether run kill @e[type=minecraft:cow,x=2496,y=95,z=4,dx=12,dy=10,dz=12]"
q "kill @e[type=minecraft:cow,x=2496,y=95,z=0,dx=66,dy=20,dz=22]"

echo "== advanced displacer: fuel from pearls (screen +1 / +16 / All)"
hand sunnyevolution:advanced_displacer
q "give @s minecraft:ender_pearl 40"
at $A
right_click; w 8                                  # no place selected: the screen opens
check G-B-DSP-7 "the advanced displacer screen opens" "$(screen)" '.'
read gw gh < <(ctl ui | python -c "import sys,json; g=json.load(sys.stdin).get('gui_size',[427,240]); print(int(g[0]), int(g[1]))")
ox=$(( (gw - 240) / 2 )); oy=$(( (gh - 177) / 2 ))
cl() { ctl click-at $((ox + $1)) $((oy + $2)) > /dev/null; w 5; }
fuel() { num "$(held_data | grep -oE 'se_fuel"?: *[0-9]+' | grep -oE '[0-9]+$' | head -1)"; }
cl 150 164                                        # +1
check G-B-DSP-7 "+1 takes one pearl (fuel 1)" "$(fuel)" '^1$'
cl 175 164                                        # +16
check G-B-DSP-7 "+16 takes 16 more (fuel 17)" "$(fuel)" '^17$'
check G-B-DSP-7 "pearls left: 23" "$(count_item minecraft:ender_pearl)" '^23$'
cl 212 164                                        # All
check G-B-DSP-7 "All takes the rest (fuel 40, no pearls left)" "$(fuel)$(count_item minecraft:ender_pearl)" '^400$'

echo "== advanced displacer: the place list"
cl 178 129                                        # Add new: the player's place (A)
w 5
check G-B-DSP-8 "Add new stores a place" "$(held_data)" 'se_places"?: *\[\{'
check G-B-DSP-8 "named by the whole-number coordinates (2500 100 4)" "$(held_data)" '2500 100 4'
ctl key enter down > /dev/null; ctl key enter up > /dev/null; w 4   # end the name editing Add opened
# Lock row 0: the lock button at the row's right edge (a first click may only end the name editing Add opened).
cl $((17 + 120 - 10 + 4)) $((16 + 2 + 4))
held_data | grep -qE 'locked"?: *1b?[,} ]' || { echo "  diag: first lock click did nothing; clicking again" >&2; cl $((17 + 120 - 10 + 4)) $((16 + 2 + 4)); }
check G-B-DSP-9 "the lock button locks the entry" "$(held_data)" 'locked"?: *1b?[,} ]'
# Locked: double-click on the name does not open editing; unlock and rename by typing.
cl $((17 + 120 - 10 + 4)) $((16 + 2 + 4))
checkn G-B-DSP-9 "and unlocks it again" "$(held_data)" 'locked"?: *1b?[,} ]'
ctl click-at $((ox + 40)) $((oy + 22)) > /dev/null; ctl click-at $((ox + 40)) $((oy + 22)) > /dev/null; w 4   # double-click: edit the name
for k in backspace backspace backspace backspace backspace backspace backspace backspace backspace backspace backspace; do
  ctl key $k down > /dev/null; ctl key $k up > /dev/null
done
ctl type x > /dev/null 2>&1 || true                 # typed text (key presses give no characters)
ctl key enter down > /dev/null; ctl key enter up > /dev/null; w 8
check G-B-DSP-10 "double-click and typing renames the entry (name ends in x)" "$(held_data)" 'name"?: *"[^"]*x"'
shotcheck G-B-DSP-10 "advanced displacer screen with one place, fuel 40 (lock icon state, name)" b-displacers-advanced-list 1
ctl close > /dev/null; w 3

echo "== advanced displacer: teleport and fuel (survival)"
q "gamemode survival"
at $B
right_click; w 8
d=$(dist "$(pos)" "$A")
if fgt 1.0 "$d"; then pass G-B-DSP-11 "right-click teleports to the selected place"; else fail G-B-DSP-11 "right-click teleports to the selected place" "at $(pos)"; fi
check G-B-DSP-11 "it costs 1 fuel (40 -> 39)" "$(fuel)" '^39$'
check G-B-DSP-11 "and no health" "$(health)" '^20(\.0)?$'

echo "== advanced displacer: blink"
sneak_click; w 6                                   # the screen: the mode button switches to Blink
cl 187 108; w 5
shotcheck G-B-DSP-12 "the screen after clicking the mode button (label should read Blink)" b-displacers-mode 1
ctl close > /dev/null; w 3
check G-B-DSP-12 "the mode button set blink mode" "$(held_data)" 'se_blink"?: *1b?[,} ]'
if ! held_data | grep -qE 'se_blink"?: *1b?[,} ]'; then   # go on with blink set on the item, to test the blink itself
  q "item replace entity @s weapon.mainhand with sunnyevolution:advanced_displacer[minecraft:custom_data={se_fuel:39,se_selected:0,se_blink:1b,se_places:[{x:2500.5d,y:100d,z:4.5d,dim:\"minecraft:overworld\",name:\"A\"}]}]"; w 3
fi
q "tp @s 2500.5 100 10.5 -90 0"; w 5                # facing +x along the floor, nothing in the way for 32
right_click; w 6
x=$(pos | cut -d' ' -f1)
if python -c "import sys; sys.exit(0 if abs($x - 2532.5) < 2.5 else 1)"; then pass G-B-DSP-12 "blink moves the player 32 blocks along the look (x $x)"; else fail G-B-DSP-12 "blink moves the player 32 blocks along the look" "x $x"; fi
check G-B-DSP-12 "the first blink takes 1 fuel and leaves 3 blinks (39 -> 38, counter 3)" "$(fuel) $(held_data | grep -oE 'se_blink_counter"?: *[0-9]+' | grep -oE '[0-9]+$')" '^38 3$'
right_click; w 2
x2=$(pos | cut -d' ' -f1)
q "tp @s 2520.5 100 10.5 90 0"; w 3
q "setblock 2510 101 10 minecraft:stone"          # a wall at head height 10 blocks away
q "setblock 2510 100 10 minecraft:air"
w 8; right_click; w 6
p=$(pos)
check G-B-DSP-13 "blink into a wall stops at the block next to the hit face, dropped to the floor (x 2511.5 y 100)" "$p" '^2511\.50 100\.00 10\.50$'
q "setblock 2510 101 10 minecraft:air"
q "gamemode creative"

echo "== advanced displacer: the 256-place cap"
pl=""; for i in $(seq 256); do pl="$pl{x:2500.5d,y:100d,z:4.5d,dim:\"minecraft:overworld\",name:\"p$i\"},"; done
q "clear @s"
q "give @s sunnyevolution:advanced_displacer[minecraft:custom_data={se_fuel:5,se_places:[${pl%,}]}]"
ctl select 1 > /dev/null; w 3
n=$(held_data | grep -oE 'name"?: *"p[0-9]+"' | wc -l | tr -d ' ')
check G-B-DSP-14 "control: the item holds 256 places" "$n" '^256$'
sneak_click; w 8
read gw gh < <(ctl ui | python -c "import sys,json; g=json.load(sys.stdin).get('gui_size',[427,240]); print(int(g[0]), int(g[1]))")
ox=$(( (gw - 240) / 2 )); oy=$(( (gh - 177) / 2 ))
cl 178 129; cl 225 126; cl 225 133
n=$(held_data | grep -oE 'name"?: *"[^"]*"' | wc -l | tr -d ' ')
check G-B-DSP-14 "Add new / top / bottom add nothing at the cap (cfg displacerMaxPlaces 256; still $n)" "$n" '^256$'
ctl close > /dev/null

echo "== portal: cascade removal"
q "clear @s"; hand sunnyevolution:displacer
at $A; sneak_click; w 5
Z=14
for x in 2554 2555; do q "setblock $x 100 $Z sunnyevolution:charged_obsidian"; q "setblock $x 104 $Z sunnyevolution:charged_obsidian"; done
for y in 101 102 103; do q "setblock 2553 $y $Z sunnyevolution:charged_obsidian"; q "setblock 2556 $y $Z sunnyevolution:charged_obsidian"; done
q "setblock 2553 101 $Z sunnyevolution:portal_receptacle"
q "tp @s 2554.5 100 11.5 0 20"; w 5
ctl look-at 2553.5 101.5 $Z.0 > /dev/null; w 2
right_click; w 60
check G-B-DSP-15 "control: the portal fills the frame" "$(ctl blocks 2554 101 $Z 2555 103 $Z)" 'displacer_portal'
q "setblock 2556 103 $Z minecraft:air"           # break one frame block far from the receptacle
w 20
checkn G-B-DSP-15 "one frame block removed: the whole portal goes (cascade)" "$(ctl blocks 2554 101 $Z 2555 103 $Z)" 'displacer_portal'

echo "== displacer keys (bound for the test with options-set)"
keyname() { ctl options-get | python -c "import sys,json
t=sys.stdin.read(); import re
m=re.findall(r'key_key\.sunnyevolution\.[a-z_]*$1[a-z_]*', t); print(m[0] if m else '')"; }
kt=$(keyname teleport); kb=$(keyname blink)
if [ -z "$kt" ]; then
  echo "SKIP G-B-DSP-16 the displacer keys: their key options are not exposed to options-get/options-set (bind them in Controls by hand)"
else
  ctl options-set "$kt" key.keyboard.j > /dev/null; ctl options-set "$kb" key.keyboard.k > /dev/null
  hand "sunnyevolution:advanced_displacer[minecraft:custom_data={se_fuel:5,se_selected:0,se_places:[{x:2500.5d,y:100d,z:4.5d,dim:\"minecraft:overworld\",name:\"A\"}]}]"
  q "gamemode survival"
  at $B; ctl key j down > /dev/null; w 2; ctl key j up > /dev/null; w 8
  d=$(dist "$(pos)" "$A")
  if fgt 1.0 "$d"; then pass G-B-DSP-16 "the teleport key sends the player to the selected place"; else fail G-B-DSP-16 "the teleport key sends the player to the selected place" "at $(pos)"; fi
  check G-B-DSP-16 "and shows 'Teleport fuel: 4'" "$(msgs 5)" 'fuel: *4'
  q "tp @s 2500.5 100 10.5 -90 0"; w 5
  ctl key k down > /dev/null; w 2; ctl key k up > /dev/null; w 8
  x=$(pos | cut -d' ' -f1)
  if python -c "import sys; sys.exit(0 if $x > 2520 else 1)"; then pass G-B-DSP-17 "the blink key blinks (works in teleport mode; x $x)"; else fail G-B-DSP-17 "the blink key blinks" "x $x"; fi
  ctl options-set "$kt" key.keyboard.unknown > /dev/null; ctl options-set "$kb" key.keyboard.unknown > /dev/null
  q "gamemode creative"
fi
summary
