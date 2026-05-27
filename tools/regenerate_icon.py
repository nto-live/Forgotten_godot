"""Regenerate icon.ico with proper multi-size embedding."""
from PIL import Image
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parent.parent
CHAR_SPRITE = PROJECT_DIR / "Assets" / "Characters" / "charlie_mob_boss_opera_singer.png"
ICON_OUTPUT = PROJECT_DIR / "icon.ico"
ICON_PNG = PROJECT_DIR / "icon.png"

img = Image.open(CHAR_SPRITE).convert("RGBA")
print(f"Source: {img.size}")

# Crop to bounding box of content
bbox = img.getbbox()
if bbox:
    img = img.crop(bbox)
    print(f"After crop: {img.size}")

# Make square with padding
w, h = img.size
max_dim = max(w, h)
padding = int(max_dim * 0.1)
canvas_size = max_dim + padding * 2
padded = Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))
padded.paste(img, ((canvas_size - w) // 2, (canvas_size - h) // 2))

# Save 256x256 PNG for Godot
img_256 = padded.resize((256, 256), Image.Resampling.NEAREST)  # NEAREST for pixel art
img_256.save(ICON_PNG, "PNG")
print(f"Saved: {ICON_PNG} ({ICON_PNG.stat().st_size} bytes)")

# Save .ico with multiple sizes
# Pillow ICO requires sizes parameter as list of tuples
sizes = [(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)]
img_256.save(
    ICON_OUTPUT,
    format="ICO",
    sizes=sizes
)
print(f"Saved: {ICON_OUTPUT} ({ICON_OUTPUT.stat().st_size} bytes)")
print("Done!")
