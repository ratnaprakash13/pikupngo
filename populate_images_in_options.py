import os, re

target_file = r"lib\screens\new_shipment_screen.dart"

with open(target_file, "r", encoding="utf-8") as f:
    content = f.read()

# Collect all available images
base_img_dir = r"assets\images"
available_images = []
for root, dirs, files in os.walk(base_img_dir):
    for f in files:
        if f.lower().endswith(('.jpg', '.png', '.jpeg')):
            full_path = os.path.join(root, f).replace('\\', '/')
            available_images.append(full_path)

cat_folder_map = {
    'Bed': 'beds',
    'Sofa': 'sofas',
    'Table': 'tables',
    'Chair': 'chairs',
    'Cabinet': 'cabinets',
    'Refrigerator': 'appliances/refrigerators',
    'Washing Machine': 'appliances/washers',
    'Microwave': 'appliances/microwaves',
    'Dishwasher': 'appliances/dishwashers',
    'TV': 'electronics/tvs',
    'Home Theater': 'electronics/home-theaters',
    'Sound System': 'electronics/sound-systems',
    'Projector': 'electronics/projectors',
    'DVD/Blu-ray': 'electronics/media-players',
    'Lawn Mower': 'outdoor/lawn-mowers',
    'Grill': 'outdoor/grills',
    'Patio Set': 'outdoor/patio-sets',
    'Garden Tools': 'outdoor/garden-tools',
    'Snow Blower': 'outdoor/snow-blowers',
    'Bicycle': 'sporting/bicycles',
    'Treadmill': 'sporting/treadmills',
    'Elliptical': 'sporting/ellipticals',
    'Golf Clubs': 'sporting/golf-clubs',
    'Skis': 'sporting/skis',
    'Vase': 'antiques/vases',
    'Clock': 'antiques/clocks',
    'Porcelain': 'antiques/porcelain',
    'Furniture (Antique)': 'antiques/furniture',
    'Collectible': 'antiques/collectibles',
    'Painting': 'art-glass/paintings',
    'Sculpture': 'art-glass/sculptures',
    'Glassware': 'art-glass/glassware',
    'Framed Art': 'art-glass/framed-art',
    'Mirror': 'art-glass/mirrors',
    'Upright Piano': 'pianos/upright',
    'Grand Piano': 'pianos/grand',
    'Digital Piano': 'pianos/digital',
    'Player Piano': 'pianos/player',
    'Pool Table 7ft': 'pool-tables/7ft',
    'Pool Table 8ft': 'pool-tables/8ft',
    'Pool Table 9ft': 'pool-tables/9ft',
    'Coin Operated': 'pool-tables/coin-operated',
}

def find_best_image(category, name):
    name_clean = re.sub(r'[^a-zA-Z0-9 ]', '', name.lower())
    words = [w for w in name_clean.split() if w not in ['a', 'the', 'and', 'or', 'in', 'of', 'with', 'for', 'to']]

    target_folder = cat_folder_map.get(category, '')
    candidates = [img for img in available_images if target_folder in img] if target_folder else available_images

    best_img = None
    best_score = 0
    for img in candidates:
        fn = os.path.basename(img).lower().replace('-', ' ').replace('_', ' ')
        score = sum(1 for w in words if w in fn)
        if score > best_score:
            best_score = score
            best_img = img

    if not best_img and candidates:
        best_img = candidates[0]
    return best_img

# Find the _sizeOptionsMap section
start_marker = "final Map<String, List<_FurnitureSizeOption>> _sizeOptionsMap = const {"
end_marker = "  };\n\n  // Preferred Pickup Option"

start_idx = content.find(start_marker)
end_idx = content.find(end_marker)

if start_idx == -1 or end_idx == -1:
    print(f"Could not find _sizeOptionsMap section! start={start_idx}, end={end_idx}")
    exit(1)

map_code = content[start_idx:end_idx]

# Remove 'const' before { because _FurnitureSizeOption instances will have string image paths
new_map_code = map_code.replace("const {", "{")

current_category = None
updated_lines = []

for line in new_map_code.split("\n"):
    # Detect category key e.g. 'Bed': [
    cat_match = re.match(r"\s*'([^']+)':\s*\[", line)
    if cat_match:
        current_category = cat_match.group(1)
        updated_lines.append(line)
        continue

    # Detect _FurnitureSizeOption line
    opt_match = re.search(r"_FurnitureSizeOption\((.*)\),?", line)
    if opt_match and current_category:
        opt_body = opt_match.group(1)
        # Extract name: '...'
        name_match = re.search(r"name:\s*'([^']+)'", opt_body)
        if name_match:
            opt_name = name_match.group(1)
            img_path = find_best_image(current_category, opt_name)
            if img_path:
                # Append image: '...' to the parameters
                if "image:" not in opt_body:
                    # insert before the closing or after icons: [...]
                    new_opt_body = opt_body.rstrip() + f", image: '{img_path}'"
                    line = line.replace(opt_body, new_opt_body)

    updated_lines.append(line)

new_map_section = "\n".join(updated_lines)

content = content[:start_idx] + new_map_section + content[end_idx:]

with open(target_file, "w", encoding="utf-8") as f:
    f.write(content)

print(f"Successfully populated images for all categories in _sizeOptionsMap!")
