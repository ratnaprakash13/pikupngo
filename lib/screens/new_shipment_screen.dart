import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';
import '../services/google_maps_service.dart';
import '../services/auth_service.dart';
import '../services/api_config.dart';

class NewShipmentScreen extends StatefulWidget {
  const NewShipmentScreen({super.key});

  @override
  State<NewShipmentScreen> createState() => _NewShipmentScreenState();
}

class _NewShipmentScreenState extends State<NewShipmentScreen> {
  final _formKey = GlobalKey<FormState>();

  // Categories & Subcategories Data
  final Map<String, List<String>> _categoryData = {
    'Vehicles & Boats': [
      'Cars & Light Trucks',
      'Motorcycles & Mopeds',
      'Powerboats',
      'Sailboats',
      'Personal Watercrafts & Other Boats',
      'Recreational Vehicles',
      'ATVs & Power Sports',
      'Commercial Trucks',
      'Farm Equipment',
      'Construction Equipment',
      'Vehicle & Boat Parts',
      'Trailers & Other Vehicles'
    ],
    'Household Items': [
      'Furniture',
      'Appliances',
      'Home Electronics',
      'Outdoor Equipment',
      'Sporting Equipment',
      'Antiques',
      'Art & Glass',
      'Pianos',
      'Pool Tables'
    ],
    'Moves / Relocate': [
      'Small Studio',
      'Large Studio, 1 Bedroom Apt',
      '2 Bedroom Apartment',
      '3 Bedroom Apt, 2 Bedroom House',
      '3 Bedroom House',
      '4 Bedroom House',
      'Office'
    ],
    'Heavy Equipment': [
      'Construction Equipment',
      'Farm Equipment',
      'Industrial Machinery',
      'Other Heavy Equipment'
    ],
    'Freight': [
      'LTL New Commercial Goods',
      'LTL Used Commercial Goods',
      'LTL Wine, Liquor, Beer, Spirits',
      'FTL'
    ],
    'Animals': [
      'Dogs',
      'Cats',
      'Horses',
      'Livestock & Other Animals'
    ],
    'Containers': [
      '20ft Container',
      '40ft Container',
      'Other Container Types'
    ],
    'Other': ['Miscellaneous Items']
  };

  // Predefined Item Types for Subcategories (matches Angular household-form.component.ts)
  final List<String> _furnitureTypes = const ['Sofa', 'Bed', 'Table', 'Chair', 'Cabinet', 'Other'];
  final List<String> _appliancesTypes = const ['Refrigerator', 'Washing Machine', 'Microwave', 'Dishwasher', 'Other'];
  final List<String> _electronicsTypes = const ['TV', 'Home Theater', 'Sound System', 'Projector', 'DVD/Blu-ray', 'Other'];
  final List<String> _outdoorEquipmentTypes = const ['Lawn Mower', 'Grill', 'Patio Set', 'Garden Tools', 'Snow Blower', 'Other'];
  final List<String> _sportingEquipmentTypes = const ['Bicycle', 'Treadmill', 'Elliptical', 'Golf Clubs', 'Skis', 'Other'];
  final List<String> _antiquesTypes = const ['Vase', 'Clock', 'Porcelain', 'Furniture (Antique)', 'Collectible', 'Other'];
  final List<String> _artGlassTypes = const ['Painting', 'Sculpture', 'Glassware', 'Framed Art', 'Mirror', 'Other'];
  final List<String> _pianosTypes = const ['Upright Piano', 'Grand Piano', 'Digital Piano', 'Player Piano', 'Other'];
  final List<String> _poolTablesTypes = const ['Pool Table 7ft', 'Pool Table 8ft', 'Pool Table 9ft', 'Coin Operated', 'Other'];

  final List<String> _movesTypes = const [
    'Small Move - Boxes',
    'Apartment Move - Furniture',
    'Large Move - Appliances',
    'Office Move - Desks & Chairs',
    'Full House Move'
  ];

  final List<String> _heavyEquipmentTypes = const [
    'Excavator',
    'Bulldozer',
    'Forklift',
    'Tractor',
    'Generator',
    'Industrial Press'
  ];

  final List<String> _freightTypes = const [
    'Palletized Goods',
    'Crated Goods',
    'Pallet - Electronics',
    'Pallet - Food & Beverage',
    'Full Truckload (FTL)'
  ];

  final List<String> _dogTypes = const [
    'Toy Dog', 'Small Dog', 'Medium Dog', 'Large Dog', 'Giant Dog'
  ];

  final List<String> _catTypes = const [
    'Short-Hair Cat', 'Medium-Hair Cat', 'Long-Hair Cat', 'Large Breed Cat', 'Small House Cat'
  ];

  final List<String> _horseTypes = const [
    'Miniature Horse', 'Pony', 'Quarter Horse', 'Arabian', 'Draft Horse'
  ];

  final List<String> _livestockTypes = const ['Goat', 'Sheep', 'Pig', 'Cow', 'Mixed Farm Animals'];

  final List<String> _containerTypes = const [
    '20ft Container - General',
    '40ft Container - General',
    'Refrigerated Container',
    'High Cube Container'
  ];

  List<String> _getTypeOptions(String? subcategory) {
    if (subcategory == null) return const [];
    final sub = subcategory.toLowerCase();

    if (sub.contains('furn')) return _furnitureTypes;
    if (sub.contains('appli')) return _appliancesTypes;
    if (sub.contains('elect')) return _electronicsTypes;
    if (sub.contains('outdoor')) return _outdoorEquipmentTypes;
    if (sub.contains('sport')) return _sportingEquipmentTypes;
    if (sub.contains('antique')) return _antiquesTypes;
    if (sub.contains('art') || sub.contains('glass')) return _artGlassTypes;
    if (sub.contains('piano')) return _pianosTypes;
    if (sub.contains('pool')) return _poolTablesTypes;

    if (sub.contains('studio') || sub.contains('bedroom') || sub.contains('office')) {
      return _movesTypes;
    }

    if (sub.contains('construction') || sub.contains('industrial') || sub.contains('farm')) {
      return _heavyEquipmentTypes;
    }

    if (sub.contains('ltl') || sub.contains('ftl') || sub.contains('freight')) {
      return _freightTypes;
    }

    if (sub.contains('dog')) return _dogTypes;
    if (sub.contains('cat')) return _catTypes;
    if (sub.contains('horse')) return _horseTypes;
    if (sub.contains('livestock')) return _livestockTypes;

    if (sub.contains('container')) return _containerTypes;

    return const [];
  }

  // Makes & Models Data
  final Map<String, List<String>> _carModelsByMake = {
    'Acura': ['ILX', 'TLX', 'RDX', 'MDX', 'NSX'],
    'Audi': ['A4', 'A6', 'Q5', 'Q7', 'Q8', 'e-tron'],
    'BMW': ['3 Series', '5 Series', '7 Series', 'X3', 'X5', 'X7', 'i4'],
    'Chevrolet': ['Malibu', 'Camaro', 'Corvette', 'Equinox', 'Tahoe', 'Silverado 1500'],
    'Dodge': ['Charger', 'Challenger', 'Durango', 'Hornet'],
    'Ford': ['Mustang', 'Bronco', 'Escape', 'Explorer', 'F-150', 'F-250'],
    'GMC': ['Terrain', 'Acadia', 'Yukon', 'Sierra 1500'],
    'Honda': ['Civic', 'Accord', 'CR-V', 'Pilot', 'Odyssey', 'Ridgeline'],
    'Hyundai': ['Elantra', 'Sonata', 'Tucson', 'Santa Fe', 'Palisade'],
    'Jeep': ['Compass', 'Cherokee', 'Grand Cherokee', 'Wrangler', 'Gladiator'],
    'Kia': ['K5', 'Sportage', 'Sorento', 'Telluride', 'EV6'],
    'Lexus': ['IS', 'ES', 'RX', 'NX', 'GX', 'LX'],
    'Mercedes-Benz': ['C-Class', 'E-Class', 'S-Class', 'GLC', 'GLE', 'GLS'],
    'Nissan': ['Altima', 'Maxima', 'Rogue', 'Pathfinder', 'Frontier', 'Titan'],
    'RAM': ['1500', '2500', '3500', 'ProMaster'],
    'Subaru': ['Impreza', 'Outback', 'Forester', 'Crosstrek'],
    'Tesla': ['Model 3', 'Model Y', 'Model S', 'Model X', 'Cybertruck'],
    'Toyota': ['Corolla', 'Camry', 'RAV4', 'Highlander', 'Tacoma', 'Tundra', '4Runner'],
    'Volkswagen': ['Jetta', 'Passat', 'Golf', 'Tiguan', 'Atlas'],
    'Other': ['Custom Build / Other']
  };

  final Map<String, List<String>> _motorcycleModelsByMake = {
    'BMW': ['G 310 R', 'R 1250 GS', 'S 1000 RR', 'R nineT'],
    'Ducati': ['Monster', 'Panigale V4', 'Multistrada V4', 'Scrambler'],
    'Harley-Davidson': ['Sportster S', 'Fat Boy 114', 'Street Glide', 'Road Glide'],
    'Honda': ['Grom', 'Rebel 300', 'CB650R', 'Africa Twin', 'Gold Wing'],
    'Indian': ['Scout Bobber', 'Chief', 'Chieftain', 'FTR 1200'],
    'Kawasaki': ['Z400', 'Ninja 650', 'Versys 650', 'Vulcan S', 'Ninja ZX-10R'],
    'KTM': ['Duke 390', '790 Duke', '890 Adventure'],
    'Suzuki': ['GSX-R750', 'V-Strom 650', 'SV650', 'Hayabusa'],
    'Triumph': ['Trident 660', 'Street Triple', 'Bonneville', 'Tiger 900'],
    'Yamaha': ['MT-07', 'R7', 'YZF-R1', 'Tenere 700'],
    'Other': ['Custom / Vintage']
  };

  // Form State
  String? _selectedCategory;
  String? _selectedSubcategory;
  
  // Dates
  DateTime? _fromDate;
  DateTime? _toDate;

  // Locations
  final TextEditingController _pickupAddressController = TextEditingController();
  final TextEditingController _deliveryAddressController = TextEditingController();
  String? _pickupPlaceId;
  String? _deliveryPlaceId;
  final FocusNode _pickupFocusNode = FocusNode();
  final FocusNode _deliveryFocusNode = FocusNode();

  @override
  void dispose() {
    _pickupFocusNode.dispose();
    _deliveryFocusNode.dispose();
    _pickupAddressController.dispose();
    _deliveryAddressController.dispose();
    super.dispose();
  }

  // Vehicle Forms State
  List<Map<String, dynamic>> _vehicleItems = [
    {'year': '2022', 'make': null, 'model': null, 'startsDrives': true, 'flatTires': false}
  ];

  // Household / General Items State
  List<Map<String, dynamic>> _householdItems = [
    {'type': '', 'length': '', 'width': '', 'height': '', 'sizeUnit': 'in', 'weight': '', 'weightUnit': 'lbs', 'quantity': 1}
  ];

  // Rebuild counters to dynamically refresh FormField values when programmatically populated
  List<int> _rebuildCounters = [0];

