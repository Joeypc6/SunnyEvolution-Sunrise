#!/bin/bash
# Screenshots every field guide page with a scene, in the running sunnymain test game (main base).
#   bash tools/ingame/guide_scenes.sh <out folder>
export MSYS_NO_PATHCONV=1  # else Git Bash turns "/guideme" into a Windows path
C=Z:/AE2Converter-build/ctl-sunnymain.sh
out=${1:-Z:/AE2Converter-build/tmp/sunnymain/guide}
mkdir -p "$out"
pages=(reactor/reactor-parts reactor/stellar-reactor fusion/fusion-crafting fusion/fusion-injectors
       energy/energy-vault energy/vault-stabilizers energy/vault-pylons displacers/portal displacers/pedestal
       eclipse/eclipse-crystal eclipse/warden-crystals eclipse/eclipse-warden)
for p in "${pages[@]}"; do
  bash $C chat "/guideme sunnyevolution $p.md" > /dev/null
  sleep 3
  # Scroll down to the first scene: most scenes sit under one or two paragraphs.
  bash $C screenshot "$(cygpath -w "$out")\\$(echo "$p" | tr / _).png" | tail -c 60
  # GUI pixels (auto scale 9 at 3840 x 2160: about 426 x 240): the content column's left edge, beside the scene box,
  # so the wheel scrolls the page instead of zooming the scene. Negative steps scroll down.
  bash $C scroll-at 192 200 -6 > /dev/null 2>&1
  sleep 1
  bash $C screenshot "$(cygpath -w "$out")\\$(echo "$p" | tr / _)-2.png" | tail -c 60
  bash $C close > /dev/null
  sleep 1
done
