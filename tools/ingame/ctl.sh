#!/bin/bash
# sunrise-ctl style words over the control socket in SUNRISE_CONTROL.
exec python3 "$(dirname "${BASH_SOURCE[0]}")/ctl.py" "$@"
