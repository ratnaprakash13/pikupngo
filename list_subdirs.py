import os

base = r"assets\images"
subdirs = set()
for root, dirs, files in os.walk(base):
    for f in files:
        if f.lower().endswith(('.jpg', '.png', '.jpeg', '.svg', '.webp')):
            subdirs.add(root.replace('\\', '/'))

print("Found image directories:")
for s in sorted(subdirs):
    print(f"    - {s}/")