  final Map<String, List<_FurnitureSizeOption>> _sizeOptionsMap = {
    'Bed': [
      _FurnitureSizeOption(name: 'Twin Bed', length: '75', width: '38', height: '10', weight: '80', icons: [Icons.single_bed], image: 'assets/images/beds/twin-bed.jpg'),
      _FurnitureSizeOption(name: 'Twin XL Bed', length: '80', width: '38', height: '10', weight: '85', icons: [Icons.single_bed], image: 'assets/images/beds/twin-xl-bed.jpg'),
      _FurnitureSizeOption(name: 'Full / Double Bed', length: '75', width: '54', height: '12', weight: '100', icons: [Icons.single_bed], image: 'assets/images/beds/full-bed.jpg'),
      _FurnitureSizeOption(name: 'Queen Bed', length: '80', width: '60', height: '12', weight: '120', icons: [Icons.king_bed], image: 'assets/images/beds/queen-bed.jpg'),
      _FurnitureSizeOption(name: 'King Bed', length: '80', width: '76', height: '12', weight: '140', icons: [Icons.king_bed], image: 'assets/images/beds/california-king-bed.jpg'),
      _FurnitureSizeOption(name: 'California King Bed', length: '84', width: '72', height: '12', weight: '150', icons: [Icons.king_bed], image: 'assets/images/beds/california-king-bed.jpg'),
      _FurnitureSizeOption(name: 'Platform Bed', length: '82', width: '62', height: '36', weight: '140', icons: [Icons.bed], image: 'assets/images/beds/platform-bed.jpg'),
      _FurnitureSizeOption(name: 'Panel Bed', length: '84', width: '64', height: '50', weight: '160', icons: [Icons.bed], image: 'assets/images/beds/panel-bed.jpg'),
      _FurnitureSizeOption(name: 'Sleigh Bed', length: '88', width: '64', height: '48', weight: '190', icons: [Icons.bed], image: 'assets/images/beds/sleigh-bed.jpg'),
      _FurnitureSizeOption(name: 'Canopy Bed', length: '84', width: '64', height: '80', weight: '210', icons: [Icons.bed], image: 'assets/images/beds/canopy-bed.jpg'),
      _FurnitureSizeOption(name: 'Storage Bed', length: '84', width: '64', height: '45', weight: '240', icons: [Icons.bed], image: 'assets/images/beds/storage-bed.jpg'),
      _FurnitureSizeOption(name: 'Bunk Bed', length: '80', width: '42', height: '65', weight: '180', icons: [Icons.bed], image: 'assets/images/beds/bunk-bed.jpg'),
      _FurnitureSizeOption(name: 'Daybed', length: '79', width: '41', height: '34', weight: '145', icons: [Icons.weekend], image: 'assets/images/beds/daybed.jpg'),
      _FurnitureSizeOption(name: 'Murphy Bed', length: '84', width: '65', height: '86', weight: '280', icons: [Icons.bed], image: 'assets/images/beds/murphy-bed.jpg'),
      _FurnitureSizeOption(name: 'Adjustable Bed', length: '80', width: '60', height: '16', weight: '210', icons: [Icons.bed], image: 'assets/images/beds/adjustable-bed.jpg'),
    ],
    'Sofa': [
      _FurnitureSizeOption(name: 'Standard 3-Seater', length: '84', width: '38', height: '34', weight: '150', icons: [Icons.weekend], image: 'assets/images/sofas/standard-3seater-sofa.jpg'),
      _FurnitureSizeOption(name: 'Loveseat / 2-Seater', length: '60', width: '36', height: '34', weight: '110', icons: [Icons.weekend], image: 'assets/images/sofas/loveseat-2seater-sofa.jpg'),
      _FurnitureSizeOption(name: 'Apartment Sofa', length: '72', width: '36', height: '34', weight: '130', icons: [Icons.weekend], image: 'assets/images/sofas/apartment-sofa.jpg'),
      _FurnitureSizeOption(name: 'L-Shaped Sectional', length: '108', width: '84', height: '35', weight: '280', icons: [Icons.weekend, Icons.chair], image: 'assets/images/sofas/chaise-sectional.jpg'),
      _FurnitureSizeOption(name: 'U-Shaped Sectional', length: '130', width: '96', height: '35', weight: '380', icons: [Icons.weekend, Icons.weekend], image: 'assets/images/sofas/chaise-sectional.jpg'),
      _FurnitureSizeOption(name: 'Chaise Sectional', length: '96', width: '65', height: '34', weight: '220', icons: [Icons.weekend, Icons.chair], image: 'assets/images/sofas/chaise-sectional.jpg'),
      _FurnitureSizeOption(name: 'Modular Sectional', length: '115', width: '115', height: '32', weight: '320', icons: [Icons.weekend, Icons.widgets], image: 'assets/images/sofas/modular-sectional.jpg'),
      _FurnitureSizeOption(name: 'Lawson Sofa', length: '84', width: '38', height: '36', weight: '160', icons: [Icons.weekend], image: 'assets/images/sofas/lawson-sofa.jpg'),
      _FurnitureSizeOption(name: 'Track Arm Sofa', length: '82', width: '36', height: '33', weight: '145', icons: [Icons.weekend], image: 'assets/images/sofas/track-arm-sofa.jpg'),
      _FurnitureSizeOption(name: 'Chesterfield Sofa', length: '90', width: '39', height: '31', weight: '190', icons: [Icons.weekend], image: 'assets/images/sofas/chesterfield-sofa.jpg'),
      _FurnitureSizeOption(name: 'English Roll Arm', length: '84', width: '38', height: '35', weight: '155', icons: [Icons.weekend], image: 'assets/images/sofas/english-roll-arm-sofa.jpg'),
      _FurnitureSizeOption(name: 'Tuxedo Sofa', length: '86', width: '35', height: '33', weight: '165', icons: [Icons.weekend], image: 'assets/images/sofas/tuxedo-sofa.jpg'),
      _FurnitureSizeOption(name: 'Camelback Sofa', length: '82', width: '35', height: '37', weight: '160', icons: [Icons.weekend], image: 'assets/images/sofas/camelback-sofa.jpg'),
    ],
    'Table': [
      _FurnitureSizeOption(name: 'Dining Table (4-Seater)', length: '48', width: '36', height: '30', weight: '90', icons: [Icons.table_restaurant], image: 'assets/images/tables/dining-table-4seater.jpg'),
      _FurnitureSizeOption(name: 'Dining Table (6-Seater)', length: '72', width: '36', height: '30', weight: '130', icons: [Icons.table_restaurant], image: 'assets/images/tables/dining-table-6seater.jpg'),
      _FurnitureSizeOption(name: 'Dining Table (8-Seater)', length: '96', width: '42', height: '30', weight: '180', icons: [Icons.table_restaurant], image: 'assets/images/tables/dining-table-8seater.jpg'),
      _FurnitureSizeOption(name: 'Round Dining Table', length: '48', width: '48', height: '30', weight: '85', icons: [Icons.table_restaurant], image: 'assets/images/tables/round-dining-table.jpg'),
      _FurnitureSizeOption(name: 'Bar / Pub Height Table', length: '42', width: '42', height: '42', weight: '75', icons: [Icons.table_bar], image: 'assets/images/tables/bar-pub-table.jpg'),
      _FurnitureSizeOption(name: 'Drop-Leaf Table', length: '60', width: '36', height: '30', weight: '110', icons: [Icons.table_restaurant], image: 'assets/images/pool-tables/7ft/classic-7ft-slate-table.jpg'),
      _FurnitureSizeOption(name: 'Coffee Table (Rectangular)', length: '48', width: '24', height: '18', weight: '45', icons: [Icons.table_bar], image: 'assets/images/tables/coffee-table-rect.jpg'),
      _FurnitureSizeOption(name: 'Coffee Table (Round)', length: '36', width: '36', height: '18', weight: '40', icons: [Icons.table_bar], image: 'assets/images/tables/coffee-table-round.jpg'),
      _FurnitureSizeOption(name: 'End / Side Table', length: '22', width: '22', height: '24', weight: '25', icons: [Icons.table_bar], image: 'assets/images/tables/end-table.jpg'),
      _FurnitureSizeOption(name: 'Console Table', length: '48', width: '14', height: '32', weight: '50', icons: [Icons.table_restaurant], image: 'assets/images/tables/console-table.jpg'),
      _FurnitureSizeOption(name: 'Nest of Tables', length: '24', width: '20', height: '22', weight: '35', icons: [Icons.table_bar], image: 'assets/images/tables/nest-of-tables.jpg'),
      _FurnitureSizeOption(name: 'Writing Desk', length: '48', width: '24', height: '30', weight: '60', icons: [Icons.desk], image: 'assets/images/tables/writing-desk.jpg'),
      _FurnitureSizeOption(name: 'Executive Office Desk', length: '66', width: '32', height: '30', weight: '150', icons: [Icons.desk], image: 'assets/images/tables/executive-desk.jpg'),
      _FurnitureSizeOption(name: 'L-Shaped Corner Desk', length: '60', width: '60', height: '30', weight: '130', icons: [Icons.desk], image: 'assets/images/tables/executive-desk.jpg'),
      _FurnitureSizeOption(name: 'Standing / Adjustable Desk', length: '55', width: '28', height: '48', weight: '95', icons: [Icons.desk], image: 'assets/images/tables/standing-desk.jpg'),
      _FurnitureSizeOption(name: 'Drafting / Craft Table', length: '50', width: '30', height: '36', weight: '70', icons: [Icons.desk], image: 'assets/images/tables/drafting-table.jpg'),
    ],
    'Chair': [
      _FurnitureSizeOption(name: 'Armchair / Accent Chair', length: '34', width: '32', height: '34', weight: '45', icons: [Icons.chair], image: 'assets/images/chairs/armchair-accent.jpg'),
      _FurnitureSizeOption(name: 'Recliner Chair', length: '38', width: '36', height: '40', weight: '85', icons: [Icons.airline_seat_recline_extra], image: 'assets/images/chairs/recliner-chair.jpg'),
      _FurnitureSizeOption(name: 'Wingback Chair', length: '33', width: '31', height: '42', weight: '50', icons: [Icons.chair], image: 'assets/images/chairs/wingback-chair.jpg'),
      _FurnitureSizeOption(name: 'Club Chair', length: '35', width: '35', height: '33', weight: '55', icons: [Icons.chair], image: 'assets/images/chairs/club-chair.jpg'),
      _FurnitureSizeOption(name: 'Rocking Chair', length: '36', width: '28', height: '42', weight: '35', icons: [Icons.chair], image: 'assets/images/chairs/rocking-chair.jpg'),
      _FurnitureSizeOption(name: 'Chaise Lounge', length: '64', width: '28', height: '34', weight: '65', icons: [Icons.weekend], image: 'assets/images/chairs/chaise-lounge.jpg'),
      _FurnitureSizeOption(name: 'Dining Side Chair', length: '20', width: '20', height: '38', weight: '18', icons: [Icons.chair], image: 'assets/images/chairs/dining-side-chair.jpg'),
      _FurnitureSizeOption(name: 'Dining Armchair / Host Chair', length: '24', width: '22', height: '40', weight: '24', icons: [Icons.chair], image: 'assets/images/chairs/dining-armchair.jpg'),
      _FurnitureSizeOption(name: 'Bar Stool (Counter Height)', length: '18', width: '18', height: '36', weight: '20', icons: [Icons.chair_alt], image: 'assets/images/chairs/bar-stool-counter.jpg'),
      _FurnitureSizeOption(name: 'Bar Stool (Swivel / Backless)', length: '16', width: '16', height: '30', weight: '15', icons: [Icons.chair_alt], image: 'assets/images/chairs/bar-stool-swivel.jpg'),
      _FurnitureSizeOption(name: 'Folding Chair', length: '18', width: '18', height: '32', weight: '10', icons: [Icons.event_seat], image: 'assets/images/chairs/folding-chair.jpg'),
      _FurnitureSizeOption(name: 'Ergonomic Task Chair', length: '26', width: '26', height: '40', weight: '35', icons: [Icons.chair_alt], image: 'assets/images/chairs/ergonomic-task-chair.jpg'),
      _FurnitureSizeOption(name: 'Executive Leather Chair', length: '28', width: '28', height: '46', weight: '50', icons: [Icons.chair_alt], image: 'assets/images/chairs/executive-leather-chair.jpg'),
      _FurnitureSizeOption(name: 'Gaming Chair', length: '28', width: '28', height: '50', weight: '45', icons: [Icons.sports_esports], image: 'assets/images/chairs/gaming-chair.jpg'),
      _FurnitureSizeOption(name: 'Drafting Stool (Tall)', length: '24', width: '24', height: '48', weight: '30', icons: [Icons.chair_alt], image: 'assets/images/chairs/drafting-stool.jpg'),
    ],
    'Cabinet': [
      _FurnitureSizeOption(name: 'TV Stand / Media Console', length: '60', width: '18', height: '24', weight: '90', icons: [Icons.tv], image: 'assets/images/cabinets/tv-stand.jpg'),
      _FurnitureSizeOption(name: 'Credenza / Sideboard', length: '65', width: '19', height: '34', weight: '130', icons: [Icons.storage], image: 'assets/images/cabinets/credenza-sideboard.jpg'),
      _FurnitureSizeOption(name: 'Display / Curio Cabinet', length: '36', width: '16', height: '72', weight: '140', icons: [Icons.inventory_2], image: 'assets/images/cabinets/display-cabinet.jpg'),
      _FurnitureSizeOption(name: 'Bookcase / Bookshelf', length: '36', width: '12', height: '72', weight: '85', icons: [Icons.menu_book], image: 'assets/images/cabinets/bookcase-bookshelf.jpg'),
      _FurnitureSizeOption(name: 'Wardrobe / Armoire', length: '42', width: '22', height: '76', weight: '190', icons: [Icons.checkroom], image: 'assets/images/cabinets/wardrobe-armoire.jpg'),
      _FurnitureSizeOption(name: 'Dresser (6-Drawer Double)', length: '58', width: '18', height: '34', weight: '135', icons: [Icons.storage], image: 'assets/images/cabinets/dresser-6drawer.jpg'),
      _FurnitureSizeOption(name: 'Chest of Drawers (5-Drawer Tall)', length: '34', width: '18', height: '48', weight: '110', icons: [Icons.storage], image: 'assets/images/cabinets/chest-of-drawers.jpg'),
      _FurnitureSizeOption(name: 'Nightstand / Bedside Cabinet', length: '24', width: '18', height: '26', weight: '35', icons: [Icons.bed], image: 'assets/images/cabinets/nightstand-cabinet.jpg'),
      _FurnitureSizeOption(name: 'Kitchen Pantry Cabinet', length: '32', width: '16', height: '72', weight: '120', icons: [Icons.kitchen], image: 'assets/images/cabinets/kitchen-pantry.jpg'),
      _FurnitureSizeOption(name: 'China Cabinet / Hutch', length: '48', width: '18', height: '78', weight: '210', icons: [Icons.inventory_2], image: 'assets/images/cabinets/china-cabinet.jpg'),
      _FurnitureSizeOption(name: 'Office Filing Cabinet (2-Drawer)', length: '18', width: '22', height: '28', weight: '45', icons: [Icons.folder], image: 'assets/images/cabinets/filing-cabinet-2drawer.jpg'),
      _FurnitureSizeOption(name: 'Office Filing Cabinet (4-Drawer Tall)', length: '18', width: '22', height: '52', weight: '80', icons: [Icons.folder], image: 'assets/images/cabinets/filing-cabinet-4drawer.jpg'),
      _FurnitureSizeOption(name: 'Accent Storage Cabinet', length: '32', width: '15', height: '34', weight: '55', icons: [Icons.storage], image: 'assets/images/cabinets/accent-cabinet.jpg'),
    ],
    'Refrigerator': [
      _FurnitureSizeOption(name: 'French Door Refrigerator', length: '36', width: '36', height: '70', weight: '290', icons: [Icons.kitchen], image: 'assets/images/appliances/refrigerators/french-door-fridge.jpg'),
      _FurnitureSizeOption(name: 'Side-by-Side Refrigerator', length: '36', width: '34', height: '69', weight: '270', icons: [Icons.kitchen], image: 'assets/images/appliances/refrigerators/bottom-freezer-fridge.jpg'),
      _FurnitureSizeOption(name: 'Top Freezer Refrigerator', length: '30', width: '32', height: '66', weight: '180', icons: [Icons.kitchen], image: 'assets/images/appliances/refrigerators/top-freezer-fridge.jpg'),
      _FurnitureSizeOption(name: 'Bottom Freezer Refrigerator', length: '30', width: '32', height: '67', weight: '195', icons: [Icons.kitchen], image: 'assets/images/appliances/refrigerators/bottom-freezer-fridge.jpg'),
      _FurnitureSizeOption(name: 'Mini / Compact Fridge', length: '20', width: '19', height: '33', weight: '50', icons: [Icons.kitchen], image: 'assets/images/appliances/refrigerators/mini-fridge.jpg'),
      _FurnitureSizeOption(name: 'Wine Cooler / Beverage Center', length: '24', width: '24', height: '34', weight: '95', icons: [Icons.wine_bar], image: 'assets/images/appliances/refrigerators/wine-cooler-fridge.jpg'),
    ],
    'Washing Machine': [
      _FurnitureSizeOption(name: 'Front Load Washer', length: '27', width: '32', height: '39', weight: '210', icons: [Icons.local_laundry_service], image: 'assets/images/appliances/washers/front-load-washer.jpg'),
      _FurnitureSizeOption(name: 'Top Load Washer', length: '27', width: '28', height: '44', weight: '155', icons: [Icons.local_laundry_service], image: 'assets/images/appliances/washers/top-load-washer.jpg'),
      _FurnitureSizeOption(name: 'Portable / Compact Washer', length: '21', width: '22', height: '36', weight: '75', icons: [Icons.local_laundry_service], image: 'assets/images/appliances/washers/portable-washer.jpg'),
      _FurnitureSizeOption(name: 'Front Load Dryer', length: '27', width: '31', height: '39', weight: '130', icons: [Icons.local_laundry_service], image: 'assets/images/appliances/washers/front-load-dryer.jpg'),
      _FurnitureSizeOption(name: 'Stacked Washer & Dryer Unit', length: '27', width: '32', height: '76', weight: '260', icons: [Icons.local_laundry_service], image: 'assets/images/appliances/washers/stacked-washer-dryer.jpg'),
      _FurnitureSizeOption(name: 'All-in-One Washer-Dryer Combo', length: '24', width: '26', height: '34', weight: '160', icons: [Icons.local_laundry_service], image: 'assets/images/appliances/washers/washer-dryer-combo.jpg'),
    ],
    'Microwave': [
      _FurnitureSizeOption(name: 'Compact Countertop Microwave', length: '19', width: '14', height: '11', weight: '28', icons: [Icons.microwave], image: 'assets/images/appliances/microwaves/compact-microwave.jpg'),
      _FurnitureSizeOption(name: 'Family-Size Countertop Microwave', length: '22', width: '18', height: '13', weight: '40', icons: [Icons.microwave], image: 'assets/images/appliances/microwaves/built-in-drawer-microwave.jpg'),
      _FurnitureSizeOption(name: 'Over-the-Range Microwave', length: '30', width: '16', height: '17', weight: '55', icons: [Icons.microwave], image: 'assets/images/appliances/microwaves/built-in-drawer-microwave.jpg'),
      _FurnitureSizeOption(name: 'Built-In / Drawer Microwave', length: '24', width: '24', height: '16', weight: '75', icons: [Icons.microwave], image: 'assets/images/appliances/microwaves/built-in-drawer-microwave.jpg'),
    ],
    'Dishwasher': [
      _FurnitureSizeOption(name: 'Standard Built-In Dishwasher (24 in)', length: '24', width: '24', height: '34', weight: '90', icons: [Icons.countertops], image: 'assets/images/appliances/dishwashers/standard-built-in-dishwasher.jpg'),
      _FurnitureSizeOption(name: 'Slimline Built-In Dishwasher (18 in)', length: '18', width: '24', height: '34', weight: '70', icons: [Icons.countertops], image: 'assets/images/appliances/dishwashers/slimline-built-in-dishwasher.jpg'),
      _FurnitureSizeOption(name: 'Portable Freestanding Dishwasher', length: '24', width: '26', height: '36', weight: '115', icons: [Icons.countertops], image: 'assets/images/appliances/dishwashers/portable-freestanding-dishwasher.jpg'),
      _FurnitureSizeOption(name: 'Countertop Mini Dishwasher', length: '22', width: '20', height: '17', weight: '45', icons: [Icons.countertops], image: 'assets/images/appliances/dishwashers/countertop-mini-dishwasher.jpg'),
    ],
    'TV': [
      _FurnitureSizeOption(name: '43" Smart TV', length: '38', width: '3', height: '22', weight: '20', icons: [Icons.tv], image: 'assets/images/electronics/tvs/43-smart-tv.jpg'),
      _FurnitureSizeOption(name: '50" 4K UHD TV', length: '44', width: '3', height: '26', weight: '28', icons: [Icons.tv], image: 'assets/images/electronics/tvs/50-4k-tv.jpg'),
      _FurnitureSizeOption(name: '55" 4K UHD TV', length: '49', width: '3', height: '29', weight: '35', icons: [Icons.tv], image: 'assets/images/electronics/tvs/55-4k-tv.jpg'),
      _FurnitureSizeOption(name: '65" OLED / QLED TV', length: '57', width: '3', height: '33', weight: '48', icons: [Icons.tv], image: 'assets/images/electronics/tvs/65-oled-tv.jpg'),
      _FurnitureSizeOption(name: '75" 4K Smart TV', length: '66', width: '4', height: '38', weight: '65', icons: [Icons.tv], image: 'assets/images/electronics/tvs/75-4k-tv.jpg'),
      _FurnitureSizeOption(name: '85" Ultra Large TV', length: '75', width: '4', height: '43', weight: '95', icons: [Icons.tv], image: 'assets/images/electronics/tvs/85-ultra-tv.jpg'),
    ],
    'Home Theater': [
      _FurnitureSizeOption(name: 'Soundbar with Wireless Subwoofer (3.1 ch)', length: '40', width: '12', height: '16', weight: '24', icons: [Icons.speaker], image: 'assets/images/electronics/home-theaters/soundbar-subwoofer.jpg'),
      _FurnitureSizeOption(name: 'Premium Dolby Atmos Soundbar System (5.1.2 ch)', length: '48', width: '15', height: '18', weight: '38', icons: [Icons.speaker], image: 'assets/images/electronics/home-theaters/dolby-atmos-soundbar.jpg'),
      _FurnitureSizeOption(name: '5.1 Channel Home Theater System', length: '36', width: '20', height: '20', weight: '55', icons: [Icons.surround_sound], image: 'assets/images/electronics/home-theaters/5-1-surround-system.jpg'),
      _FurnitureSizeOption(name: '7.2 Channel Tower Home Theater System', length: '42', width: '24', height: '42', weight: '95', icons: [Icons.surround_sound], image: 'assets/images/electronics/home-theaters/7-2-tower-system.jpg'),
    ],
    'Sound System': [
      _FurnitureSizeOption(name: 'Stereo Bookshelf Speakers (Pair)', length: '16', width: '10', height: '12', weight: '18', icons: [Icons.speaker], image: 'assets/images/electronics/sound-systems/bookshelf-speakers.jpg'),
      _FurnitureSizeOption(name: 'Hi-Fi Stereo Receiver & Turntable System', length: '20', width: '18', height: '10', weight: '30', icons: [Icons.album], image: 'assets/images/electronics/sound-systems/turntable-system.jpg'),
      _FurnitureSizeOption(name: 'Party Speaker with RGB Lights', length: '16', width: '15', height: '32', weight: '38', icons: [Icons.speaker_group], image: 'assets/images/electronics/sound-systems/party-speaker.jpg'),
      _FurnitureSizeOption(name: 'Dual Tower Floor-Standing Speakers (Pair)', length: '14', width: '12', height: '44', weight: '60', icons: [Icons.speaker_group], image: 'assets/images/electronics/sound-systems/tower-speakers-pair.jpg'),
    ],
    'Projector': [
      _FurnitureSizeOption(name: 'Compact Portable Smart Projector', length: '9', width: '8', height: '5', weight: '6', icons: [Icons.videocam], image: 'assets/images/electronics/projectors/compact-projector.jpg'),
      _FurnitureSizeOption(name: '4K Home Cinema Projector', length: '18', width: '14', height: '7', weight: '18', icons: [Icons.videocam], image: 'assets/images/electronics/projectors/4k-cinema-projector.jpg'),
      _FurnitureSizeOption(name: '4K Laser Ultra Short Throw Projector', length: '22', width: '16', height: '6', weight: '24', icons: [Icons.videocam], image: 'assets/images/electronics/projectors/4k-cinema-projector.jpg'),
      _FurnitureSizeOption(name: '100" Motorized Projector Screen', length: '96', width: '6', height: '6', weight: '28', icons: [Icons.tv], image: 'assets/images/electronics/projectors/motorized-screen.jpg'),
    ],
    'DVD/Blu-ray': [
      _FurnitureSizeOption(name: '4K Ultra HD Blu-ray / DVD Player', length: '17', width: '9', height: '2', weight: '6', icons: [Icons.disc_full], image: 'assets/images/electronics/media-players/4k-bluray-player.jpg'),
      _FurnitureSizeOption(name: 'Compact DVD / CD Player', length: '12', width: '8', height: '2', weight: '3', icons: [Icons.disc_full], image: 'assets/images/electronics/media-players/compact-dvd-player.jpg'),
      _FurnitureSizeOption(name: 'Multi-Disc Carousel Player / Changer', length: '17', width: '16', height: '5', weight: '14', icons: [Icons.album], image: 'assets/images/electronics/media-players/4k-bluray-player.jpg'),
    ],
    'Lawn Mower': [
      _FurnitureSizeOption(name: 'Push Lawn Mower', length: '36', width: '22', height: '18', weight: '60', icons: [Icons.grass], image: 'assets/images/outdoor/lawn-mowers/push-lawn-mower.jpg'),
      _FurnitureSizeOption(name: 'Self-Propelled Lawn Mower', length: '40', width: '22', height: '20', weight: '90', icons: [Icons.grass], image: 'assets/images/outdoor/lawn-mowers/push-lawn-mower.jpg'),
      _FurnitureSizeOption(name: 'Riding Lawn Tractor', length: '68', width: '42', height: '40', weight: '450', icons: [Icons.agriculture], image: 'assets/images/outdoor/lawn-mowers/riding-lawn-tractor.jpg'),
      _FurnitureSizeOption(name: 'Zero-Turn Mower', length: '72', width: '54', height: '42', weight: '650', icons: [Icons.agriculture], image: 'assets/images/outdoor/lawn-mowers/push-lawn-mower.jpg'),
    ],
    'Grill': [
      _FurnitureSizeOption(name: '2-Burner Compact Propane Grill', length: '30', width: '20', height: '40', weight: '50', icons: [Icons.outdoor_grill], image: 'assets/images/outdoor/grills/2-burner-grill.jpg'),
      _FurnitureSizeOption(name: '4-Burner Deluxe BBQ Grill', length: '50', width: '24', height: '45', weight: '85', icons: [Icons.outdoor_grill], image: 'assets/images/outdoor/grills/2-burner-grill.jpg'),
      _FurnitureSizeOption(name: 'Charcoal Kettle Grill', length: '25', width: '25', height: '38', weight: '30', icons: [Icons.outdoor_grill], image: 'assets/images/outdoor/grills/charcoal-kettle-grill.jpg'),
      _FurnitureSizeOption(name: 'Wood Pellet Smoker Grill', length: '48', width: '26', height: '48', weight: '120', icons: [Icons.outdoor_grill], image: 'assets/images/outdoor/grills/wood-pellet-smoker.jpg'),
    ],
    'Patio Set': [
      _FurnitureSizeOption(name: '4-Piece Bistro / Dining Patio Set', length: '48', width: '48', height: '36', weight: '70', icons: [Icons.table_restaurant], image: 'assets/images/outdoor/patio-sets/4-piece-bistro-set.jpg'),
      _FurnitureSizeOption(name: '6-Piece Outdoor Dining Table Set', length: '72', width: '38', height: '30', weight: '130', icons: [Icons.table_restaurant], image: 'assets/images/outdoor/patio-sets/6-piece-dining-set.jpg'),
      _FurnitureSizeOption(name: 'Outdoor Sectional Sofa Set', length: '84', width: '60', height: '30', weight: '110', icons: [Icons.weekend], image: 'assets/images/outdoor/patio-sets/sectional-sofa-set.jpg'),
      _FurnitureSizeOption(name: 'Patio Chaise Lounge Chairs (Pair)', length: '78', width: '26', height: '14', weight: '55', icons: [Icons.deck], image: 'assets/images/outdoor/patio-sets/chaise-lounge-chairs.jpg'),
    ],
    'Garden Tools': [
      _FurnitureSizeOption(name: 'String Trimmer & Leaf Blower Set', length: '40', width: '12', height: '12', weight: '22', icons: [Icons.handyman], image: 'assets/images/outdoor/garden-tools/string-trimmer-blower.jpg'),
      _FurnitureSizeOption(name: 'Electric Garden Tiller / Cultivator', length: '24', width: '18', height: '40', weight: '35', icons: [Icons.hardware], image: 'assets/images/outdoor/garden-tools/electric-garden-tiller.jpg'),
      _FurnitureSizeOption(name: 'Wheelbarrow & Garden Tool Bundle', length: '58', width: '28', height: '26', weight: '45', icons: [Icons.construction], image: 'assets/images/outdoor/garden-tools/wheelbarrow-tool-bundle.jpg'),
      _FurnitureSizeOption(name: 'Gas Chainsaw & Pole Saw Kit', length: '36', width: '12', height: '12', weight: '20', icons: [Icons.handyman], image: 'assets/images/outdoor/garden-tools/chainsaw-kit.jpg'),
    ],
    'Snow Blower': [
      _FurnitureSizeOption(name: 'Electric / Battery Snow Blower', length: '38', width: '20', height: '36', weight: '45', icons: [Icons.ac_unit], image: 'assets/images/outdoor/snow-blowers/electric-snow-blower.jpg'),
      _FurnitureSizeOption(name: 'Single-Stage Gas Snow Blower (21 in)', length: '45', width: '22', height: '38', weight: '85', icons: [Icons.ac_unit], image: 'assets/images/outdoor/snow-blowers/electric-snow-blower.jpg'),
      _FurnitureSizeOption(name: 'Two-Stage Gas Snow Blower (24 in)', length: '52', width: '26', height: '42', weight: '180', icons: [Icons.ac_unit], image: 'assets/images/outdoor/snow-blowers/electric-snow-blower.jpg'),
      _FurnitureSizeOption(name: 'Heavy-Duty Tracked Snow Blower (30 in)', length: '56', width: '32', height: '44', weight: '260', icons: [Icons.ac_unit], image: 'assets/images/outdoor/snow-blowers/tracked-snow-blower.jpg'),
    ],
    'Bicycle': [
      _FurnitureSizeOption(name: 'Road / Mountain Bicycle', length: '68', width: '24', height: '40', weight: '30', icons: [Icons.pedal_bike], image: 'assets/images/sporting/bicycles/road-mountain-bike.jpg'),
      _FurnitureSizeOption(name: 'Electric Commuter E-Bike', length: '68', width: '26', height: '42', weight: '55', icons: [Icons.electric_bike], image: 'assets/images/sporting/bicycles/electric-commuter-ebike.jpg'),
      _FurnitureSizeOption(name: 'Folding City Bike', length: '33', width: '15', height: '26', weight: '26', icons: [Icons.pedal_bike], image: 'assets/images/sporting/bicycles/folding-city-bike.jpg'),
      _FurnitureSizeOption(name: 'Kids / Youth Bicycle', length: '48', width: '18', height: '30', weight: '18', icons: [Icons.pedal_bike], image: 'assets/images/sporting/bicycles/kids-youth-bike.jpg'),
    ],
    'Treadmill': [
      _FurnitureSizeOption(name: 'Folding Motorized Treadmill', length: '65', width: '30', height: '50', weight: '150', icons: [Icons.directions_run], image: 'assets/images/sporting/treadmills/folding-motorized-treadmill.jpg'),
      _FurnitureSizeOption(name: 'Under-Desk Walking Pad', length: '50', width: '22', height: '6', weight: '48', icons: [Icons.directions_walk], image: 'assets/images/sporting/treadmills/under-desk-walking-pad.jpg'),
      _FurnitureSizeOption(name: 'Commercial Heavy-Duty Treadmill', length: '78', width: '36', height: '62', weight: '280', icons: [Icons.fitness_center], image: 'assets/images/sporting/treadmills/commercial-heavy-treadmill.jpg'),
      _FurnitureSizeOption(name: 'Curved Manual Slat Treadmill', length: '70', width: '32', height: '58', weight: '220', icons: [Icons.fitness_center], image: 'assets/images/sporting/treadmills/curved-manual-treadmill.jpg'),
    ],
    'Elliptical': [
      _FurnitureSizeOption(name: 'Compact Rear-Drive Elliptical', length: '54', width: '24', height: '60', weight: '110', icons: [Icons.fitness_center], image: 'assets/images/sporting/ellipticals/compact-rear-elliptical.jpg'),
      _FurnitureSizeOption(name: 'Hybrid Elliptical Stepper / Climber', length: '44', width: '28', height: '62', weight: '130', icons: [Icons.fitness_center], image: 'assets/images/sporting/ellipticals/hybrid-stepper-climber.jpg'),
      _FurnitureSizeOption(name: 'Front-Drive Full-Stride Elliptical', length: '68', width: '28', height: '68', weight: '190', icons: [Icons.fitness_center], image: 'assets/images/sporting/ellipticals/compact-rear-elliptical.jpg'),
      _FurnitureSizeOption(name: 'Commercial Cross-Trainer Elliptical', length: '76', width: '32', height: '70', weight: '250', icons: [Icons.fitness_center], image: 'assets/images/sporting/ellipticals/commercial-cross-trainer.jpg'),
    ],
    'Golf Clubs': [
      _FurnitureSizeOption(name: 'Stand Golf Bag with Complete Club Set', length: '36', width: '12', height: '48', weight: '22', icons: [Icons.sports_golf], image: 'assets/images/sporting/golf-clubs/stand-golf-bag-set.jpg'),
      _FurnitureSizeOption(name: 'Cart / Tour Golf Bag Set', length: '38', width: '14', height: '48', weight: '30', icons: [Icons.sports_golf], image: 'assets/images/sporting/golf-clubs/cart-tour-bag-set.jpg'),
      _FurnitureSizeOption(name: 'Hardshell Golf Travel Flight Case', length: '52', width: '15', height: '14', weight: '16', icons: [Icons.luggage], image: 'assets/images/sporting/golf-clubs/hardshell-travel-case.jpg'),
      _FurnitureSizeOption(name: 'Foldable 3-Wheel Golf Push Cart', length: '32', width: '16', height: '16', weight: '18', icons: [Icons.shopping_cart], image: 'assets/images/sporting/golf-clubs/foldable-push-cart.jpg'),
    ],
    'Skis': [
      _FurnitureSizeOption(name: 'Alpine Skis with Poles & Bindings (Pair)', length: '72', width: '8', height: '6', weight: '15', icons: [Icons.downhill_skiing], image: 'assets/images/sporting/skis/alpine-skis-poles.jpg'),
      _FurnitureSizeOption(name: 'Snowboard with Bindings & Boots', length: '62', width: '14', height: '10', weight: '16', icons: [Icons.snowboarding], image: 'assets/images/sporting/skis/snowboard-bindings-boots.jpg'),
      _FurnitureSizeOption(name: 'Cross-Country Nordic Skis Set', length: '78', width: '6', height: '4', weight: '10', icons: [Icons.downhill_skiing], image: 'assets/images/sporting/skis/cross-country-skis-set.jpg'),
      _FurnitureSizeOption(name: 'Padded Double Ski & Snowboard Travel Bag', length: '76', width: '14', height: '8', weight: '12', icons: [Icons.luggage], image: 'assets/images/sporting/skis/padded-double-ski-bag.jpg'),
    ],
    'Vase': [
      _FurnitureSizeOption(name: 'Antique Ceramic Floor Vase / Urn', length: '18', width: '18', height: '36', weight: '35', icons: [Icons.local_florist], image: 'assets/images/antiques/vases/antique-floor-urn.jpg'),
      _FurnitureSizeOption(name: 'Hand-Painted Ming Dragon Floor Vase', length: '16', width: '16', height: '32', weight: '28', icons: [Icons.local_florist], image: 'assets/images/antiques/vases/ming-dragon-vase.jpg'),
      _FurnitureSizeOption(name: 'Cloisonné Brass Tabletop Vase (Pair)', length: '10', width: '10', height: '18', weight: '14', icons: [Icons.local_florist], image: 'assets/images/antiques/vases/cloisonne-brass-vases.jpg'),
      _FurnitureSizeOption(name: 'Cut-Crystal Victorian Table Vase', length: '8', width: '8', height: '14', weight: '8', icons: [Icons.local_florist], image: 'assets/images/antiques/vases/cloisonne-brass-vases.jpg'),
    ],
    'Clock': [
      _FurnitureSizeOption(name: 'Grandfather Clock (Tall Case Pendulum)', length: '22', width: '14', height: '82', weight: '130', icons: [Icons.watch_later], image: 'assets/images/antiques/clocks/grandfather-clock.jpg'),
      _FurnitureSizeOption(name: 'Grandmother Clock (Slim Standing)', length: '18', width: '11', height: '68', weight: '85', icons: [Icons.watch_later], image: 'assets/images/antiques/clocks/grandmother-clock.jpg'),
      _FurnitureSizeOption(name: 'Antique Wooden Pendulum Wall Clock', length: '16', width: '6', height: '34', weight: '20', icons: [Icons.watch_later], image: 'assets/images/antiques/clocks/wooden-wall-clock.jpg'),
      _FurnitureSizeOption(name: 'Gilded Brass / Marble Mantle Clock', length: '15', width: '7', height: '16', weight: '25', icons: [Icons.watch_later], image: 'assets/images/antiques/clocks/gilded-mantle-clock.jpg'),
    ],
    'Porcelain': [
      _FurnitureSizeOption(name: 'Antique Porcelain Dinnerware Service (Set)', length: '24', width: '20', height: '16', weight: '42', icons: [Icons.dinner_dining], image: 'assets/images/antiques/porcelain/porcelain-dinnerware-set.jpg'),
      _FurnitureSizeOption(name: 'Vintage Porcelain Tea Set & Tiered Stand', length: '18', width: '14', height: '12', weight: '12', icons: [Icons.emoji_food_beverage], image: 'assets/images/antiques/porcelain/vintage-tea-set.jpg'),
      _FurnitureSizeOption(name: 'Meissen Style Porcelain Figurine (Pair)', length: '12', width: '8', height: '15', weight: '10', icons: [Icons.interests], image: 'assets/images/antiques/porcelain/meissen-figurines.jpg'),
      _FurnitureSizeOption(name: 'Antique Porcelain Punch Bowl & Ladle', length: '16', width: '16', height: '12', weight: '16', icons: [Icons.soup_kitchen], image: 'assets/images/antiques/porcelain/porcelain-punch-bowl.jpg'),
    ],
    'Furniture (Antique)': [
      _FurnitureSizeOption(name: 'Roll-Top Antique Writing Desk', length: '54', width: '32', height: '48', weight: '160', icons: [Icons.desk], image: 'assets/images/antiques/furniture/roll-top-desk.jpg'),
      _FurnitureSizeOption(name: 'Victorian Carved Armchair (Pair)', length: '28', width: '28', height: '42', weight: '60', icons: [Icons.chair], image: 'assets/images/antiques/furniture/victorian-armchair.jpg'),
      _FurnitureSizeOption(name: 'Antique Curved Glass Curio Cabinet', length: '42', width: '18', height: '68', weight: '120', icons: [Icons.inventory_2], image: 'assets/images/antiques/furniture/curved-glass-curio.jpg'),
      _FurnitureSizeOption(name: 'Vintage Cedar Steamer Trunk / Hope Chest', length: '36', width: '22', height: '24', weight: '50', icons: [Icons.luggage], image: 'assets/images/antiques/furniture/steamer-trunk-chest.jpg'),
    ],
    'Collectible': [
      _FurnitureSizeOption(name: 'Antique Horn Gramophone / Phonograph', length: '18', width: '18', height: '26', weight: '22', icons: [Icons.speaker], image: 'assets/images/antiques/collectibles/horn-gramophone.jpg'),
      _FurnitureSizeOption(name: 'Vintage Cast Iron / Brass Cash Register', length: '19', width: '16', height: '21', weight: '95', icons: [Icons.point_of_sale], image: 'assets/images/antiques/collectibles/brass-cash-register.jpg'),
      _FurnitureSizeOption(name: 'Antique Brass Nautical Telescope & Tripod', length: '38', width: '38', height: '58', weight: '18', icons: [Icons.camera_alt], image: 'assets/images/antiques/collectibles/nautical-telescope.jpg'),
      _FurnitureSizeOption(name: 'Vintage Wooden Spinning Wheel', length: '34', width: '20', height: '42', weight: '16', icons: [Icons.handyman], image: 'assets/images/antiques/collectibles/wooden-spinning-wheel.jpg'),
    ],
    'Painting': [
      _FurnitureSizeOption(name: 'Large Oil on Stretched Canvas', length: '48', width: '2', height: '36', weight: '15', icons: [Icons.brush], image: 'assets/images/art-glass/paintings/oil-on-canvas.jpg'),
      _FurnitureSizeOption(name: 'Classic Landscape Oil in Gold Frame', length: '40', width: '4', height: '30', weight: '24', icons: [Icons.image], image: 'assets/images/art-glass/paintings/classic-landscape-gold-frame.jpg'),
      _FurnitureSizeOption(name: 'Triptych 3-Piece Modern Canvas Set', length: '72', width: '2', height: '36', weight: '22', icons: [Icons.view_carousel], image: 'assets/images/art-glass/paintings/triptych-canvas-set.jpg'),
      _FurnitureSizeOption(name: 'Framed Acrylic Portrait on Board', length: '24', width: '2', height: '30', weight: '12', icons: [Icons.portrait], image: 'assets/images/art-glass/paintings/framed-acrylic-portrait.jpg'),
    ],
    'Sculpture': [
      _FurnitureSizeOption(name: 'Bronze Figural Pedestal Sculpture', length: '16', width: '16', height: '32', weight: '45', icons: [Icons.accessibility_new], image: 'assets/images/art-glass/sculptures/bronze-figural-sculpture.jpg'),
      _FurnitureSizeOption(name: 'Modern Geometric Welded Steel Sculpture', length: '20', width: '18', height: '38', weight: '35', icons: [Icons.category], image: 'assets/images/art-glass/sculptures/modern-steel-sculpture.jpg'),
      _FurnitureSizeOption(name: 'Carved White Carrara Marble Bust', length: '18', width: '14', height: '26', weight: '65', icons: [Icons.face], image: 'assets/images/art-glass/sculptures/carrara-marble-bust.jpg'),
      _FurnitureSizeOption(name: 'Hand-Carved Teak Wood Abstract Sculpture', length: '14', width: '12', height: '42', weight: '25', icons: [Icons.park], image: 'assets/images/art-glass/sculptures/teak-wood-sculpture.jpg'),
    ],
    'Glassware': [
      _FurnitureSizeOption(name: 'Hand-Blown Murano Art Glass Centerpiece Bowl', length: '22', width: '18', height: '10', weight: '14', icons: [Icons.bubble_chart], image: 'assets/images/art-glass/glassware/murano-glass-bowl.jpg'),
      _FurnitureSizeOption(name: 'Blown Glass Teardrop Floor Sculpture', length: '14', width: '14', height: '30', weight: '26', icons: [Icons.water_drop], image: 'assets/images/art-glass/glassware/blown-glass-teardrop.jpg'),
      _FurnitureSizeOption(name: 'Vintage Leaded Crystal Decanter & Glasses Set', length: '18', width: '14', height: '14', weight: '16', icons: [Icons.wine_bar], image: 'assets/images/art-glass/glassware/crystal-decanter-set.jpg'),
      _FurnitureSizeOption(name: 'Art Glass Sculptural Vase with Gold Inclusions', length: '12', width: '12', height: '22', weight: '18', icons: [Icons.local_florist], image: 'assets/images/art-glass/glassware/art-glass-vase.jpg'),
    ],
    'Framed Art': [
      _FurnitureSizeOption(name: 'Large Museum Framed Photography Print', length: '44', width: '2', height: '34', weight: '18', icons: [Icons.photo], image: 'assets/images/art-glass/framed-art/museum-framed-photo.jpg'),
      _FurnitureSizeOption(name: 'Vintage Botanical Lithograph in Oak Frame', length: '22', width: '2', height: '28', weight: '10', icons: [Icons.spa], image: 'assets/images/art-glass/framed-art/vintage-botanical-lithograph.jpg'),
      _FurnitureSizeOption(name: 'Shadowbox Framed Artifact / Textile Art', length: '36', width: '4', height: '36', weight: '22', icons: [Icons.layers], image: 'assets/images/art-glass/framed-art/shadowbox-textile-art.jpg'),
      _FurnitureSizeOption(name: 'Panoramic Landscape Framed Giclée Print', length: '60', width: '2', height: '24', weight: '16', icons: [Icons.panorama], image: 'assets/images/art-glass/framed-art/panoramic-landscape-print.jpg'),
    ],
    'Mirror': [
      _FurnitureSizeOption(name: 'Ornate Gilded Baroque Full-Length Floor Mirror', length: '36', width: '4', height: '78', weight: '75', icons: [Icons.crop_portrait], image: 'assets/images/art-glass/mirrors/baroque-floor-mirror.jpg'),
      _FurnitureSizeOption(name: 'Modern Arched Metal Standing Dressing Mirror', length: '30', width: '3', height: '72', weight: '45', icons: [Icons.flip], image: 'assets/images/art-glass/mirrors/arched-dressing-mirror.jpg'),
      _FurnitureSizeOption(name: 'Gilded Sunburst Accent Wall Mirror', length: '38', width: '4', height: '38', weight: '24', icons: [Icons.wb_sunny], image: 'assets/images/art-glass/mirrors/sunburst-wall-mirror.jpg'),
      _FurnitureSizeOption(name: 'Beveled Oval French Antique Vanity Mirror', length: '28', width: '3', height: '38', weight: '20', icons: [Icons.lens], image: 'assets/images/art-glass/mirrors/beveled-oval-vanity-mirror.jpg'),
    ],
    'Upright Piano': [
      _FurnitureSizeOption(name: 'Studio Upright Piano', length: '58', width: '24', height: '45', weight: '460', icons: [Icons.piano], image: 'assets/images/pianos/upright/studio-upright-piano.jpg'),
      _FurnitureSizeOption(name: 'Professional Tall Upright Piano', length: '60', width: '26', height: '52', weight: '540', icons: [Icons.piano], image: 'assets/images/pianos/upright/concert-tall-upright-piano.jpg'),
      _FurnitureSizeOption(name: 'Console Upright Piano', length: '56', width: '22', height: '42', weight: '400', icons: [Icons.piano], image: 'assets/images/pianos/upright/console-upright-piano.jpg'),
      _FurnitureSizeOption(name: 'Spinet Compact Upright Piano', length: '54', width: '20', height: '38', weight: '340', icons: [Icons.piano], image: 'assets/images/pianos/upright/spinet-compact-upright-piano.jpg'),
    ],
    'Grand Piano': [
      _FurnitureSizeOption(name: 'Concert Grand Piano (9ft)', length: '60', width: '108', height: '40', weight: '1050', icons: [Icons.piano], image: 'assets/images/pianos/grand/concert-grand-piano.jpg'),
      _FurnitureSizeOption(name: 'Semi-Concert / Parlor Grand Piano (7ft)', length: '59', width: '84', height: '40', weight: '850', icons: [Icons.piano], image: 'assets/images/pianos/grand/parlor-grand-piano.jpg'),
      _FurnitureSizeOption(name: 'Classic Baby Grand Piano (5ft)', length: '58', width: '60', height: '40', weight: '620', icons: [Icons.piano], image: 'assets/images/pianos/grand/baby-grand-piano.jpg'),
      _FurnitureSizeOption(name: 'Petite / Apartment Grand Piano (4ft 8in)', length: '57', width: '56', height: '40', weight: '550', icons: [Icons.piano], image: 'assets/images/pianos/grand/petite-apartment-grand-piano.jpg'),
    ],
    'Digital Piano': [
      _FurnitureSizeOption(name: 'Full Wooden Cabinet Digital Piano', length: '55', width: '18', height: '36', weight: '130', icons: [Icons.piano], image: 'assets/images/pianos/digital/wooden-cabinet-digital-piano.jpg'),
      _FurnitureSizeOption(name: 'Contemporary Slimline Digital Piano', length: '52', width: '14', height: '32', weight: '85', icons: [Icons.piano], image: 'assets/images/pianos/digital/slimline-digital-piano.jpg'),
      _FurnitureSizeOption(name: 'Professional Stage Synthesizer & Stand', length: '54', width: '16', height: '34', weight: '55', icons: [Icons.piano], image: 'assets/images/pianos/digital/stage-synthesizer.jpg'),
      _FurnitureSizeOption(name: 'Hybrid Acoustic-Digital Piano', length: '58', width: '22', height: '40', weight: '240', icons: [Icons.piano], image: 'assets/images/pianos/digital/hybrid-acoustic-digital-piano.jpg'),
    ],
    'Player Piano': [
      _FurnitureSizeOption(name: 'Self-Playing Modern Grand Piano', length: '59', width: '72', height: '40', weight: '880', icons: [Icons.piano], image: 'assets/images/pianos/player/self-playing-grand-piano.jpg'),
      _FurnitureSizeOption(name: 'Self-Playing Upright Piano', length: '58', width: '25', height: '48', weight: '520', icons: [Icons.piano], image: 'assets/images/pianos/player/self-playing-upright-piano.jpg'),
      _FurnitureSizeOption(name: 'Antique Oak Pneumatic Roll Player Piano', length: '62', width: '28', height: '54', weight: '650', icons: [Icons.piano], image: 'assets/images/pianos/player/antique-roll-player-piano.jpg'),
      _FurnitureSizeOption(name: 'Art Deco Nickelodeon Player Piano', length: '60', width: '30', height: '64', weight: '750', icons: [Icons.piano], image: 'assets/images/pianos/player/nickelodeon-player-piano.jpg'),
    ],
    'Pool Table 7ft': [
      _FurnitureSizeOption(name: 'Classic 7ft Slate Pool Table', length: '84', width: '48', height: '32', weight: '700', icons: [Icons.table_bar], image: 'assets/images/pool-tables/7ft/classic-7ft-slate-table.jpg'),
      _FurnitureSizeOption(name: 'Modern Minimalist 7ft Billiard Table', length: '84', width: '48', height: '32', weight: '650', icons: [Icons.table_bar], image: 'assets/images/pool-tables/7ft/modern-minimalist-7ft-table.jpg'),
      _FurnitureSizeOption(name: 'Rustic Farmhouse 7ft Dining Table Combo', length: '86', width: '50', height: '32', weight: '750', icons: [Icons.table_bar], image: 'assets/images/pool-tables/7ft/farmhouse-dining-combo-7ft.jpg'),
      _FurnitureSizeOption(name: 'Folding Leg 7ft Portable Pool Table', length: '80', width: '44', height: '31', weight: '220', icons: [Icons.table_bar], image: 'assets/images/pool-tables/7ft/folding-leg-portable-7ft.jpg'),
    ],
    'Pool Table 8ft': [
      _FurnitureSizeOption(name: 'Executive 8ft Slate Pool Table', length: '96', width: '54', height: '32', weight: '850', icons: [Icons.table_bar], image: 'assets/images/pool-tables/8ft/executive-8ft-slate-table.jpg'),
      _FurnitureSizeOption(name: 'Industrial Steel Beam 8ft Table', length: '96', width: '54', height: '32', weight: '890', icons: [Icons.table_bar], image: 'assets/images/pool-tables/8ft/industrial-steel-8ft-table.jpg'),
      _FurnitureSizeOption(name: 'Ornate Hand-Carved Mahogany 8ft Table', length: '98', width: '56', height: '32', weight: '920', icons: [Icons.table_bar], image: 'assets/images/pool-tables/8ft/carved-mahogany-8ft-table.jpg'),
      _FurnitureSizeOption(name: 'Mid-Century Walnut 8ft Billiard Table', length: '96', width: '54', height: '32', weight: '820', icons: [Icons.table_bar], image: 'assets/images/pool-tables/8ft/mid-century-walnut-8ft-table.jpg'),
    ],
    'Pool Table 9ft': [
      _FurnitureSizeOption(name: 'Official Tournament 9ft Competition Table', length: '108', width: '60', height: '32', weight: '1050', icons: [Icons.table_bar], image: 'assets/images/pool-tables/9ft/tournament-9ft-competition-table.jpg'),
      _FurnitureSizeOption(name: 'Grand Carom Heated 9ft Billiard Table', length: '112', width: '62', height: '32', weight: '1200', icons: [Icons.table_bar], image: 'assets/images/pool-tables/9ft/carom-heated-9ft-billiard-table.jpg'),
      _FurnitureSizeOption(name: 'Modern Pedestal Arch 9ft Slate Table', length: '108', width: '60', height: '32', weight: '1100', icons: [Icons.table_bar], image: 'assets/images/pool-tables/9ft/pedestal-arch-9ft-slate-table.jpg'),
      _FurnitureSizeOption(name: 'Luxury Gold Accented 9ft Exhibition Table', length: '110', width: '62', height: '32', weight: '1150', icons: [Icons.table_bar], image: 'assets/images/pool-tables/9ft/luxury-gold-9ft-exhibition-table.jpg'),
    ],
    'Coin Operated': [
      _FurnitureSizeOption(name: 'Valley Commercial 7ft Coin-Op Bar Table', length: '88', width: '50', height: '32', weight: '710', icons: [Icons.paid], image: 'assets/images/pool-tables/coin-operated/valley-commercial-coin-op-table.jpg'),
      _FurnitureSizeOption(name: 'Diamond Smart Dollar Bill Acceptor Table', length: '92', width: '52', height: '32', weight: '820', icons: [Icons.paid], image: 'assets/images/pool-tables/coin-operated/diamond-smart-bill-acceptor-table.jpg'),
      _FurnitureSizeOption(name: 'Vintage Dynamo Coin-Operated Table', length: '88', width: '50', height: '32', weight: '690', icons: [Icons.paid], image: 'assets/images/pool-tables/coin-operated/vintage-dynamo-coin-op-table.jpg'),
      _FurnitureSizeOption(name: 'Glow Neon Arcade Coin-Op Table', length: '88', width: '50', height: '32', weight: '730', icons: [Icons.paid], image: 'assets/images/pool-tables/coin-operated/glow-neon-arcade-coin-op-table.jpg'),
    ],
  };

