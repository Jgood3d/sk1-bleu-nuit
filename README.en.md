# SK1 Bleu nuit

[Français](README.md) · **English** · [Português](README.pt.md)

New dark-blue interface for the stock **Two Trees SK1** touchscreen, with an open program that talks to Moonraker and Klipper.

![Preview](docs/apercu-en.png)

> [!WARNING]
> **Install at your own risk.** The screen is completely rewritten. A power cut, a wrong screen model or a damaged file can make it unusable. So far the French version has been installed on **one SK1 only**; the English version has only been simulated. This project is not made or endorsed by Two Trees. No warranty (see the license).
>
> **The STOP button goes through Klipper.** It does not replace the power switch: never leave the machine heating unattended.

## Features
- Temperatures, print progress, files with thumbnails, pause, resume, cancel
- Live tuning: Z-offset, speed, flow, fan
- Filament, moves, calibrations, paper Z-offset, macros
- Wi-Fi setup with on-screen keyboard
- **STOP** button (Klipper emergency stop, single tap)

## Requirements
- Screen **TJC4827X243_011C**, 480 × 272, on `/dev/ttyS1`
- Working Klipper and Moonraker, Python 3.7+, `python3-venv`, SSH and `sudo`
- **Your original `LKS.tft` as a backup. No backup, no installation.** It belongs to the manufacturer and is not provided here: ask Two Trees for it.

Tested with Klipper v0.14.0-18, Moonraker v0.11.0-31, Debian 10 (stock image).

Names expected in your Klipper config:

- `[output_pin caselight]`, `[filament_switch_sensor fila]`, `[z_tilt]`, `[bed_mesh]`, `[probe]`
- `[fan]`, `[fan_generic Side_fan]`, `[fan_generic Filter_fan]`
- `LOAD_MATERIAL`, `UNLOAD_MATERIAL`, `PAUSE`, `RESUME`, `CANCEL_PRINT`

If yours differ, edit `langues/en/sk1tela.py`. The nozzle is heated (`M109`) **before** the filament macros are called.

## Installation
No print running, heaters off.

```bash
git clone https://github.com/Jgood3d/sk1-bleu-nuit.git
cd sk1-bleu-nuit
bash installer.sh essai --langue en                         # checks only, screen untouched
bash installer.sh installer /path/LKS.tft --langue en     # about 3 minutes
```

**Do not cut the power during the upload.** If SSH drops, the upload continues.

First tests: STOP while idle then "Restart firmware"; "Home all" with a hand near the switch; load and unload (the nozzle must heat before the filament moves); a small print with pause, resume and cancel.

## Back to the original screen
```bash
bash installer.sh retour --langue en                        # about 20 minutes
```

## Troubleshooting
- **Upload interrupted or frozen screen**: turn off for 30 seconds, turn on, run the same command again.
- **Screen completely dead**: unplug the machine, remove the screen, put `LKS.tft` alone on a FAT32 microSD in the slot at the back, power on and wait for 100%.
- **Log**: `sudo journalctl -u sk1-bleu-nuit.service -n 40 --no-pager`
- **Wording**: texts are in `source/traductions.txt`, corrections welcome.

## Credits and license
Derived from **[twotreesSk1-Rebuild](https://github.com/sanderethx/twotreesSk1-Rebuild) by SanderEthx** (interface design, image generator, screen program). Thank you!

Modified in December 2026: translations, theme, logo, STOP button, installer, SK1 macros. Made with the help of Claude (Anthropic).

**GPL-3.0**, see [LICENSE](LICENSE). Inter font under the OFL. Not affiliated with Two Trees.
