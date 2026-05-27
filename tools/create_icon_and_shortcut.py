"""
Generate a .ico file from the main character sprite and create a desktop shortcut.
"""
import os
import sys
from pathlib import Path

try:
    from PIL import Image, ImageDraw, ImageFont
except ImportError:
    print("ERROR: Pillow is required. Install with: pip install Pillow")
    sys.exit(1)

# Paths
PROJECT_DIR = Path(__file__).resolve().parent.parent
CHAR_SPRITE = PROJECT_DIR / "Assets" / "Characters" / "charlie_mob_boss_opera_singer.png"
ICON_OUTPUT = PROJECT_DIR / "icon.ico"
ICON_PNG = PROJECT_DIR / "icon.png"

def create_icon():
    """Create a .ico file from the character sprite, cropped and resized nicely."""
    if CHAR_SPRITE.exists():
        print(f"Using character sprite: {CHAR_SPRITE}")
        img = Image.open(CHAR_SPRITE).convert("RGBA")
        
        # If it's a sprite sheet, crop to the first frame (assume square-ish frame)
        w, h = img.size
        if w > h:
            # Likely a horizontal sprite sheet - take the first frame
            frame_size = h
            img = img.crop((0, 0, frame_size, frame_size))
        elif h > w * 1.5:
            # Tall sprite sheet - take top portion
            img = img.crop((0, 0, w, w))
        
        # Find the bounding box of non-transparent pixels and crop to content
        bbox = img.getbbox()
        if bbox:
            img = img.crop(bbox)
        
        # Add some padding
        w, h = img.size
        max_dim = max(w, h)
        padded = Image.new("RGBA", (max_dim, max_dim), (0, 0, 0, 0))
        offset_x = (max_dim - w) // 2
        offset_y = (max_dim - h) // 2
        padded.paste(img, (offset_x, offset_y))
        img = padded
    else:
        print(f"Character sprite not found at {CHAR_SPRITE}")
        print("Generating a stylized text icon instead...")
        img = generate_text_icon()

    # Save as PNG (for Godot project icon)
    img_256 = img.resize((256, 256), Image.Resampling.LANCZOS)
    img_256.save(ICON_PNG, "PNG")
    print(f"Saved PNG icon: {ICON_PNG}")

    # Save as .ico with multiple sizes for Windows
    sizes = [(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)]
    icon_images = []
    for size in sizes:
        resized = img.resize(size, Image.Resampling.LANCZOS)
        icon_images.append(resized)
    
    icon_images[0].save(
        ICON_OUTPUT,
        format="ICO",
        sizes=sizes,
        append_images=icon_images[1:]
    )
    print(f"Saved ICO icon: {ICON_OUTPUT}")
    return ICON_OUTPUT


def generate_text_icon():
    """Fallback: generate a simple styled icon with the game initials."""
    size = 256
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    # Dark background circle
    margin = 10
    draw.ellipse(
        [margin, margin, size - margin, size - margin],
        fill=(30, 30, 45, 255),
        outline=(200, 160, 60, 255),
        width=6
    )
    
    # Draw "PR" text (Protection Racket)
    try:
        font = ImageFont.truetype("arial.ttf", 100)
    except (OSError, IOError):
        font = ImageFont.load_default()
    
    text = "PR"
    bbox = draw.textbbox((0, 0), text, font=font)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    tx = (size - tw) // 2
    ty = (size - th) // 2 - 10
    draw.text((tx, ty), text, fill=(200, 160, 60, 255), font=font)
    
    return img


def create_desktop_shortcut():
    """Create a Windows desktop shortcut (.lnk) using PowerShell."""
    desktop = Path(os.environ.get("USERPROFILE", "~")) / "Desktop"
    shortcut_path = desktop / "Protection Racket.lnk"
    
    # Find the Godot executable from run.bat
    godot_exe = r"C:\tools\Godot\Godot_v4.6.3-stable_mono_win64\Godot_v4.6.3-stable_mono_win64_console.exe"
    
    # Use the non-console version if available for cleaner launch
    godot_exe_noconsole = godot_exe.replace("_console.exe", ".exe")
    if os.path.exists(godot_exe_noconsole):
        target = godot_exe_noconsole
    else:
        target = godot_exe
    
    arguments = f'--path "{PROJECT_DIR}"'
    icon_path = str(ICON_OUTPUT)
    working_dir = str(PROJECT_DIR)
    
    # PowerShell script to create the shortcut
    ps_script = f'''
$WshShell = New-Object -ComObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut("{shortcut_path}")
$Shortcut.TargetPath = "{target}"
$Shortcut.Arguments = '--path "{PROJECT_DIR}"'
$Shortcut.WorkingDirectory = "{working_dir}"
$Shortcut.IconLocation = "{icon_path}, 0"
$Shortcut.Description = "Protection Racket - A Zelda II-style action RPG"
$Shortcut.Save()
'''
    
    # Write temp ps1 and execute
    ps_file = PROJECT_DIR / "tools" / "_create_shortcut.ps1"
    ps_file.write_text(ps_script, encoding="utf-8")
    
    ret = os.system(f'powershell -ExecutionPolicy Bypass -File "{ps_file}"')
    ps_file.unlink()  # Clean up temp file
    
    if ret == 0:
        print(f"Desktop shortcut created: {shortcut_path}")
    else:
        print(f"Failed to create shortcut (exit code {ret})")
        print(f"You can manually create a shortcut to: {target}")
        print(f"  Arguments: {arguments}")
        print(f"  Icon: {icon_path}")


if __name__ == "__main__":
    print("=== Protection Racket - Icon & Shortcut Creator ===\n")
    create_icon()
    print()
    create_desktop_shortcut()
    print("\nDone!")
