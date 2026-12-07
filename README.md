# LOWERES // CRIMSON EYE

Animated crimson ASCII eye wallpaper for KDE Plasma 6.

## Features

- Crimson iris with vertical pupil
- Animated ASCII graphics
- Cursor tracking via KWin and D-Bus (experimental)
- Configurable blinking
- Digital glitch effects
- CRT scanlines
- Adjustable brightness and eye size
- Adjustable ASCII density
- 15, 30 and 60 FPS modes

## Requirements

- KDE Plasma 6
- KWin / Wayland
- Python 3
- Python D-Bus
- PyGObject
- Qt 6

## Installation on Arch Linux

Install dependencies:

    sudo pacman -S --needed python-dbus python-gobject

Clone the repository:

    git clone https://github.com/optikal08/loweres-crimson-eye.git
    cd loweres-crimson-eye

Install the wallpaper:

    kpackagetool6 -t Plasma/Wallpaper -i plasma-wallpaper

If already installed, replace -i with -u.

Select Loweres Crimson Eye in KDE wallpaper settings.

Global cursor tracking requires the experimental
cursor bridge included in the bridge directory.

## Project status

Version 1.3.0 — experimental pre-release.

## Credits

Original project:
https://github.com/excepterr/asciieye

Original developer: excepterr

Crimson Eye modifications: Loweres (optikal08)

## License

MIT. See LICENSE.

## Version 1.4.0

- Independent automatic and click-triggered blinking.
- Desktop-only left mouse click detection.
- Configurable blink duration and interval.
- Automatic detection of compatible mouse devices.
- KWin window geometry filtering.

### Arch Linux dependencies

    sudo pacman -S --needed python-dbus python-gobject python-evdev

Click detection requires read access to compatible mouse devices.
Running the bridge as root is not recommended.

### Known limitations

- Desktop icons and widgets may trigger blinking.
- Window filtering is based on window geometry.
- Multiple virtual desktops require further testing.

## Windows edition

The Windows edition is currently under development.
