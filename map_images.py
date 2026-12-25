import os, re

# Collect all image files
image_map = {}
base = r"assets\images"
for root, dirs, files in os.walk(base):
    for f in files:
        if f.lower().endswith(('.jpg', '.png', '.jpeg')):
            full_path = os.path.join(root, f).replace('\\', '/')
            name_key = os.path.splitext(f)[0].lower().replace('-', ' ').replace('_', ' ')
            image_map[full_path] = name_key

print(f"Total images collected: {len(image_map)}")
