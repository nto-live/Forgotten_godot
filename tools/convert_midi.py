"""Convert MIDI files to OGG using FluidSynth."""
import subprocess
import os
import sys

FLUIDSYNTH = r"C:\tools\fluidsynth\bin\fluidsynth.exe"
SOUNDFONT = r"C:\__repo\games\Game_Untitled_GoDot\tools\GeneralUser.sf2"
MIDI_DIR = r"C:\__repo\games\Game_Untitled_GoDot\Assets\music"
OUTPUT_DIR = r"C:\__repo\games\Game_Untitled_GoDot\audio\music"

os.makedirs(OUTPUT_DIR, exist_ok=True)

# Check soundfont exists
if not os.path.exists(SOUNDFONT):
    print(f"ERROR: Soundfont not found at {SOUNDFONT}")
    print("Downloading TimGM6mb.sf2...")
    import urllib.request
    url = "https://raw.githubusercontent.com/FluidSynth/fluidsynth/master/sf2/VintageDreamsWaves-v2.sf2"
    # Try a small reliable soundfont
    try:
        urllib.request.urlretrieve(
            "https://github.com/FluidSynth/fluidsynth/raw/master/sf2/VintageDreamsWaves-v2.sf2",
            SOUNDFONT
        )
        print(f"Downloaded: {os.path.getsize(SOUNDFONT)} bytes")
    except Exception as e:
        print(f"Download failed: {e}")
        print("Please place a .sf2 soundfont file at:", SOUNDFONT)
        sys.exit(1)

# Find all MIDI files
midi_files = [f for f in os.listdir(MIDI_DIR) if f.lower().endswith(('.mid', '.midi'))]
print(f"Found {len(midi_files)} MIDI files in {MIDI_DIR}")

for midi_file in midi_files:
    midi_path = os.path.join(MIDI_DIR, midi_file)
    base_name = os.path.splitext(midi_file)[0]
    wav_path = os.path.join(OUTPUT_DIR, base_name + ".wav")
    ogg_path = os.path.join(OUTPUT_DIR, base_name + ".ogg")

    print(f"\nConverting: {midi_file}")

    # Step 1: MIDI -> WAV using FluidSynth
    cmd = [
        FLUIDSYNTH,
        "-ni",          # No interactive mode
        SOUNDFONT,      # Soundfont
        midi_path,      # Input MIDI
        "-F", wav_path, # Output WAV
        "-r", "44100",  # Sample rate
    ]
    print(f"  Running: {' '.join(cmd)}")
    result = subprocess.run(cmd, capture_output=True, text=True)
    if result.returncode != 0:
        print(f"  ERROR: {result.stderr}")
        continue

    if os.path.exists(wav_path):
        size = os.path.getsize(wav_path)
        print(f"  WAV created: {size} bytes")
        # For now just keep as WAV - Godot can load WAV directly
        # OGG conversion would need ffmpeg or oggenc
        print(f"  Output: {wav_path}")
    else:
        print(f"  ERROR: WAV file not created")

print("\nDone! WAV files are in:", OUTPUT_DIR)
print("Note: Godot can import WAV files directly.")
print("For OGG, install ffmpeg and run: ffmpeg -i input.wav -c:a libvorbis -q:a 4 output.ogg")
