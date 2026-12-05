//! End comets (`end_comet`, 01 "World generation", 12 `endCometsEnabled`). The spec names the feature and its switch
//! only; the shape and placement here are our own rules (noted for the owner):
//!
//! - Only in the End, in the outer End (at least `MIN_DISTANCE` blocks from the main island's centre), never on an
//!   Eclipse Isle, and only where the whole comet would float in empty space.
//! - A rough ball of radius 3..=5: an `end_solarium_ore` core (within 45 % of the radius), an end stone shell with
//!   one block in eight turned to ore, and a mob spawner (endermen) at the centre, the comet's spawner.

use super::{Pos, Rng};

/// Distance from the End's centre (0, 0) inside which no comet forms (the main island and its empty ring).
pub const MIN_DISTANCE: i32 = 1100;
pub const MIN_RADIUS: i64 = 3;
pub const MAX_RADIUS: i64 = 5;
/// Height range of a comet's centre (absolute Y).
pub const MIN_Y: i64 = 50;
pub const MAX_Y: i64 = 140;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum CometBlock {
    EndStone,
    Ore,
    /// The comet's spawner at the centre.
    Spawner,
}

/// Whether a comet may form around column (x, z) of the End.
pub fn allowed_at(x: i32, z: i32) -> bool {
    let (x, z) = (x as i64, z as i64);
    x * x + z * z >= MIN_DISTANCE as i64 * MIN_DISTANCE as i64
}

/// One comet's blocks, as offsets from its centre, from a seed.
pub fn blocks(seed: u64) -> Vec<(Pos, CometBlock)> {
    let mut rng = Rng(seed | 1);
    let r = rng.range(MIN_RADIUS, MAX_RADIUS) as f64;
    let core = r * 0.45;
    let mut out = Vec::new();
    let n = r.ceil() as i32 + 1;
    for x in -n..=n {
        for y in -n..=n {
            for z in -n..=n {
                let d = ((x * x + y * y + z * z) as f64).sqrt();
                // A rough edge: each surface block stays with a little noise.
                let edge = r + (rng.f64() - 0.5) * 0.8;
                if d > edge {
                    continue;
                }
                let b = if x == 0 && y == 0 && z == 0 {
                    CometBlock::Spawner
                } else if d <= core || rng.range(0, 7) == 0 {
                    CometBlock::Ore
                } else {
                    CometBlock::EndStone
                };
                out.push((Pos::new(x, y, z), b));
            }
        }
    }
    out
}

/// The comet's centre height from a seed.
pub fn centre_y(seed: u64) -> i32 {
    let mut rng = Rng((seed ^ 0x00C0_FFEE) | 1);
    rng.range(MIN_Y, MAX_Y) as i32
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn comet_shape() {
        for seed in [1u64, 7, 99, 12345, 0xDEAD_BEEF] {
            let b = blocks(seed);
            // One spawner, at the centre.
            let spawners: Vec<_> = b.iter().filter(|(_, k)| *k == CometBlock::Spawner).collect();
            assert_eq!(spawners.len(), 1);
            assert_eq!(spawners[0].0, Pos::new(0, 0, 0));
            // Everything within the largest radius plus the rough edge.
            assert!(b.iter().all(|(p, _)| ((p.x * p.x + p.y * p.y + p.z * p.z) as f64).sqrt() <= MAX_RADIUS as f64 + 0.4));
            // The blocks next to the centre are ore (the core), and there is end stone in the shell.
            assert!(b.iter().filter(|(p, _)| p.dist_sq(Pos::new(0, 0, 0)) == 1).all(|(_, k)| *k == CometBlock::Ore));
            assert!(b.iter().any(|(_, k)| *k == CometBlock::EndStone));
            // Deterministic.
            assert_eq!(b, blocks(seed));
            let y = centre_y(seed);
            assert!((MIN_Y as i32..=MAX_Y as i32).contains(&y));
        }
    }

    #[test]
    fn outer_end_only() {
        assert!(!allowed_at(0, 0));
        assert!(!allowed_at(1000, 0));
        assert!(allowed_at(1100, 0));
        assert!(allowed_at(-900, -900));
    }
}
