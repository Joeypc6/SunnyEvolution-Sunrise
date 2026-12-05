#!/usr/bin/env python3
"""sunrise-ctl stand-in for the VM: one control-socket line per call."""
import json, os, socket, sys, time

def call(line):
    with socket.socket(socket.AF_UNIX) as s:
        s.settimeout(60)
        s.connect(os.environ['SUNRISE_CONTROL'])
        s.sendall((line + '\n').encode())
        return s.makefile().readline().strip()

words = sys.argv[1:]
if words[0] == 'wait-ready':
    for _ in range(300):
        try:
            r = json.loads(call('status')); r = r.get('result', r)
            if r.get('player') and r.get('screen') == 'playing':
                print(json.dumps(r)); sys.exit(0)
        except OSError:
            pass
        time.sleep(3)
    sys.exit('world did not load')
if words[0] == 'look-at-block':
    words = ['look-at', 'block'] + words[1:]
if words[0] == 'screenshot':
    words[1] = words[1].replace(chr(92), "/")
print(call(' '.join(words)))
