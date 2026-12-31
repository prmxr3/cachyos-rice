# CachyOS desktop setup

My Hyprland + Noctalia desktop. Colors come from the wallpaper and follow it everywhere:
bar, window borders, kitty, btop, cava, Neovim, GTK and Qt apps, and the login screen.

Built on CachyOS with Hyprland 0.57 (Lua config, uwsm), Noctalia 5.8 and noctalia-greeter 1.7.

## Install

Start from a CachyOS install with the Hyprland + Noctalia desktop, then:

```bash
./install.sh
```

It installs missing packages, detects the monitor, backs up every file it changes to
`~/.config/rice-backup-<date>/`, and copies the configs. Next:

1. Put wallpapers in `~/Pictures/Wallpapers` and pick one with Super+Shift+W.
2. Run the root part. It asks before each step:

   ```bash
   sudo system/setup.sh --output eDP-1
   ```

3. Copy the look to the login screen:

   ```bash
   noctalia msg greeter-sync
   ```

## What the root part does

| Step | Effect |
|---|---|
| Login screen | Clock, dimmed wallpaper, no logo; existing settings are kept |
| Sync permission | Lets your user update the login screen's look without a password |
| Password delay | Removes the 2 second pause after a wrong password; the lockout stays |
| ASUS brightness | Turns off firmware auto-brightness, only on laptops that have it |

## Check on a new machine

- `config/hypr/config/monitors.lua`: scale is 1.25, made for a 1920x1200 laptop screen.
- `config/hypr/config/inputs.lua`: US and Russian layouts, and one specific touchpad's name.
- `config/hypr/config/variables.lua`: default apps, including Google Chrome.
- Screenshots go to `swash`, and Super+O / Super+Alt+B call `~/.local/bin/routine`.
  Neither is included; those shortcuts do nothing without them.
- The lock screen clock is placed for one particular wallpaper. Move it with
  `noctalia msg lockscreen-widgets-edit`.

## Not included

Wallpapers and the profile picture (other people's art), and `~/.local/state/noctalia`,
which holds account details, clipboard and notification history.

## Undo

Copy the files back from `~/.config/rice-backup-<date>/`. System files get a
`.bak-<date>` copy next to the original.
