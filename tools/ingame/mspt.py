"""Server MSPT and client frame times from a Sunrise .hzperf capture (`sunrise-ctl profile`), without the perf viewer.
Reads the gzipped protobuf `Capture` (crates/sunrise-perf-format/proto/sunrise/perf/v1/capture.proto): field 9
`HealthSample` once a second per side (servers fill tps and mspt_*, clients fps and frame_ms_*).

    python tools/ingame/mspt.py capture.hzperf [more.hzperf ...]
"""
import gzip
import statistics
import struct
import sys

HEALTH = {1: "side", 2: "t", 3: "tps", 4: "mspt_avg", 5: "mspt_p50", 6: "mspt_p95", 7: "mspt_max",
          8: "fps", 9: "frame_ms_p50", 10: "frame_ms_p95", 11: "frame_ms_p99", 12: "frame_ms_max"}


def varint(b, i):
    n = s = 0
    while True:
        c = b[i]
        i += 1
        n |= (c & 0x7F) << s
        s += 7
        if c < 0x80:
            return n, i


def fields(b):
    i = 0
    while i < len(b):
        key, i = varint(b, i)
        num, wt = key >> 3, key & 7
        if wt == 0:
            v, i = varint(b, i)
        elif wt == 1:
            v, i = b[i:i + 8], i + 8
        elif wt == 2:
            n, i = varint(b, i)
            v, i = b[i:i + n], i + n
        elif wt == 5:
            v, i = b[i:i + 4], i + 4
        else:
            raise ValueError(f"wire type {wt}")
        yield num, wt, v


def samples(path):
    data = gzip.open(path).read()
    for num, wt, v in fields(data):
        if num != 9 or wt != 2:
            continue
        s = {}
        for n, w, x in fields(v):
            name = HEALTH.get(n)
            if not name:
                continue
            s[name] = x if w == 0 else struct.unpack("<f", x)[0] if w == 5 else struct.unpack("<d", x)[0]
        yield s


def spans(path):
    """Per thread: (side, thread, units, [(name, parent, depth, wall_ms, cpu_ms, seen)]) from the SpanSummary field 16."""
    data = gzip.open(path).read()
    names, out = {}, []
    for num, wt, v in fields(data):
        if num == 3 and wt == 2:
            e = {n: x for n, w, x in fields(v)}
            names[(e.get(1, 0), e.get(2, 0))] = e.get(3, b"").decode("utf-8", "replace")
        elif num == 16 and wt == 2:
            side, thread, units, rows = 0, 0, 0, []
            for n, w, x in fields(v):
                if n == 1: side = x
                elif n == 2: thread = x
                elif n == 4: units = x
                elif n == 5:
                    t = {}
                    for m, w2, y in fields(x):
                        t[m] = struct.unpack("<d", y)[0] if w2 == 1 else y
                    rows.append((t.get(1, 0), t.get(2, 0), t.get(3, 0), t.get(4, 0.0), t.get(5, 0.0), t.get(6, 0)))
            out.append((side, thread, units, rows))
    for side, thread, units, rows in out:
        nm = lambda i: names.get((side, i), str(i))
        yield side, nm(thread), units, [(nm(a), nm(b), d, w, c, s) for a, b, d, w, c, s in rows]


def main():
    if sys.argv[1] == "--spans":
        pat = sys.argv[3] if len(sys.argv) > 3 else ""
        for side, thread, units, rows in spans(sys.argv[2]):
            print(f"side {side} thread {thread}: {units} units")
            for name, parent, depth, wall, cpu, seen in sorted(rows, key=lambda r: -r[3]):
                if pat.lower() in name.lower() or pat.lower() in parent.lower():
                    print(f"  {'  ' * depth}{name} (in {parent}): {wall / max(units, 1):.4f} ms/unit, seen {seen}")
        return
    for path in sys.argv[1:]:
        ss = list(samples(path))
        server = [s for s in ss if "mspt_avg" in s]
        client = [s for s in ss if "frame_ms_p50" in s]
        print(path)
        if server:
            avg = [s["mspt_avg"] for s in server]
            print(f"  server: {len(server)} s, mspt avg {statistics.mean(avg):.3f} (median of seconds "
                  f"{statistics.median(avg):.3f}), p95 max {max(s.get('mspt_p95', 0) for s in server):.3f}, "
                  f"max {max(s.get('mspt_max', 0) for s in server):.3f}")
        if client:
            p50 = [s["frame_ms_p50"] for s in client]
            print(f"  client: {len(client)} s, frame p50 {statistics.mean(p50):.3f} ms, "
                  f"max {max(s.get('frame_ms_max', 0) for s in client):.3f} ms")


if __name__ == "__main__":
    main()
