"""OpenMono Nerd + D2Coding 한글 -> OpenMono D2 Nerd. (pip install fonttools)

usage: build.py <OpenMonoNerd-*.ttf> <D2CodingLigatureNerdFont-*.ttf> <out.ttf> [scale]
원본 버전과 스타일 짝은 README.md 참고.
"""
import sys
from fontTools.ttLib import TTFont
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen

base_path, d2_path, out_path = sys.argv[1:4]
SCALE = float(sys.argv[4]) if len(sys.argv) > 4 else 1.08
CELL_SRC, CELL_DST = 500, 600

RANGES = [
    (0x1100, 0x11FF),   # Hangul Jamo
    (0x3000, 0x303F),   # CJK symbols and punctuation
    (0x3130, 0x318F),   # Hangul compatibility Jamo
    (0x3200, 0x32FF),   # Enclosed CJK letters
    (0xA960, 0xA97F),   # Hangul Jamo Extended-A
    (0xAC00, 0xD7A3),   # Hangul syllables
    (0xD7B0, 0xD7FF),   # Hangul Jamo Extended-B
    (0xFF00, 0xFFEF),   # Halfwidth and fullwidth forms
]

base = TTFont(base_path)
d2 = TTFont(d2_path)
base_cmap = base.getBestCmap()
d2_cmap = d2.getBestCmap()
d2_gs = d2.getGlyphSet()
d2_hmtx = d2["hmtx"]

glyf = base["glyf"]
hmtx = base["hmtx"]
order = list(base.getGlyphOrder())
existing = set(order)
new_map = {}

for lo, hi in RANGES:
    for cp in range(lo, hi + 1):
        if cp in base_cmap or cp not in d2_cmap:
            continue
        src = d2_cmap[cp]
        adv_src = d2_hmtx[src][0]
        cells = max(1, round(adv_src / CELL_SRC))
        adv_dst = cells * CELL_DST
        dx = (adv_dst - adv_src * SCALE) / 2

        rec = DecomposingRecordingPen(d2_gs)
        d2_gs[src].draw(rec)
        tt = TTGlyphPen(None)
        rec.replay(TransformPen(tt, (SCALE, 0, 0, SCALE, dx, 0)))
        g = tt.glyph()

        name = "uni%04X" % cp if cp <= 0xFFFF else "u%05X" % cp
        while name in existing:
            name += ".d2"
        existing.add(name)
        order.append(name)
        glyf[name] = g
        g.recalcBounds(glyf)
        hmtx[name] = (adv_dst, g.xMin if g.numberOfContours else 0)
        new_map[cp] = name

base.setGlyphOrder(order)
glyf.glyphOrder = order

for table in base["cmap"].tables:
    if not table.isUnicode():
        continue
    for cp, name in new_map.items():
        if table.format == 4 and cp > 0xFFFF:
            continue
        table.cmap[cp] = name

for tag in ("hdmx", "LTSH", "VDMX", "DSIG"):
    if tag in base:
        del base[tag]

os2 = base["OS/2"]
os2.ulUnicodeRange1 |= 1 << 28          # Hangul Jamo
os2.ulUnicodeRange2 |= (1 << 20) | (1 << 24)  # CJK symbols, Hangul syllables
os2.ulCodePageRange1 |= 1 << 19         # Korean Wansung

for rec in base["name"].names:
    s = rec.toUnicode()
    s2 = s.replace("OpenMonoNerd", "OpenMonoD2Nerd").replace("OpenMono Nerd", "OpenMono D2 Nerd")
    if s2 != s:
        rec.string = s2

base.save(out_path)
print(out_path, "added", len(new_map), "glyphs; total", len(order))
