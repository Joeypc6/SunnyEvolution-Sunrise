//! Chat readouts that replace their previous line instead of stacking (10 "Selection readout", 11 signal dial and
//! creative energy source): the server names the readout and its values, and the client writes them as tagged chat
//! lines (`chat_line_tagged`), which change in place when the same readout comes again.

use mod_api::text::TextStyle;
use mod_api::*;
use std::sync::Arc;

const CHANNEL: &str = "sunnyevolution:readout";

/// Which readout a message is.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum Readout {
    /// The advanced displacer's selection: previous, selected and next place names.
    Selection = 0,
    /// The signal dial's new strength.
    Dial = 1,
    /// The creative energy source's rate (empty = unlimited).
    Rate = 2,
}

struct ReadoutIn;

pub(crate) fn register(r: &mut dyn Registrar) {
    let mut payloads = r.payload_handlers();
    let mut reg = payloads.registrar("1");
    reg.play_to_client(PayloadId(CHANNEL.into()), Some(Arc::new(ReadoutIn)));
}

/// Server: send `player` a readout with its values.
pub(crate) fn send(host: &mut dyn ServerHost, player: PlayerRef, kind: Readout, values: &[&str]) {
    let _ = host.players_send_payload(&[player], &PayloadId(CHANNEL.into()), PayloadBytes(encode(kind as u8, values)));
}

fn encode(kind: u8, values: &[&str]) -> Vec<u8> {
    let mut b = vec![kind, values.len().min(255) as u8];
    for v in values.iter().take(255) {
        let bytes = v.as_bytes();
        let n = bytes.len().min(u16::MAX as usize);
        b.extend_from_slice(&(n as u16).to_le_bytes());
        b.extend_from_slice(&bytes[..n]);
    }
    b
}

fn decode(b: &[u8]) -> Option<(u8, Vec<String>)> {
    let (&kind, rest) = b.split_first()?;
    let (&n, mut rest) = rest.split_first()?;
    let mut out = Vec::with_capacity(n as usize);
    for _ in 0..n {
        if rest.len() < 2 {
            return None;
        }
        let len = u16::from_le_bytes([rest[0], rest[1]]) as usize;
        let s = rest.get(2..2 + len)?;
        out.push(String::from_utf8_lossy(s).into_owned());
        rest = &rest[2 + len..];
    }
    Some((kind, out))
}

fn coloured(t: Text, c: &str) -> Text {
    let mut style = TextStyle::default();
    style.color = Some(c.to_owned());
    t.with_style(style)
}

impl IPayloadHandler for ReadoutIn {
    fn handle(&self, payload: PayloadBytes, cx: &mut dyn IPayloadContext) -> Result<(), PayloadHandleError> {
        let Some((kind, v)) = decode(&payload.0) else { return Ok(()) };
        let Ok(host) = cx.client_host() else { return Ok(()) };
        let get = |i: usize| v.get(i).cloned().unwrap_or_default();
        match kind {
            0 => {
                // Three lines: previous (grey), ">" selected "<" (arrows green, name gold), next (grey). With fewer
                // than two places the neighbours are blank and their lines go.
                let (prev, me, next) = (get(0), get(1), get(2));
                let mid = coloured(Text::literal(">"), "green").append(coloured(Text::literal(me), "gold")).append(coloured(Text::literal("<"), "green"));
                if prev.is_empty() && next.is_empty() {
                    host.chat_remove_tagged("displacer_prev");
                    host.chat_remove_tagged("displacer_next");
                    let _ = host.chat_line_tagged("displacer_selected", mid);
                } else {
                    let _ = host.chat_line_tagged("displacer_prev", coloured(Text::literal(prev), "gray"));
                    let _ = host.chat_line_tagged("displacer_selected", mid);
                    let _ = host.chat_line_tagged("displacer_next", coloured(Text::literal(next), "gray"));
                }
            }
            1 => {
                let _ = host.chat_line_tagged("signal_dial", super::tr_args("msg.sunnyevolution.signal_dial.strength", &[&get(0)]));
            }
            2 => {
                let r = get(0);
                let line = if r.is_empty() {
                    super::tr("msg.sunnyevolution.creative_source.unlimited")
                } else {
                    super::tr_args("msg.sunnyevolution.creative_source.rate", &[&r])
                };
                let _ = host.chat_line_tagged("creative_rate", line);
            }
            _ => {}
        }
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn readout_round_trip() {
        let b = encode(0, &["a", "Selected place", ""]);
        assert_eq!(decode(&b), Some((0, vec!["a".to_string(), "Selected place".to_string(), String::new()])));
        assert_eq!(decode(&[1]), None);
        assert_eq!(decode(&[1, 1, 5, 0, b'x']), None);
    }
}