  // Preferred Pickup Option
  String _preferredVehicleType = 'individual_car'; // individual_car, box_truck, tow_truck, car_hauler

  final Map<String, Map<String, dynamic>> _vehiclePreferences = {
    'individual_car': {'label': 'Sedan / SUV', 'pickupFee': 30, 'icon': 'IndividualCar.png'},
    'box_truck': {'label': 'Box Truck', 'pickupFee': 75, 'icon': 'BoxTruck.png'},
    'tow_truck': {'label': 'Tow Truck', 'pickupFee': 100, 'icon': 'TowTruck.jpeg'},
    'car_hauler': {'label': 'Car Hauler', 'pickupFee': 150, 'icon': 'CarHauler.jpeg'},
  };

  // Calculated Results State
  double? _estimatedDistanceMiles;
  double? _estimatedPrice;

  // Calculation Logic (Matches Angular shipment-data.service.ts)
  double _calculatePerMileCharge(double miles, String vehicleType) {
    double remaining = miles;
    double cost = 0;

    final Map<String, List<double>> rates = {
      // Tiers: [0-50, 50-150, 150-300, 300+]
      'individual_car': [1.80, 1.50, 1.20, 0.90],
      'box_truck': [2.50, 2.20, 1.80, 1.50],
      'tow_truck': [3.50, 3.00, 2.50, 2.00],
      'car_hauler': [2.00, 1.60, 1.30, 1.00],
    };

    final selectedRates = rates[vehicleType] ?? rates['individual_car']!;

    // Tier 1: 0 - 50 miles
    if (remaining > 0) {
      double slab = remaining < 50 ? remaining : 50;
      cost += slab * selectedRates[0];
      remaining -= slab;
    }
    // Tier 2: 50 - 150 miles
    if (remaining > 0) {
      double slab = remaining < 100 ? remaining : 100;
      cost += slab * selectedRates[1];
      remaining -= slab;
    }
    // Tier 3: 150 - 300 miles
    if (remaining > 0) {
      double slab = remaining < 150 ? remaining : 150;
      cost += slab * selectedRates[2];
      remaining -= slab;
    }
    // Tier 4: 300+ miles
    if (remaining > 0) {
      cost += remaining * selectedRates[3];
    }

    return (cost * 100).roundToDouble() / 100;
  }

