import sys
from PIL import Image, ImageFont, ImageDraw
FONT = "/usr/share/noctalia/assets/fonts/noctalia-tabler.ttf"
OUT = sys.argv[1]
RAIN = (0x5B, 0xC0, 0xEB)
S, N = 1024, 192          # supersampled canvas -> final size
f = ImageFont.truetype(FONT, 640)

def mask(cp):
    im = Image.new("L", (S, S), 0)
    ImageDraw.Draw(im).text((S // 2, S // 2), chr(cp), font=f, fill=255, anchor="mm")
    return im

outline, solid = mask(0xEA97), mask(0xEE80)
bx = solid.getbbox()                       # droplet extent, used for the water level
def level(frac):
    cut = int(bx[3] - frac * (bx[3] - bx[1]))
    water = solid.copy()
    ImageDraw.Draw(water).rectangle((0, 0, S, cut), fill=0)   # keep only below the water line
    out = Image.new("L", (S, S), 0)
    out.paste(255, mask=outline); out.paste(255, mask=water)
    return out
def save(m, name):
    # tabler icons sit on a 24 grid; keep the same em box so the image lines up with glyphs
    img = Image.new("RGBA", (S, S), RAIN + (0,)); img.putalpha(m)
    img.crop((192, 192, 832, 832)).resize((N, N), Image.LANCZOS).save(f"{OUT}/{name}.png")
save(level(0.35), "droplet-showers")
save(level(0.65), "droplet-rain")
save(solid, "droplet-heavy")
print(bx)
