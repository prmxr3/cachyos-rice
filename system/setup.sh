#!/usr/bin/env bash
# Root part: login screen theme, wrong-password delay, ASUS auto-brightness.
# Asks before every step. Usage: sudo system/setup.sh [--output NAME]
set -euo pipefail

HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUTPUT=eDP-1
if [ "${1:-}" = --output ]; then OUTPUT="${2:?--output needs a name}"; fi
[[ $OUTPUT =~ ^[A-Za-z0-9_-]+$ ]] || { echo "bad monitor name" >&2; exit 2; }
[ "$(id -u)" -eq 0 ] || { echo "Run with sudo." >&2; exit 1; }
ME="${SUDO_USER:-}"
ask() { local a; read -r -p "$1 [y/N] " a || return 1; [[ $a == [yY]* ]]; }

# 1. Login screen
G=/var/lib/noctalia-greeter
if [ -d "$G" ] && command -v noctalia-greeter >/dev/null; then
    if ask "Theme the Noctalia login screen for $OUTPUT?"; then
        T="$(mktemp)"
        sed "s|@OUTPUT@|$OUTPUT|g" "$HERE/greeter.toml.in" > "$T"
        # Settings that exist only in the current file (session, auth, ...) are kept
        python3 -I "$HERE/merge_toml.py" "$G/greeter.toml" "$T"
        [ -e "$G/greeter.toml" ] && cp -p "$G/greeter.toml" "$G/greeter.toml.bak-$STAMP"
        install -o root -g root -m 0644 "$T" "$G/greeter.toml"
        rm -f "$T"
        echo "  done; run 'noctalia msg greeter-sync' as your user to copy wallpaper and colors"
    fi
    if [ -n "$ME" ] && ask "Let $ME sync the login screen's look without a password?"; then
        noctalia-greeter passwordless-sync enable "$ME"
    fi
else
    echo "noctalia-greeter is not installed or set up; skipping the login screen."
fi

# 2. Wrong-password delay. The lockout after repeated failures is left as it is.
A=/etc/pam.d/system-auth F=/etc/security/faillock.conf
if grep -qE '^auth.*pam_unix\.so.*nodelay' "$A" && grep -qE '^[[:space:]]*nodelay' "$F"; then
    echo "Wrong-password delay is already off."
elif [ "$(grep -cE '^auth.*pam_unix\.so' "$A")" != 1 ] || ! grep -q pam_faillock.so "$A"; then
    echo "$A does not look as expected; leaving the password delay alone."
elif ask "Remove the 2 second delay after a wrong password? (weaker against guessing at the keyboard)"; then
    if ! grep -qE '^auth.*pam_unix\.so.*nodelay' "$A"; then
        cp -p "$A" "$A.bak-$STAMP"; cp -p "$A" "$A.new"
        sed -i -E '/^auth.*pam_unix\.so/ s/[[:space:]]*$/ nodelay/' "$A.new"
        mv "$A.new" "$A"
    fi
    if ! grep -qE '^[[:space:]]*nodelay' "$F"; then
        cp -p "$F" "$F.bak-$STAMP"
        printf '\n# No pause after a wrong password; the lockout still applies\nnodelay\n' >> "$F"
    fi
    echo "  done; keep this terminal open and check 'sudo -k; sudo true' in another one"
    echo "  undo: restore $A.bak-$STAMP and $F.bak-$STAMP"
fi

# 3. ASUS firmware auto-brightness (only on laptops that have the setting)
B=/sys/class/firmware-attributes/asus-armoury/attributes/screen_auto_brightness/current_value
U=/etc/systemd/system/asus-screen-auto-brightness-off.service
if [ ! -e "$B" ]; then
    echo "No ASUS auto-brightness setting on this machine; skipping."
elif [ -e "$U" ]; then
    echo "ASUS auto-brightness service is already installed."
elif ask "Turn off the ASUS firmware's automatic screen brightness, now and at every boot?"; then
    install -m 0644 "$HERE/asus-screen-auto-brightness-off.service" "$U"
    systemctl daemon-reload
    systemctl enable asus-screen-auto-brightness-off.service
    systemctl start asus-screen-auto-brightness-off.service
    echo "  now: $(cat "$B")"
fi
