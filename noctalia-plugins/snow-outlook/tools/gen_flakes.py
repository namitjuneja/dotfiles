import sys
from PIL import Image, ImageFont, ImageDraw, ImageChops
import json
cp = int(json.load(open('/usr/share/noctalia/assets/fonts/tabler.json'))['snowflake']['codepoint'][2:], 16)
OUT = sys.argv[1]
SNOW = (0xFF, 0xEF, 0x00)
S, N, GHOST = 1024, 192, 0.32
f = ImageFont.truetype("/usr/share/noctalia/assets/fonts/noctalia-tabler.ttf", 640)
m = Image.new("L", (S, S), 0)
ImageDraw.Draw(m).text((S // 2, S // 2), chr(cp), font=f, fill=255, anchor="mm")
bx = m.getbbox(); cx, cy = (bx[0] + bx[2]) / 2, (bx[1] + bx[3]) / 2
R = (bx[2] - bx[0]) / 2
def level(frac):
    disc = Image.new("L", (S, S), 0)
    r = frac * R
    ImageDraw.Draw(disc).ellipse((cx - r, cy - r, cx + r, cy + r), fill=255)   # radial fill from the centre
    lit = ImageChops.multiply(m, disc)
    ghost = m.point(lambda v: int(v * GHOST))
    return ImageChops.lighter(ghost, lit)
def save(a, name):
    img = Image.new("RGBA", (S, S), SNOW + (0,)); img.putalpha(a)
    img.crop((192, 192, 832, 832)).resize((N, N), Image.LANCZOS).save(f"{OUT}/{name}.png")
save(level(0.34), "flake-flurries"); save(level(0.66), "flake-light"); save(level(1.2), "flake-snow")
