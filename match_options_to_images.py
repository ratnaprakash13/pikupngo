import os, re

base_img_dir = r"assets\images"
available_images = []
for root, dirs, files in os.walk(base_img_dir):
    for f in files:
        if f.lower().endswith(('.jpg', '.png', '.jpeg')):
            full_path = os.path.join(root, f).replace('\\', '/')
            available_images.append(full_path)

print(f"Total available images: {len(available_images)}")

def find_best_image(category, name):
    name_clean = re.sub(r'[^a-zA-Z0-9 ]', '', name.lower())
    words = [w for w in name_clean.split() if w not in ['a', 'the', 'and', 'or', 'in', 'of', 'with', 'for', 'to']]

    # Specific category folders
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

    target_folder = cat_folder_map.get(category, '')
    candidates = [img for img in available_images if target_folder in img] if target_folder else available_images

    # Match score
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

# Test a few
tests = [
    ('Sofa', 'Standard 3-Seater'),
    ('Sofa', 'Loveseat / 2-Seater'),
    ('Bed', 'Queen Bed'),
    ('Bed', 'Twin Bed'),
    ('Table', 'Dining Table (4-Seater)'),
    ('Chair', 'Armchair / Accent Chair'),
    ('Refrigerator', 'French Door Refrigerator'),
    ('TV', '55" 4K UHD TV'),
]
for cat, name in tests:
    print(f"{cat} - {name} => {find_best_image(cat, name)}")
