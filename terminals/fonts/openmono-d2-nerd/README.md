# OpenMono D2 Nerd

The font used by the Windows Alacritty config: Latin letters, symbols and icons from OpenMono Nerd,
Hangul from D2Coding. Four styles: Regular, Bold, Italic, Bold Italic.

## Install

- **WSL**: `termkit install` / `termkit update` install it for your Windows user when Alacritty is
  found. No admin rights needed. `termkit doctor` checks it. Restart Alacritty afterwards.
- **By hand**: select the four `.ttf` files, right-click, **Install** (Windows), or copy them to
  `~/Library/Fonts` (macOS) or `~/.local/share/fonts` and run `fc-cache -f` (Linux).

## Sources

| Part | Source | License | Notice |
|---|---|---|---|
| Latin, symbols | [OpenMono Nerd 1.001](https://github.com/anomalyco/openmono/releases/tag/v1.001) (built on Iosevka) | SIL OFL 1.1 | [OpenMono-OFL.txt](./licenses/OpenMono-OFL.txt) |
| Hangul, CJK punctuation, full-width forms | [D2Coding](https://github.com/naver/d2codingfont), taken from the Nerd Fonts build `D2CodingLigature Nerd Font` | SIL OFL 1.1, Reserved Font Names `D2Coding`, `D2Coding-Bold` | [D2Coding-OFL.txt](./licenses/D2Coding-OFL.txt) |
| Icons | 16 Nerd Fonts icon sets, already in OpenMono Nerd | Listed per set | [NERD-FONTS.md](./NERD-FONTS.md) |

## License

This font is a modified version and is released under the
[SIL Open Font License 1.1](./licenses/OpenMono-OFL.txt), not the license of the rest of termkit.
The icons keep the licenses listed in `NERD-FONTS.md`.

- Use, change and share it freely, including at work. Do not sell the font files on their own.
- Keep `NERD-FONTS.md` and the `licenses` folder with the font files when you pass them on.
- A changed version must stay under the OFL and must not be named `D2Coding` or `D2Coding-Bold`.
- It is not made or endorsed by Anomaly, NAVER or Nerd Fonts.

## Changes from the sources

[`build.py`](./build.py) made the files (2026-12-04):

- Added 11,474 D2Coding glyphs that OpenMono Nerd does not have. No OpenMono glyph was replaced.
- Scaled those glyphs by 1.08 and centered them in OpenMono's 600-unit cell (Hangul takes two cells).
- Renamed the family from `OpenMono Nerd` to `OpenMono D2 Nerd`.
- D2Coding has no italic, so Italic uses its Regular Hangul and Bold Italic uses its Bold Hangul.
