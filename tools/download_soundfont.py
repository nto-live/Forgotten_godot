"""Download a free General MIDI soundfont for MIDI rendering."""
import urllib.request
import os

# MuseScore's General MIDI soundfont (small, good quality, public domain)
# Using the TimGM6mb soundfont - ~6MB, decent quality GM set
url = "https://sourceforge.net/p/mscore/code/HEAD/tree/trunk/mscore/share/sound/TimGM6mb.sf2?format=raw"

# Alternative: FluidR3_GM (larger but better)
# Using a mirror of TimGM6mb which is reliable
url = "https://raw.githubusercontent.com/wiki/FluidSynth/fluidsynth/Soundfonts/TimGM6mb.sf2"

output_dir = os.path.dirname(os.path.abspath(__file__))
output_path = os.path.join(output_dir, "TimGM6mb.sf2")

if os.path.exists(output_path):
    print(f"Soundfont already exists: {output_path}")
else:
    print(f"Downloading soundfont to {output_path}...")
    try:
        urllib.request.urlretrieve(url, output_path)
        print(f"Done! Size: {os.path.getsize(output_path)} bytes")
    except Exception as e:
        print(f"Download failed: {e}")
        print("Please manually download a GM soundfont (.sf2) and place it in this folder.")
