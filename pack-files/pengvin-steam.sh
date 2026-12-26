#!/bin/bash
# Start PengVIn from Steam with the profile picked in the PengVIn launcher.
unset LD_PRELOAD LD_LIBRARY_PATH
ulimit -Se "$(ulimit -He)" 2>/dev/null || true
args=("$@")
gui="${XDG_CONFIG_HOME:-$HOME/.config}/PengVIn/gui.json"
if [[ "${args[0]:-}" == run && " ${args[*]} " != *" --profile "* && -f "$gui" ]]; then
    name=$(python3 -I -c 'import json,sys; p=json.load(open(sys.argv[1])).get("profile"); print(p if isinstance(p,str) else "")' "$gui" 2>/dev/null | tr -cd 'A-Za-z0-9_-')
    [[ -n "$name" ]] && args=(run --profile "$name" "${args[@]:1}")
fi
data="$HOME/.local/share/PengVIn"
exec "$data/current/pengvin" "${args[@]}" >>"$data/steam-launch.log" 2>&1
