# Changelog

## 0.1.0-alpha.3

Built for Sunrise Dev 814d486. Spec parity audit: 70% (216 of 307 rows), see `PARITY.md`.

Added
- End comets in the outer End, with the `endCometsEnabled` option.
- Config options `serverId`, `setDropOwner`, `plainTierTags` and `antiImmuneTargets`.
- Client options to turn off the Warden shaders and the displacer sounds.
- Energy arrows play the arrow hit sounds and apply the spectral arrow's glowing.
- Chat readouts for the displacer's selected place, the signal dial and the creative energy source.
- The enchant extractor screen shows the armour and off-hand slots.
- In-game test scripts (`tools/ingame`) and spec data checks (`tools/spec_data_check_*.py`).

Fixed
- One right-click now acts once. Before, some clicks acted twice: node linker, fusion injectors, pylon glass and others.
- Pressing Activate on the energy vault is now saved, so pylons link and breaking the shell deactivates the vault.
- The vault screen stays open from a large stabilizer, within the 32-block access distance.
- The Eclipse Warden fight no longer stops while the crystals are raised.
- The centre crystal puts itself back after `/setblock` during a fight.
- A lost Warden is summoned again after 1200 ticks.
- Eclipse shards drop when the crystal shatters, and the drake heart floats.
- The reactor core, vault sphere, node beams, grinder area, sky controller and warden crystal now draw in the world (their render bounds were wrong).
- A displacer use writes its wear to the item.
- The dragon's "drops once" record is saved with the world.
- An energy node blown up by an explosion keeps its energy and mode.
- The sweep attack only happens on a full-strength swing.
- The solarium chest's crafting result slot and shift-click routing match the spec.
- The end ore replaces the end base stone tag.
- Uses Sunrise's damage tags and its `Fallable` block class.

## 0.1.0-alpha.2

See the GitHub release.

## 0.1.0-alpha.1

See `RELEASE-NOTES.md`.