  Future<void> _calculatePriceAndDistance() async {
    if (_pickupAddressController.text.isEmpty || _deliveryAddressController.text.isEmpty) {
      return;
    }

    double miles = 18.5; // Default fallback

    if (_pickupPlaceId != null && _deliveryPlaceId != null) {
      final double? dist = await GoogleMapsService.getDistanceInMiles(_pickupPlaceId!, _deliveryPlaceId!);
      if (dist != null) {
        miles = dist;
      }
    } else {
      // Fallback distance estimation based on text content
      if (_pickupAddressController.text.toLowerCase().contains('scottsdale') ||
          _deliveryAddressController.text.toLowerCase().contains('mesa')) {
        miles = 24.8;
      } else if (_pickupAddressController.text.toLowerCase().contains('tucson')) {
        miles = 112.4;
      }
    }

    double pickupFee = (_vehiclePreferences[_preferredVehicleType]!['pickupFee'] as int).toDouble();
    double distanceCharge = _calculatePerMileCharge(miles, _preferredVehicleType);
    double total = pickupFee + distanceCharge;

    setState(() {
      _estimatedDistanceMiles = double.parse(miles.toStringAsFixed(1));
      _estimatedPrice = (total * 100).roundToDouble() / 100;
    });
  }

  List<Map<String, dynamic>> _resolveItemsForPayload() {
    if (_selectedCategory == 'Vehicles & Boats') {
      return _vehicleItems.map((v) => {
        'itemType': v['model'] ?? 'Vehicle',
        'quantity': 1,
        'vehicle': {
          'year': int.tryParse(v['year']?.toString() ?? '') ?? 2022,
          'make': v['make'] ?? 'Unknown',
          'model': v['model'] ?? 'Unknown',
          'operable': v['startsDrives'] ?? true,
          'flatTires': v['flatTires'] ?? false,
          'convertible': v['convertible'] ?? false,
          'modified': v['modified'] ?? false,
        },
        'imageUrls': <String>[],
      }).toList();
    } else {
      return _householdItems.map((h) => {
        'itemType': h['type'] != null && h['type'].toString().isNotEmpty ? h['type'].toString() : 'Household Item',
        'quantity': h['quantity'] ?? 1,
        'dimensions': {
          'length': double.tryParse(h['length']?.toString() ?? '') ?? 0.0,
          'width': double.tryParse(h['width']?.toString() ?? '') ?? 0.0,
          'height': double.tryParse(h['height']?.toString() ?? '') ?? 0.0,
          'sizeUnit': h['sizeUnit'] ?? 'in',
          'weight': double.tryParse(h['weight']?.toString() ?? '') ?? 0.0,
          'weightUnit': h['weightUnit'] ?? 'lbs',
        },
        'imageUrls': <String>[],
      }).toList();
    }
  }

