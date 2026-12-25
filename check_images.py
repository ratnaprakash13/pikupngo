import os

base = r"assets\images"
for root, dirs, files in os.walk(base):
    img_files = [f for f in files if f.lower().endswith(('.jpg', '.png', '.jpeg'))]
    if img_files:
        rel_dir = root.replace('\\', '/')
        print(f"\n{rel_dir} ({len(img_files)} images):")
        for f in img_files[:5]:
            print(f"  {f}")
        if len(img_files) > 5:
            print(f"  ... and {len(img_files)-5} more")
