import json, random, shutil, os

src_dir = r'C:\Users\j_wit\Music\lmd_full'
dst_dir = r'c:\__repo\games\Game_Untitled_GoDot\music\midi'
json_path = os.path.join(src_dir, 'md5_to_paths.json')

# Load the JSON
with open(json_path, 'r') as f:
    data = json.load(f)

keys = list(data.keys())
print(f"Total songs in JSON: {len(keys)}")

# Select 144 random
selected = random.sample(keys, 144)

# Ensure destination exists
os.makedirs(dst_dir, exist_ok=True)

# Clear any existing files in midi folder first
for f in os.listdir(dst_dir):
    fp = os.path.join(dst_dir, f)
    if os.path.isfile(fp):
        os.remove(fp)

copied = 0
missing = 0

for md5 in selected:
    # Files are stored as {first_hex_char}/{md5}.mid
    src_path = os.path.join(src_dir, md5[0], md5 + '.mid')
    if os.path.exists(src_path):
        shutil.copy2(src_path, dst_dir)
        copied += 1
    else:
        missing += 1

print(f"Copied: {copied}")
print(f"Missing: {missing}")
print(f"Files in midi folder: {len(os.listdir(dst_dir))}")