  void _clearSummary() {
    setState(() {
      _selectedCategory = null;
      _selectedSubcategory = null;
      _pickupAddressController.clear();
      _deliveryAddressController.clear();
      _pickupPlaceId = null;
      _deliveryPlaceId = null;
      _fromDate = null;
      _toDate = null;
      _estimatedDistanceMiles = null;
      _estimatedPrice = null;
      _vehicleItems = [
        {'year': '2022', 'make': null, 'model': null, 'startsDrives': true, 'flatTires': false}
      ];
      _householdItems = [
        {'type': '', 'length': '', 'width': '', 'height': '', 'sizeUnit': 'in', 'weight': '', 'weightUnit': 'lbs', 'quantity': 1}
      ];
      _rebuildCounters = [0];
    });
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: (_fromDate != null && _toDate != null)
          ? DateTimeRange(start: _fromDate!, end: _toDate!)
          : null,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.darkText,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _fromDate = picked.start;
        _toDate = picked.end;
      });
      _calculatePriceAndDistance();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(currentRoute: '/newshipment'),
      endDrawer: const MobileDrawer(currentRoute: '/newshipment'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: ResponsiveContainer(
                maxWidth: 950,
                child: Container(
                  padding: EdgeInsets.all(Responsive.isMobile(context) ? 16 : 32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.darkNavy.withOpacity(0.08),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'NEW SHIPMENT',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'List a Shipment Request',
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.darkText),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Select your category, item details, pickup dates, and addresses to generate instant quote estimates.',
                          style: TextStyle(color: AppColors.secondaryText, fontSize: 14),
                        ),
                        const SizedBox(height: 28),
                        const Divider(),
                        const SizedBox(height: 24),

                        // STEP 1: CATEGORY & SUBCATEGORY
                        const Text('1. Category & Subcategory', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 16),
                        Responsive.isMobile(context)
                            ? Column(
                                children: [
                                  DropdownButtonFormField<String>(
                                  isExpanded: true,
                                    value: _selectedCategory,
                                    decoration: const InputDecoration(labelText: 'Select Category'),
                                    items: _categoryData.keys
                                        .map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis, maxLines: 1)))
                                        .toList(),
                                    onChanged: (val) {
                                      setState(() {
                                        _selectedCategory = val;
                                        _selectedSubcategory = null;
                                      });
                                    },
                                    validator: (val) => val == null ? 'Select a category' : null,
                                  ),
                                  const SizedBox(height: 16),
                                  DropdownButtonFormField<String>(
                                  isExpanded: true,
                                    value: _selectedSubcategory,
                                    decoration: const InputDecoration(labelText: 'Select Subcategory'),
                                    items: (_selectedCategory == null ? <String>[] : _categoryData[_selectedCategory]!)
                                        .map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis, maxLines: 1)))
                                        .toList(),
                                    onChanged: (val) => setState(() => _selectedSubcategory = val),
                                    validator: (val) => val == null ? 'Select a subcategory' : null,
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                      value: _selectedCategory,
                                      decoration: const InputDecoration(labelText: 'Select Category'),
                                      items: _categoryData.keys
                                          .map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis, maxLines: 1)))
                                          .toList(),
                                      onChanged: (val) {
                                        setState(() {
                                          _selectedCategory = val;
                                          _selectedSubcategory = null;
                                        });
                                      },
                                      validator: (val) => val == null ? 'Select a category' : null,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                      value: _selectedSubcategory,
                                      decoration: const InputDecoration(labelText: 'Select Subcategory'),
                                      items: (_selectedCategory == null ? <String>[] : _categoryData[_selectedCategory]!)
                                          .map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis, maxLines: 1)))
                                          .toList(),
                                      onChanged: (val) => setState(() => _selectedSubcategory = val),
                                      validator: (val) => val == null ? 'Select a subcategory' : null,
                                    ),
                                  ),
                                ],
                              ),
                        const SizedBox(height: 32),

                        // STEP 2: DYNAMIC SPECIFICATIONS FORM
                        if (_selectedCategory != null && _selectedSubcategory != null) ...[
                          Text(
                            '2. ${_selectedCategory == 'Vehicles & Boats' ? 'Vehicle Information' : 'Item Details & Dimensions'}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 16),
                          if (_selectedCategory == 'Vehicles & Boats') ...[
                            _buildVehicleFormsList(),
                          ] else ...[
                            _buildHouseholdFormsList(),
                          ],
                          const SizedBox(height: 32),
                        ],

                        // STEP 3: SHIPMENT PICKUP DATES
                        const Text('3. Shipment Pickup Dates', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 16),
                        Responsive.isMobile(context)
                            ? Column(
                                children: [
                                  InkWell(
                                    onTap: () => _selectDateRange(context),
                                    child: InputDecorator(
                                      decoration: const InputDecoration(
                                        labelText: 'From Date',
                                        prefixIcon: Icon(Icons.calendar_today, color: AppColors.primary),
                                      ),
                                      child: Text(_fromDate == null ? 'Select From Date' : '${_fromDate!.month}/${_fromDate!.day}/${_fromDate!.year}'),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  InkWell(
                                    onTap: () => _selectDateRange(context),
                                    child: InputDecorator(
                                      decoration: const InputDecoration(
                                        labelText: 'To Date',
                                        prefixIcon: Icon(Icons.event, color: AppColors.primary),
                                      ),
                                      child: Text(_toDate == null ? 'Select To Date' : '${_toDate!.month}/${_toDate!.day}/${_toDate!.year}'),
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => _selectDateRange(context),
                                      child: InputDecorator(
                                        decoration: const InputDecoration(
                                          labelText: 'From Date',
                                          prefixIcon: Icon(Icons.calendar_today, color: AppColors.primary),
                                        ),
                                        child: Text(_fromDate == null ? 'Select From Date' : '${_fromDate!.month}/${_fromDate!.day}/${_fromDate!.year}'),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => _selectDateRange(context),
                                      child: InputDecorator(
                                        decoration: const InputDecoration(
                                          labelText: 'To Date',
                                          prefixIcon: Icon(Icons.event, color: AppColors.primary),
                                        ),
                                        child: Text(_toDate == null ? 'Select To Date' : '${_toDate!.month}/${_toDate!.day}/${_toDate!.year}'),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                        const SizedBox(height: 32),

                        // STEP 4: PICKUP & DELIVERY LOCATIONS
                        const Text('4. Pickup & Delivery Locations', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 16),
                        _buildAddressAutocomplete(
                          label: 'Pickup Location Address',
                          controller: _pickupAddressController,
                          focusNode: _pickupFocusNode,
                          prefixIcon: Icons.location_on,
                          hintText: 'e.g. 123 Main St, Phoenix, AZ 85001',
                          onSelectedPlace: (placeId) => _pickupPlaceId = placeId,
                        ),
                        const SizedBox(height: 16),
                        _buildAddressAutocomplete(
                          label: 'Delivery Location Address',
                          controller: _deliveryAddressController,
                          focusNode: _deliveryFocusNode,
                          prefixIcon: Icons.navigation,
                          hintText: 'e.g. 456 Grand Ave, Scottsdale, AZ 85251',
                          onSelectedPlace: (placeId) => _deliveryPlaceId = placeId,
                        ),
                        const SizedBox(height: 32),

                        // STEP 5: PREFERRED PICKUP OPTIONS (VEHICLE PREFERENCES)
                        const Text('5. Preferred Pickup Vehicle Option', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 16),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: Responsive.isMobile(context) ? 2 : 4,
                            childAspectRatio: 1.2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: _vehiclePreferences.keys.length,
                          itemBuilder: (context, index) {
                            final key = _vehiclePreferences.keys.elementAt(index);
                            final option = _vehiclePreferences[key]!;
                            final isSelected = _preferredVehicleType == key;

                            return InkWell(
                              onTap: () {
                                setState(() => _preferredVehicleType = key);
                                _calculatePriceAndDistance();
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.primaryLight : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected ? AppColors.primary : AppColors.secondaryText.withOpacity(0.2),
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.network(
                                      ApiConfig.getAssetUrl('vehicles/${option['icon']}'),
                                      height: 40,
                                      loadingBuilder: (context, child, loadingProgress) {
                                        if (loadingProgress == null) return child;
                                        return const SizedBox(
                                          height: 40,
                                          width: 40,
                                          child: Center(
                                            child: SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(strokeWidth: 2),
                                            ),
                                          ),
                                        );
                                      },
                                      errorBuilder: (context, error, stackTrace) => Image.asset(
                                        'assets/vehicles/${option['icon']}',
                                        height: 40,
                                        errorBuilder: (context, err2, stackTrace2) => const Icon(
                                          Icons.local_shipping,
                                          size: 32,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      option['label'],
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                        color: isSelected ? AppColors.primary : AppColors.darkText,
                                      ),
                                    ),
                                    Text(
                                      '+\$${option['pickupFee']} base',
                                      style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 32),

                        // SUMMARY & CALCULATION CARD
                        if (_estimatedPrice != null) ...[
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                            ),
                             child: Responsive.isMobile(context)
                                ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Estimated Google Route Distance:', style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${_estimatedDistanceMiles!} miles',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.darkText),
                                      ),
                                      const SizedBox(height: 16),
                                      const Text('Estimated Price:', style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                                      const SizedBox(height: 4),
                                      Text(
                                        '\$${_estimatedPrice!.toStringAsFixed(2)}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 28, color: AppColors.primary),
                                      ),
                                    ],
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text('Estimated Google Route Distance:', style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                                          Text(
                                            '${_estimatedDistanceMiles!} miles',
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.darkText),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          const Text('Estimated Price:', style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                                          Text(
                                            '\$${_estimatedPrice!.toStringAsFixed(2)}',
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 28, color: AppColors.primary),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                          ),
                          const SizedBox(height: 32),
                        ],

                        Responsive.isMobile(context)
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  ElevatedButton(
                                    onPressed: () async {
                                      if (_formKey.currentState!.validate()) {
                                        await _calculatePriceAndDistance();
                                        
                                        double pickupLat = 33.448377;
                                        double pickupLng = -112.074037;
                                        if (_pickupPlaceId != null) {
                                          final coords = await GoogleMapsService.getPlaceLatLng(_pickupPlaceId!);
                                          if (coords != null) {
                                            pickupLat = coords['lat']!;
                                            pickupLng = coords['lng']!;
                                          }
                                        }

                                        double deliveryLat = 33.448377;
                                        double deliveryLng = -112.074037;
                                        if (_deliveryPlaceId != null) {
                                          final coords = await GoogleMapsService.getPlaceLatLng(_deliveryPlaceId!);
                                          if (coords != null) {
                                            deliveryLat = coords['lat']!;
                                            deliveryLng = coords['lng']!;
                                          }
                                        }

                                        final payload = {
                                          'userId': AuthService.currentUser?['id'] ?? 1,
                                          'category': _selectedCategory,
                                          'subcategory': _selectedSubcategory,
                                          'fromDate': _fromDate?.toUtc().toIso8601String(),
                                          'toDate': _toDate?.toUtc().toIso8601String(),
                                          'pickup': {
                                            'address': _pickupAddressController.text,
                                            'lat': pickupLat,
                                            'lng': pickupLng,
                                            'placeId': _pickupPlaceId,
                                          },
                                          'delivery': {
                                            'address': _deliveryAddressController.text,
                                            'lat': deliveryLat,
                                            'lng': deliveryLng,
                                            'placeId': _deliveryPlaceId,
                                          },
                                          'distanceMiles': _estimatedDistanceMiles ?? 0.0,
                                          'estimatedPrice': _estimatedPrice ?? 0.0,
                                          'items': _resolveItemsForPayload(),
                                        };

                                        if (mounted) {
                                          Navigator.pushNamed(
                                            context,
                                            '/price-and-confirmation',
                                            arguments: {
                                              'pickupAddress': _pickupAddressController.text,
                                              'deliveryAddress': _deliveryAddressController.text,
                                              'distance': _estimatedDistanceMiles,
                                              'price': _estimatedPrice,
                                              'vehicleLabel': _vehiclePreferences[_preferredVehicleType]!['label'],
                                              'apiPayload': payload,
                                            },
                                          );
                                        }
                                      }
                                    },
                                    child: const Text('Proceed to Confirmation'),
                                  ),
                                  const SizedBox(height: 12),
                                  OutlinedButton(
                                    onPressed: _clearSummary,
                                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                                    child: const Text('Reset'),
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton(
                                    onPressed: _clearSummary,
                                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                                    child: const Text('Reset'),
                                  ),
                                  const SizedBox(width: 16),
                                  ElevatedButton(
                                    onPressed: () async {
                                      if (_formKey.currentState!.validate()) {
                                        await _calculatePriceAndDistance();

                                        double pickupLat = 33.448377;
                                        double pickupLng = -112.074037;
                                        if (_pickupPlaceId != null) {
                                          final coords = await GoogleMapsService.getPlaceLatLng(_pickupPlaceId!);
                                          if (coords != null) {
                                            pickupLat = coords['lat']!;
                                            pickupLng = coords['lng']!;
                                          }
                                        }

                                        double deliveryLat = 33.448377;
                                        double deliveryLng = -112.074037;
                                        if (_deliveryPlaceId != null) {
                                          final coords = await GoogleMapsService.getPlaceLatLng(_deliveryPlaceId!);
                                          if (coords != null) {
                                            deliveryLat = coords['lat']!;
                                            deliveryLng = coords['lng']!;
                                          }
                                        }

                                        final payload = {
                                          'userId': AuthService.currentUser?['id'] ?? 1,
                                          'category': _selectedCategory,
                                          'subcategory': _selectedSubcategory,
                                          'fromDate': _fromDate?.toUtc().toIso8601String(),
                                          'toDate': _toDate?.toUtc().toIso8601String(),
                                          'pickup': {
                                            'address': _pickupAddressController.text,
                                            'lat': pickupLat,
                                            'lng': pickupLng,
                                            'placeId': _pickupPlaceId,
                                          },
                                          'delivery': {
                                            'address': _deliveryAddressController.text,
                                            'lat': deliveryLat,
                                            'lng': deliveryLng,
                                            'placeId': _deliveryPlaceId,
                                          },
                                          'distanceMiles': _estimatedDistanceMiles ?? 0.0,
                                          'estimatedPrice': _estimatedPrice ?? 0.0,
                                          'items': _resolveItemsForPayload(),
                                        };

                                        if (mounted) {
                                          Navigator.pushNamed(
                                            context,
                                            '/price-and-confirmation',
                                            arguments: {
                                              'pickupAddress': _pickupAddressController.text,
                                              'deliveryAddress': _deliveryAddressController.text,
                                              'distance': _estimatedDistanceMiles,
                                              'price': _estimatedPrice,
                                              'vehicleLabel': _vehiclePreferences[_preferredVehicleType]!['label'],
                                              'apiPayload': payload,
                                            },
                                          );
                                        }
                                      }
                                    },
                                    child: const Text('Proceed to Confirmation'),
                                  ),
                                ],
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const Footer(),
          ],
        ),
      ),
    );
  }

  // BUILDER FOR VEHICLE ENTRIES
  Widget _buildVehicleFormsList() {
    final isMotorcycle = _selectedSubcategory == 'Motorcycles & Mopeds';
    final makesList = isMotorcycle ? _motorcycleModelsByMake.keys.toList() : _carModelsByMake.keys.toList();

    return Column(
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _vehicleItems.length,
          itemBuilder: (context, i) {
            final vehicle = _vehicleItems[i];
            final selectedMake = vehicle['make'];
            final modelsList = selectedMake != null
                ? (isMotorcycle ? _motorcycleModelsByMake[selectedMake] : _carModelsByMake[selectedMake]) ?? <String>[]
                : <String>[];

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.backgroundLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.secondaryText.withOpacity(0.15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Vehicle ${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      if (_vehicleItems.length > 1)
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => setState(() => _vehicleItems.removeAt(i)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Responsive.isMobile(context)
                      ? Column(
                          children: [
                            DropdownButtonFormField<String>(
                                  isExpanded: true,
                              value: vehicle['year'],
                              decoration: const InputDecoration(labelText: 'Year'),
                              items: List.generate(46, (idx) => (1980 + idx).toString())
                                  .map((y) => DropdownMenuItem(value: y, child: Text(y)))
                                  .toList(),
                              onChanged: (val) => setState(() => vehicle['year'] = val),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                                  isExpanded: true,
                              value: vehicle['make'],
                              decoration: const InputDecoration(labelText: 'Make'),
                              items: makesList.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                              onChanged: (val) {
                                setState(() {
                                  vehicle['make'] = val;
                                  vehicle['model'] = null;
                                });
                              },
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                                  isExpanded: true,
                              value: vehicle['model'],
                              decoration: const InputDecoration(labelText: 'Model'),
                              items: modelsList.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                              onChanged: (val) => setState(() => vehicle['model'] = val),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                value: vehicle['year'],
                                decoration: const InputDecoration(labelText: 'Year'),
                                items: List.generate(46, (idx) => (1980 + idx).toString())
                                    .map((y) => DropdownMenuItem(value: y, child: Text(y)))
                                    .toList(),
                                onChanged: (val) => setState(() => vehicle['year'] = val),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                value: vehicle['make'],
                                decoration: const InputDecoration(labelText: 'Make'),
                                items: makesList.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                                onChanged: (val) {
                                  setState(() {
                                    vehicle['make'] = val;
                                    vehicle['model'] = null;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                value: vehicle['model'],
                                decoration: const InputDecoration(labelText: 'Model'),
                                items: modelsList.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                                onChanged: (val) => setState(() => vehicle['model'] = val),
                              ),
                            ),
                          ],
                        ),
                  const SizedBox(height: 16),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      const Text('Starts & Drives:', style: TextStyle(fontWeight: FontWeight.w600)),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<bool>(
                            value: true,
                            groupValue: vehicle['startsDrives'],
                            onChanged: (val) => setState(() => vehicle['startsDrives'] = val),
                          ),
                          const Text('Yes'),
                          Radio<bool>(
                            value: false,
                            groupValue: vehicle['startsDrives'],
                            onChanged: (val) => setState(() => vehicle['startsDrives'] = val),
                          ),
                          const Text('No'),
                        ],
                      ),
                      const SizedBox(width: 12),
                      const Text('Flat Tires:', style: TextStyle(fontWeight: FontWeight.w600)),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<bool>(
                            value: true,
                            groupValue: vehicle['flatTires'],
                            onChanged: (val) => setState(() => vehicle['flatTires'] = val),
                          ),
                          const Text('Yes'),
                          Radio<bool>(
                            value: false,
                            groupValue: vehicle['flatTires'],
                            onChanged: (val) => setState(() => vehicle['flatTires'] = val),
                          ),
                          const Text('No'),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        TextButton.icon(
          onPressed: () {
            setState(() {
              _vehicleItems.add({'year': '2022', 'make': null, 'model': null, 'startsDrives': true, 'flatTires': false});
            });
          },
          icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
          label: const Text('Add Another Vehicle', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildSizeSelector(Map<String, dynamic> item, int index, String dropdownValue) {
    final options = _sizeOptionsMap[dropdownValue];
    if (options == null || options.isEmpty) {
      return const SizedBox.shrink();
    }
    final prefix = '$dropdownValue - ';
    final currentType = item['type']?.toString() ?? '';

    _FurnitureSizeOption? selectedOpt;
    for (final opt in options) {
      if (currentType == '$prefix${opt.name}') {
        selectedOpt = opt;
        break;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(
          'Select Standard $dropdownValue Size:',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 165,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: options.length,
            itemBuilder: (context, optIdx) {
              final opt = options[optIdx];
              final optionType = '$prefix${opt.name}';
              final isSelected = currentType == optionType;

              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      item['type'] = optionType;
                      item['length'] = opt.length;
                      item['width'] = opt.width;
                      item['height'] = opt.height;
                      item['weight'] = opt.weight;
                      _rebuildCounters[index]++;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 135,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isSelected
                              ? AppColors.primary.withOpacity(0.18)
                              : Colors.black.withOpacity(0.04),
                          blurRadius: isSelected ? 8 : 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Image Thumbnail with checkmark badge
                        Expanded(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Container(
                                color: Colors.grey.shade100,
                                child: opt.image != null && opt.image!.isNotEmpty
                                    ? Image.asset(
                                        opt.image!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Center(
                                            child: Icon(
                                              opt.icons.isNotEmpty ? opt.icons.first : Icons.inventory_2,
                                              color: isSelected ? AppColors.primary : Colors.grey.shade400,
                                              size: 28,
                                            ),
                                          );
                                        },
                                      )
                                    : Center(
                                        child: Icon(
                                          opt.icons.isNotEmpty ? opt.icons.first : Icons.inventory_2,
                                          color: isSelected ? AppColors.primary : Colors.grey.shade400,
                                          size: 28,
                                        ),
                                      ),
                              ),
                              if (isSelected)
                                Positioned(
                                  top: 6,
                                  right: 6,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 13,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        // Label & specs
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                opt.name,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                  color: isSelected ? AppColors.primary : AppColors.darkText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${opt.length}"x${opt.width}"x${opt.height}"',
                                style: const TextStyle(fontSize: 9.5, color: AppColors.secondaryText),
                              ),
                              const SizedBox(height: 3),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.primary.withOpacity(0.12) : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${opt.weight} lbs',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected ? AppColors.primary : Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (selectedOpt != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.primary.withOpacity(0.25)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedOpt.name,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        '${selectedOpt.length}"L x ${selectedOpt.width}"W x ${selectedOpt.height}"H (${selectedOpt.weight} lbs)',
                        style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Auto-Filled',
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // BUILDER FOR HOUSEHOLD / FREIGHT ITEMS
  Widget _buildHouseholdFormsList() {
    return Column(
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _householdItems.length,
          itemBuilder: (context, i) {
            final item = _householdItems[i];

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.backgroundLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.secondaryText.withOpacity(0.15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Item ${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      if (_householdItems.length > 1)
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => setState(() {
                            _householdItems.removeAt(i);
                            _rebuildCounters.removeAt(i);
                          }),
                        ),
                    ],
                  ),
                  Builder(
                    builder: (context) {
                      final options = _getTypeOptions(_selectedSubcategory);
                      if (options.isNotEmpty) {
                        final dropdownOptions = options.contains('Other') ? options : [...options, 'Other'];
                        final currentType = item['type']?.toString() ?? '';
                        String? dropdownValue;
                        if (currentType.isNotEmpty) {
                          if (options.contains(currentType)) {
                            dropdownValue = currentType;
                          } else {
                            String? matchedKey;
                            for (final key in _sizeOptionsMap.keys) {
                              if (currentType.startsWith('$key - ') && options.contains(key)) {
                                matchedKey = key;
                                break;
                              }
                            }
                            if (matchedKey != null) {
                              dropdownValue = matchedKey;
                            } else {
                              dropdownValue = 'Other';
                            }
                          }
                        }

                        final showCustomField = dropdownValue == 'Other';
                        final showSizeSelector = dropdownValue != null && _sizeOptionsMap.containsKey(dropdownValue);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              value: dropdownValue,
                              decoration: InputDecoration(
                                labelText: '${_selectedSubcategory ?? "Item"} Type / Description',
                              ),
                              items: dropdownOptions
                                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                                  .toList(),
                              onChanged: (val) {
                                setState(() {
                                  if (val == 'Other') {
                                    item['type'] = 'Other';
                                  } else {
                                    item['type'] = val ?? '';
                                    // Clear size inputs when switching categories
                                    item['length'] = '';
                                    item['width'] = '';
                                    item['height'] = '';
                                    item['weight'] = '';
                                    _rebuildCounters[i]++;
                                  }
                                });
                              },
                              validator: (val) => val == null || val.isEmpty ? 'Please select a type' : null,
                            ),
                            if (showSizeSelector)
                              _buildSizeSelector(item, i, dropdownValue),
                            if (showCustomField) ...[
                              const SizedBox(height: 12),
                              TextFormField(
                                key: ValueKey('custom_type_${i}_${item.hashCode}'),
                                initialValue: currentType == 'Other' ? '' : currentType,
                                decoration: InputDecoration(
                                  labelText: 'Custom ${_selectedSubcategory ?? "Item"} Type / Description',
                                  hintText: 'e.g. Bookshelf, Armchair, Coffee Table',
                                ),
                                onChanged: (val) {
                                  setState(() {
                                    item['type'] = val;
                                  });
                                },
                                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter custom type' : null,
                              ),
                            ],
                          ],
                        );
                      } else {
                        return TextFormField(
                          initialValue: item['type'],
                          decoration: InputDecoration(
                            labelText: '${_selectedSubcategory ?? "Item"} Type / Description',
                            hintText: 'e.g. 3-Seater Sofa, Refrigerator, Dining Table',
                          ),
                          onChanged: (val) => item['type'] = val,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Responsive.isMobile(context)
                      ? Column(
                          children: [
                            Row(
                              children: [
                                                               Expanded(
                                  child: TextFormField(
                                    key: ValueKey('length_${i}_${_rebuildCounters[i]}'),
                                    initialValue: item['length'],
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(labelText: 'Length'),
                                    onChanged: (val) => item['length'] = val,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextFormField(
                                    key: ValueKey('width_${i}_${_rebuildCounters[i]}'),
                                    initialValue: item['width'],
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(labelText: 'Width'),
                                    onChanged: (val) => item['width'] = val,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    key: ValueKey('height_${i}_${_rebuildCounters[i]}'),
                                    initialValue: item['height'],
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(labelText: 'Height'),
                                    onChanged: (val) => item['height'] = val,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 90,
                                  child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                    value: item['sizeUnit'],
                                    decoration: const InputDecoration(labelText: 'Unit'),
                                    items: ['in', 'ft', 'cm', 'm'].map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                                    onChanged: (val) => setState(() => item['sizeUnit'] = val),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                key: ValueKey('d_length_${i}_${_rebuildCounters[i]}'),
                                initialValue: item['length'],
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Length'),
                                onChanged: (val) => item['length'] = val,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                key: ValueKey('d_width_${i}_${_rebuildCounters[i]}'),
                                initialValue: item['width'],
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Width'),
                                onChanged: (val) => item['width'] = val,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                key: ValueKey('d_height_${i}_${_rebuildCounters[i]}'),
                                initialValue: item['height'],
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Height'),
                                onChanged: (val) => item['height'] = val,
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 90,
                              child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                value: item['sizeUnit'],
                                decoration: const InputDecoration(labelText: 'Unit'),
                                items: ['in', 'ft', 'cm', 'm'].map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                                onChanged: (val) => setState(() => item['sizeUnit'] = val),
                              ),
                            ),
                          ],
                        ),
                  const SizedBox(height: 16),
                  Responsive.isMobile(context)
                      ? Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    key: ValueKey('weight_${i}_${_rebuildCounters[i]}'),
                                    initialValue: item['weight'],
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(labelText: 'Est. Weight'),
                                    onChanged: (val) => item['weight'] = val,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 90,
                                  child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                    value: item['weightUnit'],
                                    decoration: const InputDecoration(labelText: 'Unit'),
                                    items: ['lbs', 'kg'].map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                                    onChanged: (val) => setState(() => item['weightUnit'] = val),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              initialValue: item['quantity'].toString(),
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Qty'),
                              onChanged: (val) => item['quantity'] = int.tryParse(val) ?? 1,
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                key: ValueKey('d_weight_${i}_${_rebuildCounters[i]}'),
                                initialValue: item['weight'],
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Est. Weight'),
                                onChanged: (val) => item['weight'] = val,
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 90,
                              child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                value: item['weightUnit'],
                                decoration: const InputDecoration(labelText: 'Unit'),
                                items: ['lbs', 'kg'].map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                                onChanged: (val) => setState(() => item['weightUnit'] = val),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 1,
                              child: TextFormField(
                                initialValue: item['quantity'].toString(),
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Qty'),
                                onChanged: (val) => item['quantity'] = int.tryParse(val) ?? 1,
                              ),
                            ),
                          ],
                        ),
                ],
              ),
            );
          },
        ),
        TextButton.icon(
          onPressed: () {
            setState(() {
              _householdItems.add({'type': '', 'length': '', 'width': '', 'height': '', 'sizeUnit': 'in', 'weight': '', 'weightUnit': 'lbs', 'quantity': 1});
              _rebuildCounters.add(0);
            });
          },
          icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
          label: const Text('Add Another Item', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildAddressAutocomplete({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    required IconData prefixIcon,
    required String hintText,
    required Function(String placeId) onSelectedPlace,
  }) {
    return Autocomplete<Map<String, String>>(
      textEditingController: controller,
      focusNode: focusNode,
      displayStringForOption: (option) => option['description'] ?? '',
      optionsBuilder: (TextEditingValue textEditingValue) async {
        if (textEditingValue.text.length < 3) {
          return const Iterable<Map<String, String>>.empty();
        }
        return await GoogleMapsService.getSuggestions(textEditingValue.text);
      },
      onSelected: (Map<String, String> selection) {
        setState(() {
          controller.text = selection['description'] ?? '';
        });
        onSelectedPlace(selection['place_id'] ?? '');
        _calculatePriceAndDistance();
        // Defer validation to the next event loop tick to ensure the FormField's
        // value has been updated from the controller first.
        Future.delayed(Duration.zero, () {
          _formKey.currentState?.validate();
        });
      },
      fieldViewBuilder: (context, fieldController, focusNode, onFieldSubmitted) {
        return TextFormField(
          controller: fieldController,
          focusNode: focusNode,
          autovalidateMode: AutovalidateMode.onUserInteraction, // Auto-validate on user interaction to clear error text instantly
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(prefixIcon, color: AppColors.primary),
            hintText: hintText,
          ),
          validator: (val) => val == null || val.isEmpty ? 'Please enter address' : null,
          onChanged: (val) {
            _calculatePriceAndDistance();
          },
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 8.0,
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
            child: Container(
              width: 320,
              constraints: const BoxConstraints(maxHeight: 250),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (BuildContext context, int index) {
                  final Map<String, String> option = options.elementAt(index);
                  return ListTile(
                    leading: const Icon(Icons.location_on, color: AppColors.primary, size: 20),
                    title: Text(
                      option['description'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.darkText, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    onTap: () => onSelected(option),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FurnitureSizeOption {
  final String name;
  final String length;
  final String width;
  final String height;
  final String weight;
  final List<IconData> icons;
  final String? image;

  const _FurnitureSizeOption({
    required this.name,
    required this.length,
    required this.width,
    required this.height,
    required this.weight,
    required this.icons,
    this.image,
  });
}
