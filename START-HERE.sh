#!/usr/bin/bash
# PengVIn Ubuntu Pack (TEST VERSION): Ubuntu's build tools, PengVIn's newest nightly, its AMD graphics driver,
# settings and shaders. Safe to run again: finished steps are skipped or repeated harmlessly.
set -Euo pipefail
self=$(readlink -f -- "$0"); cd -- "$(dirname -- "$self")/pack-files" || exit 1
pack="$PWD"
# Started by a double-click without a terminal: open one.
if [[ ! -t 1 && -z "${PACK_TERM:-}" && -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
    export PACK_TERM=1
    for t in gnome-terminal ptyxis kgx konsole xfce4-terminal x-terminal-emulator; do
        command -v "$t" >/dev/null || continue
        case $t in
            gnome-terminal|ptyxis|kgx) exec "$t" -- bash "$self" "$@" ;;
            xfce4-terminal) exec "$t" -x bash "$self" "$@" ;;
            *) exec "$t" -e bash "$self" "$@" ;;
        esac
    done
fi
export PATH="$HOME/.radicle/bin:$HOME/.cargo/bin:$HOME/.local/bin:$PATH"
FALLBACK=3404cf7022384c06ad797795dfcdfcc56ce9f857   # last nightly this pack was built with, used only if the newest won't install
project="$HOME/Projects/PengVIn"
data="$HOME/.local/share/PengVIn"
pengvin="$data/current/pengvin"
cfg_dir="${XDG_CONFIG_HOME:-$HOME/.config}/PengVIn"
cfg="$cfg_dir/config.toml"
hold(){ if [[ -t 0 ]]; then read -r -p "Press Enter to close this window. " _ || true; fi; }
say(){ printf '\n========== %s\n' "$*"; }
fail(){ printf '\nSTOPPED: %s\nFix that, then run START-HERE again. It carries on from where it got to.\n' "$*"; hold; exit 1; }
gui(){ command -v zenity >/dev/null && [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; }
running(){ pgrep -u "$(id -u)" -f '^[^ ]*/PengVIn/[^ ]*/pengvin( |$)' >/dev/null; }
build_id(){ [[ ! -x "$pengvin" ]] || sed -nE 's/^unstable ([a-f0-9]{40})$/\1/p' "$data/current/channel" 2>/dev/null; }

# Keep the PC awake while this runs.
if [[ -z "${PACK_AWAKE:-}" ]] && command -v systemd-inhibit >/dev/null; then
    export PACK_AWAKE=1
    systemd-inhibit --what=idle:sleep --who="PengVIn Ubuntu Pack" --why="Installing" true 2>/dev/null \
      && exec systemd-inhibit --what=idle:sleep --who="PengVIn Ubuntu Pack" --why="Installing" bash "$self" "$@"
fi

echo "PengVIn  |  Ubuntu one-click setup  |  TEST VERSION"
echo "Keep this window open. The first install builds PengVIn and its graphics driver on this PC,"
echo "so it takes a while. Questions come first, near the start."

say "1 of 7  Checks"
[[ $(id -u) != 0 ]] || fail "Run this as your normal user, without sudo."
[[ $(uname -m) == x86_64 ]] && grep -qw avx2 /proc/cpuinfo || fail "This PC's processor isn't supported: PengVIn needs AVX2."
. /etc/os-release
command -v apt-get >/dev/null || fail "This pack is for Ubuntu. ${PRETTY_NAME:-This system} doesn't use apt."
if [[ "${ID:-}" == ubuntu ]]; then
    dpkg --compare-versions "${VERSION_ID:-0}" ge 24.04 || fail "Ubuntu ${VERSION_ID:-} is too old. This pack needs 24.04 or newer."
else
    echo "NOTE: this pack was made on Ubuntu 24.04. ${PRETTY_NAME:-This system} might not work."
fi
running && fail "PengVIn is running. Quit the game and its launcher first."
if [[ ! -x "$pengvin" ]]; then
    free=$(df -Pk "$HOME" | awk 'NR==2{print int($4/1048576)}')
    (( free >= 40 )) || fail "Only ${free} GB free on the drive with your home folder. Free up at least 40 GB."
fi
# The AMD card with the most memory: many PCs also have small graphics in the processor.
vram=-1
for d in /sys/class/drm/card[0-9]*/device; do
    [[ -r $d/vendor && $(<"$d/vendor") == 0x1002 ]] || continue
    v=0; [[ ! -r $d/mem_info_vram_total ]] || v=$(( $(<"$d/mem_info_vram_total") / 1048576 ))
    (( v <= vram )) || vram=$v
done
if (( vram < 0 )); then
    [[ -n "${PACK_TEST:-}" ]] || fail "No AMD graphics card was found. PengVIn needs an AMD RX 6000 series card or newer. NVIDIA is only an early preview that can freeze the PC, so this pack doesn't set it up."
    vram=0
fi
PRESET=balanced; (( vram >= 9500 )) || PRESET=performance
game="${1:-}"
[[ -n "$game" || ! -f "$cfg" ]] || game=$(sed -n 's/^game = "\(.*\)"$/\1/p' "$cfg" | head -1)
if [[ ! -f "$game/game_scarlett_master.exe" ]]; then
    if gui; then game=$(zenity --file-selection --directory --title "Choose your game folder (it holds game_scarlett_master.exe)" 2>/dev/null) || fail "No game folder chosen."
    else read -r -p "Full path of your game folder (holds game_scarlett_master.exe): " game || true; fi
fi
game="${game%/}"
[[ -f "$game/game_scarlett_master.exe" && -f "$game/shaders.rpf" ]] || fail "That folder doesn't hold game_scarlett_master.exe and shaders.rpf."
[[ "$game" != *'"'* && "$game" != *'\'* ]] || fail "The game folder's path can't contain quotes or backslashes."
echo "OK. Game folder found, ${vram} MB of graphics memory."

say "2 of 7  Ubuntu's build tools"
packages=(git curl openssl openssh-client xz-utils unzip build-essential python3 python3-venv pkg-config cmake ninja-build flex bison
  glslang-tools libvulkan-dev libasound2-dev libxkbcommon-x11-0 libx11-6 libxcursor1 libxi6 libxrandr2 libxss1 libxshmfence1 libxcb1
  libwayland-client0 libfontconfig1 libpulse0 libpipewire-0.3-0
  libxcb1-dev libxcb-randr0-dev libx11-xcb-dev libxcb-dri3-dev libxcb-present-dev libxcb-shm0-dev libxcb-sync-dev libxshmfence-dev
  libxcb-xfixes0-dev libxrandr-dev libwayland-dev zlib1g-dev libzstd-dev libexpat1-dev libelf-dev libdrm-dev)
have=$(dpkg-query -W -f='${db:Status-Status} ${Package}, ${Provides}\n' | sed -n 's/^installed //p' | tr ',' '\n' | awk '{print $1}')
missing=()
for p in "${packages[@]}"; do grep -qxF -- "$p" <<<"$have" || missing+=("$p"); done
if (( ${#missing[@]} )); then
    echo "To install: ${missing[*]}"
    echo "Ubuntu will ask for your password. Nothing shows while you type it."
    sudo apt-get update && sudo apt-get install -y --no-remove "${missing[@]}" || fail "Ubuntu's packages weren't installed. The reason is in the messages above."
else
    echo "Already installed."
fi
if ! command -v rustup >/dev/null || ! command -v cargo >/dev/null; then
    ! command -v cargo >/dev/null || fail "Rust is installed without rustup. Remove Ubuntu's rustc and cargo packages first."
    echo "Installing Rust in your home folder."
    tmp=$(mktemp -d)
    if curl --proto '=https' --tlsv1.2 -fsSL --retry 2 -o "$tmp/rustup-init" https://static.rust-lang.org/rustup/archive/1.29.4/x86_64-unknown-linux-gnu/rustup-init \
      && echo "dd881cd289f588cae10e098b675fe77e2dc66cba7246a2ef2381f33a0f363c13  $tmp/rustup-init" | sha256sum --check --status \
      && chmod 700 "$tmp/rustup-init" && "$tmp/rustup-init" -y --no-modify-path --profile minimal --default-toolchain none; then rm -rf -- "$tmp"
    else rm -rf -- "$tmp"; fail "Rust couldn't be installed. Check the internet connection."; fi
fi

say "3 of 7  PengVIn's source"
if [[ -f "$project/install.sh" ]]; then
    grep -Fxq 'rid=z2K8fticzSEZb5PF9YDFk2GHY3V3b' "$project/install.sh" \
      && grep -Fxq 'delegate=z6MkkqggdCL9gzKmDcrEYVjT4NW5TbB8E6jmkrnW34sj9oih' "$project/install.sh" \
      || fail "$project isn't the PengVIn project this pack expects."
    echo "Already downloaded."
else
    echo "If Radicle asks for a passphrase, choose one yourself and keep it private."
    bash "$pack/get-source.sh" || fail "PengVIn's source wasn't downloaded. The reason is in the messages above."
fi

say "4 of 7  Newest PengVIn nightly"
nightly(){ (cd "$project" && bash ./install.sh "$@" ${PACK_TEST_HOST:+"--host=$PACK_TEST_HOST"}); }
code=0
for try in 1 2 3; do
    code=0; tip=$(nightly --check --refresh --unstable | tail -1) || code=$?
    if (( code == 0 )); then
        [[ "$(build_id)" != "$tip" ]] || break
        echo "Installing build ${tip:0:8}."
        nightly --update --unstable || code=$?
    fi
    (( code == 20 )) || break
    echo "Network trouble, attempt $try of 3."; sleep 10
done
if (( code )) && [[ -n "$(build_id)" ]]; then
    echo "Couldn't get the newest build (code $code), so the one already installed stays."
elif (( code && code != 20 )) && [[ "${tip:-}" != "$FALLBACK" ]]; then
    echo "The newest build didn't install (code $code). Trying the last one this pack was built with, ${FALLBACK:0:8}."
    code=0; nightly --update --unstable "--restore=$FALLBACK" || code=$?
fi
[[ -n "$(build_id)" ]] || fail "The nightly didn't install (code $code). See the messages above."
echo "Installed: nightly $(build_id | cut -c1-8)."
"$pengvin" --version || fail "The installed build doesn't start."
[[ -f "$HOME/.local/share/applications/pengvin.desktop" ]] || "$pengvin" install || echo "The app menu entry couldn't be added."

say "5 of 7  Graphics driver and FSR"
"$pengvin" setup mesa fsr4 || fail "The graphics driver step didn't finish."

say "6 of 7  Settings and shaders"
mkdir -p "$cfg_dir"
new="$cfg.new"; { printf 'game = "%s"\n\n' "$game"; cat "$pack/ubuntu-settings.toml"; } > "$new"
for prof in performance balanced quality; do
    out=$("$pengvin" run --config "$new" --profile "$prof" --dry-run 2>&1 </dev/null | sed 's/\x1b\[[0-9;]*m//g')
    bad=$(grep -E ' (WARN|ERROR) |^error|^ *problem' <<<"$out" | grep -v ' WARN pengvin::settings::retired: ' | head -10)
    if [[ -n "$bad" ]] || ! grep -q 'display.upscaler = ' <<<"$out"; then
        echo "Profile $prof:"; echo "${bad:-$(tail -15 <<<"$out")}"; rm -f -- "$new"
        fail "PengVIn found the problem shown above, often a missing game file. Your old settings are unchanged."
    fi
    echo "  $prof OK"
done
if [[ -f "$cfg" ]]; then b="$cfg.bak-pack-$(date +%Y%m%d-%H%M%S)"; cp -p -- "$cfg" "$b"; echo "Your old settings were saved as $b"; fi
mv -f -- "$new" "$cfg"; chmod 600 "$cfg"
python3 -I - "$cfg_dir/gui.json" "$PRESET" <<'PY' || fail "Couldn't pick the preset."
import json, os, sys
p, name = sys.argv[1:]; d = json.load(open(p)) if os.path.exists(p) else {"update_channel": "unstable"}
d["profile"] = name; json.dump(d, open(p, "w"), indent=2); print("Preset picked:", name)
PY
"$pengvin" setup --config "$cfg" --profile "$PRESET" || fail "The graphics driver step didn't finish."
"$pengvin" shaders --config "$cfg" --profile "$PRESET" compile || fail "The shaders didn't finish compiling."

say "7 of 7  Steam shortcuts (optional)"
userdata=""
for u in "$HOME/.local/share/Steam/userdata" "$HOME/.steam/debian-installation/userdata"; do [[ ! -d $u ]] || { userdata=$u; break; }; done
if [[ -z "$userdata" ]]; then
    echo "Skipped: no Steam from steampowered.com or apt here. The Snap and Flatpak versions can't start PengVIn."
elif pgrep -x steam >/dev/null; then
    echo "Skipped because Steam is open. To add them, quit Steam and run START-HERE again."
else
    mkdir -p "$HOME/.local/bin"; install -m 755 "$pack/pengvin-steam.sh" "$HOME/.local/bin/pengvin-steam.sh"
    if python3 -I "$pack/steam-shortcuts.py" "$userdata" "$game" "$cfg" >/dev/null; then echo "Added 'Grand Theft Auto VI' and 'PengVIn Launcher' to Steam."
    else echo "The Steam shortcuts couldn't be added. You don't need them to play."; fi
fi

say "All done"
echo "Open PengVIn Launcher from your app menu to play. Preset: $PRESET. You can change it there."
if [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then setsid -f "$pengvin" gui >/dev/null 2>&1 </dev/null; echo "It's opening now."; fi
hold
