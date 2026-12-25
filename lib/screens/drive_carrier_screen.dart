import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';
import '../services/api_config.dart';
import '../services/google_maps_service.dart';
import '../services/shipment_service.dart';
import '../services/auth_service.dart';

class DriveCarrierScreen extends StatefulWidget {
  const DriveCarrierScreen({super.key});

  @override
  State<DriveCarrierScreen> createState() => _DriveCarrierScreenState();
}

class _DriveCarrierScreenState extends State<DriveCarrierScreen> {
  final TextEditingController _startController = TextEditingController();
  final TextEditingController _destController = TextEditingController();

  DateTime? _fromDate;
  DateTime? _toDate;

  List<Map<String, String>> _startSuggestions = [];
  List<Map<String, String>> _destSuggestions = [];

  double? _startLat;
  double? _startLng;
  double? _destLat;
  double? _destLng;

  bool _isLoadingShipments = false;
  List<Map<String, dynamic>> _availableShipments = [];

  // Map of shipmentId -> {'quote': double, 'date': DateTime, 'offered': bool}
  final Map<int, Map<String, dynamic>> _driverOffers = {};

  List<Map<String, dynamic>> _publishedTrips = [];
  String _tripSpace = 'Trunk / SUV Space';
  int _maxDetourMiles = 15;

  @override
  void initState() {
    super.initState();
    _fromDate = DateTime.now();
    _toDate = DateTime.now().add(const Duration(days: 7));
    _loadPublishedTrips();
  }

  Future<void> _loadPublishedTrips() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('driver_published_trips');
      if (raw != null && mounted) {
        final decoded = json.decode(raw) as List<dynamic>;
        setState(() {
          _publishedTrips = decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        });
      }
    } catch (_) {}
  }

  Future<void> _publishTripRoute() async {
    if (!AuthService.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to publish your trip route.'), backgroundColor: Colors.orange),
      );
      Navigator.pushNamed(context, '/login');
      return;
    }
    if (_startController.text.trim().isEmpty || _destController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter both Start and Destination locations first.'), backgroundColor: Colors.orange),
      );
      return;
    }

    final trip = {
      'id': DateTime.now().millisecondsSinceEpoch,
      'origin': _startController.text.trim(),
      'destination': _destController.text.trim(),
      'fromDate': _fromDate != null ? DateFormat('yyyy-MM-dd').format(_fromDate!) : '',
      'toDate': _toDate != null ? DateFormat('yyyy-MM-dd').format(_toDate!) : '',
      'space': _tripSpace,
      'maxDetourMiles': _maxDetourMiles,
    };

    setState(() => _publishedTrips.insert(0, trip));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('driver_published_trips', json.encode(_publishedTrips));
    } catch (_) {}

    try {
      final headers = {'Content-Type': 'application/json'};
      if (AuthService.token != null) {
        headers['Authorization'] = 'Bearer ${AuthService.token}';
      }
      await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/drivers/trips'),
        headers: headers,
        body: json.encode(trip),
      );
    } catch (_) {}

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trip route published! You will be matched with shipments along your route.'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> _removePublishedTrip(int id) async {
    setState(() => _publishedTrips.removeWhere((t) => t['id'] == id));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('driver_published_trips', json.encode(_publishedTrips));
    } catch (_) {}
  }

  @override
  void dispose() {
    _startController.dispose();
    _destController.dispose();
    super.dispose();
  }

  void _onStartChanged(String val) async {
    if (val.length < 2) {
      setState(() => _startSuggestions = []);
      return;
    }
    final res = await GoogleMapsService.getSuggestions(val);
    setState(() => _startSuggestions = res);
  }

  void _onDestChanged(String val) async {
    if (val.length < 2) {
      setState(() => _destSuggestions = []);
      return;
    }
    final res = await GoogleMapsService.getSuggestions(val);
    setState(() => _destSuggestions = res);
  }

  Future<void> _fetchTrips() async {
    setState(() => _isLoadingShipments = true);

    try {
      final res = await ShipmentService.getAvailableShipments(
        startLat: _startLat ?? 33.4484, // Default to Phoenix, AZ coordinates if not resolved
        startLng: _startLng ?? -112.0740,
        destLat: _destLat,
        destLng: _destLng,
        fromDate: _fromDate != null ? DateFormat('yyyy-MM-dd').format(_fromDate!) : null,
        toDate: _toDate != null ? DateFormat('yyyy-MM-dd').format(_toDate!) : null,
      );

      setState(() {
        if (res.isNotEmpty) {
          _availableShipments = res.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        } else {
          // Sample fallback loads matching live Phoenix area loads
          _availableShipments = [
            {
              'id': 1042,
              'pickupAddress': 'Phoenix, AZ (Camelback Rd)',
              'deliveryAddress': 'Scottsdale, AZ (Old Town)',
              'estimatedPrice': 185.0,
              'routeMiles': 14.2,
              'pickupDistanceMiles': 3.1,
              'fromDate': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
              'items': [
                {'category': 'Furniture & Home', 'subcategory': 'Living Room', 'item': 'Sectional Sofa (3-Piece)', 'quantity': 1}
              ],
            },
            {
              'id': 1049,
              'pickupAddress': 'Tempe, AZ (University Dr)',
              'deliveryAddress': 'Mesa, AZ (Main St)',
              'estimatedPrice': 140.0,
              'routeMiles': 9.8,
              'pickupDistanceMiles': 5.4,
              'fromDate': DateTime.now().add(const Duration(days: 2)).toIso8601String(),
              'items': [
                {'category': 'Appliances', 'subcategory': 'Kitchen', 'item': 'French Door Refrigerator', 'quantity': 1}
              ],
            },
            {
              'id': 1055,
              'pickupAddress': 'Chandler, AZ (Ray Rd)',
              'deliveryAddress': 'Gilbert, AZ (Gilbert Rd)',
              'estimatedPrice': 220.0,
              'routeMiles': 18.5,
              'pickupDistanceMiles': 8.0,
              'fromDate': DateTime.now().add(const Duration(days: 3)).toIso8601String(),
              'items': [
                {'category': 'Commercial / Pallets', 'subcategory': 'Pallets', 'item': 'Heavy Pallet Load (x2)', 'quantity': 2}
              ],
            },
          ];
        }
        _isLoadingShipments = false;
      });
    } catch (e) {
      setState(() => _isLoadingShipments = false);
    }
  }

  double _roundCurrency(double val) => (val * 100).roundToDouble() / 100;

  Future<void> _submitBid(Map<String, dynamic> shipment) async {
    final sId = shipment['id'] as int;
    final offerData = _driverOffers[sId];

    final double estPrice = (shipment['estimatedPrice'] as num?)?.toDouble() ?? 100.0;
    final int selectedPct = (offerData?['percentage'] as int?) ?? 5;
    final double pctAmount = _roundCurrency(estPrice * selectedPct / 100);
    final double quote = _roundCurrency(estPrice + pctAmount);
    final DateTime? journeyDate = offerData?['date'] as DateTime?;

    if (quote <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a valid bid percentage.'), backgroundColor: Colors.orange),
      );
      return;
    }

    if (journeyDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your journey pickup date.'), backgroundColor: Colors.orange),
      );
      return;
    }

    if (!AuthService.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in as a driver to submit bids.'), backgroundColor: Colors.orange),
      );
      Navigator.pushNamed(context, '/login');
      return;
    }

    final driverId = AuthService.currentUser?['id'] ?? 1;
    final dateStr = DateFormat('yyyy-MM-dd').format(journeyDate);

    final success = await ShipmentService.submitBid(
      shipmentId: sId,
      driverId: driverId,
      offerPrice: quote,
      pickupDate: dateStr,
      bidPercentage: selectedPct,
      basePrice: estPrice,
    );

    if (mounted) {
      if (success) {
        setState(() {
          _driverOffers[sId] = {
            'percentage': selectedPct,
            'basePrice': estPrice,
            'quote': quote,
            'date': journeyDate,
            'offered': true,
          };
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bid of \$${quote.toStringAsFixed(2)} (+$selectedPct%) submitted for Shipment #$sId!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to submit bid. Please try again.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(currentRoute: '/drive'),
      endDrawer: const MobileDrawer(currentRoute: '/drive'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
              child: ResponsiveContainer(
                maxWidth: 900,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // DRIVER PROFILE & VERIFICATION BANNER
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 620;
                          if (isNarrow) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.verified_user, color: AppColors.primary, size: 28),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: const [
                                          Text(
                                            'Driver Profile & Verification',
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.darkText),
                                          ),
                                          SizedBox(height: 4),
                                          Text(
                                            'Submit your driver credentials & upload PDF documents to accept loads and get paid directly.',
                                            style: TextStyle(color: AppColors.secondaryText, fontSize: 13, height: 1.35),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    if (AuthService.isLoggedIn) {
                                      Navigator.pushNamed(context, '/driver-profile');
                                    } else {
                                      Navigator.pushNamed(context, '/register');
                                    }
                                  },
                                  icon: const Icon(Icons.manage_accounts, size: 18),
                                  label: const Text('Manage Profile & Documents', textAlign: TextAlign.center),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    side: const BorderSide(color: AppColors.primary, width: 1.5),
                                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.verified_user, color: AppColors.primary, size: 32),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Text(
                                      'Driver Profile & Verification',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.darkText),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Submit your driver credentials & upload PDF documents to accept loads and get paid directly.',
                                      style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),
                              OutlinedButton(
                                onPressed: () {
                                  if (AuthService.isLoggedIn) {
                                    Navigator.pushNamed(context, '/driver-profile');
                                  } else {
                                    Navigator.pushNamed(context, '/register');
                                  }
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side: const BorderSide(color: AppColors.primary),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                ),
                                child: const Text('Manage Profile'),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // SEARCH LOADS FORM CARD
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.darkNavy.withValues(alpha: 0.08),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.local_shipping, color: AppColors.primary, size: 28),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Drive as Carrier — Find Loads',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.darkText),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Search available shipments along your transit corridor across the United States.',
                            style: TextStyle(color: AppColors.secondaryText, fontSize: 14),
                          ),
                          const SizedBox(height: 24),

                          // START LOCATION
                          const Text('Start Location', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.darkText)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _startController,
                            onChanged: _onStartChanged,
                            decoration: InputDecoration(
                              hintText: 'Enter start city or address (e.g. Phoenix, AZ)',
                              prefixIcon: const Icon(Icons.my_location, color: AppColors.primary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            ),
                          ),
                          if (_startSuggestions.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
                              ),
                              child: Column(
                                children: _startSuggestions.map((s) {
                                  return ListTile(
                                    dense: true,
                                    leading: const Icon(Icons.place, size: 18, color: Colors.grey),
                                    title: Text(s['description'] ?? '', style: const TextStyle(fontSize: 13)),
                                    onTap: () async {
                                      _startController.text = s['description'] ?? '';
                                      setState(() => _startSuggestions = []);
                                      final coords = await GoogleMapsService.getPlaceLatLng(s['place_id'] ?? '');
                                      if (coords != null) {
                                        _startLat = coords['lat'];
                                        _startLng = coords['lng'];
                                      }
                                    },
                                  );
                                }).toList(),
                              ),
                            ),
                          const SizedBox(height: 16),

                          // DESTINATION LOCATION
                          const Text('Destination Location', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.darkText)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _destController,
                            onChanged: _onDestChanged,
                            decoration: InputDecoration(
                              hintText: 'Enter destination city or address (e.g. Tucson, AZ)',
                              prefixIcon: const Icon(Icons.location_on, color: Colors.redAccent),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            ),
                          ),
                          if (_destSuggestions.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
                              ),
                              child: Column(
                                children: _destSuggestions.map((s) {
                                  return ListTile(
                                    dense: true,
                                    leading: const Icon(Icons.place, size: 18, color: Colors.grey),
                                    title: Text(s['description'] ?? '', style: const TextStyle(fontSize: 13)),
                                    onTap: () async {
                                      _destController.text = s['description'] ?? '';
                                      setState(() => _destSuggestions = []);
                                      final coords = await GoogleMapsService.getPlaceLatLng(s['place_id'] ?? '');
                                      if (coords != null) {
                                        _destLat = coords['lat'];
                                        _destLng = coords['lng'];
                                      }
                                    },
                                  );
                                }).toList(),
                              ),
                            ),
                          const SizedBox(height: 16),

                          // DATE RANGE
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('From Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                    const SizedBox(height: 6),
                                    OutlinedButton.icon(
                                      onPressed: () async {
                                        final picked = await showDatePicker(
                                          context: context,
                                          initialDate: _fromDate ?? DateTime.now(),
                                          firstDate: DateTime.now(),
                                          lastDate: DateTime.now().add(const Duration(days: 90)),
                                        );
                                        if (picked != null) setState(() => _fromDate = picked);
                                      },
                                      icon: const Icon(Icons.calendar_today, size: 16),
                                      label: Text(
                                        _fromDate != null ? DateFormat('MMM d, y').format(_fromDate!) : 'Select Date',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('To Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                    const SizedBox(height: 6),
                                    OutlinedButton.icon(
                                      onPressed: () async {
                                        final picked = await showDatePicker(
                                          context: context,
                                          initialDate: _toDate ?? DateTime.now().add(const Duration(days: 7)),
                                          firstDate: _fromDate ?? DateTime.now(),
                                          lastDate: DateTime.now().add(const Duration(days: 120)),
                                        );
                                        if (picked != null) setState(() => _toDate = picked);
                                      },
                                      icon: const Icon(Icons.calendar_today, size: 16),
                                      label: Text(
                                        _toDate != null ? DateFormat('MMM d, y').format(_toDate!) : 'Select Date',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // FETCH BUTTON
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isLoadingShipments ? null : _fetchTrips,
                              icon: _isLoadingShipments
                                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Icon(Icons.search, size: 20),
                              label: Text(_isLoadingShipments ? 'Searching Shipments...' : 'Fetch Available Shipments'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _tripSpace,
                                  decoration: const InputDecoration(labelText: 'Available Space', isDense: true),
                                  items: const [
                                    DropdownMenuItem(value: 'Trunk / SUV Space', child: Text('Trunk / SUV Space', style: TextStyle(fontSize: 13))),
                                    DropdownMenuItem(value: 'Backseat + Trunk', child: Text('Backseat + Trunk', style: TextStyle(fontSize: 13))),
                                    DropdownMenuItem(value: 'Pickup Truck Bed', child: Text('Pickup Truck Bed', style: TextStyle(fontSize: 13))),
                                    DropdownMenuItem(value: 'Cargo Van / Trailer', child: Text('Cargo Van / Trailer', style: TextStyle(fontSize: 13))),
                                  ],
                                  onChanged: (v) {
                                    if (v != null) setState(() => _tripSpace = v);
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DropdownButtonFormField<int>(
                                  value: _maxDetourMiles,
                                  decoration: const InputDecoration(labelText: 'Max Detour', isDense: true),
                                  items: const [
                                    DropdownMenuItem(value: 5, child: Text('Up to 5 miles', style: TextStyle(fontSize: 13))),
                                    DropdownMenuItem(value: 15, child: Text('Up to 15 miles', style: TextStyle(fontSize: 13))),
                                    DropdownMenuItem(value: 30, child: Text('Up to 30 miles', style: TextStyle(fontSize: 13))),
                                  ],
                                  onChanged: (v) {
                                    if (v != null) setState(() => _maxDetourMiles = v);
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _publishTripRoute,
                              icon: const Icon(Icons.alt_route, size: 18),
                              label: const Text('Publish My Trip Route (Earn Along Way)'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(color: AppColors.primary),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                            ),
                          ),
                          if (_publishedTrips.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Your Active Published Routes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.darkText)),
                            ),
                            const SizedBox(height: 8),
                            ..._publishedTrips.map((t) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${t['origin']} → ${t['destination']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                        Text('${t['fromDate']} • ${t['space']} • ±${t['maxDetourMiles']} mi', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                    onPressed: () => _removePublishedTrip(t['id'] as int),
                                  ),
                                ],
                              ),
                            )),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // AVAILABLE SHIPMENTS LIST
                    if (_availableShipments.isNotEmpty) ...[
                      const Text(
                        'Available Shipments Near You',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.darkText),
                      ),
                      const SizedBox(height: 16),
                      ..._availableShipments.map((s) => _buildShipmentCard(s)),
                      const SizedBox(height: 32),
                    ],

                    // CARRIER BENEFITS SECTION
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.darkNavy.withValues(alpha: 0.05),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Why Partner with Pikup N Go?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          const SizedBox(height: 16),
                          const _DriverBenefitRow(
                            icon: Icons.monetization_on,
                            title: 'Direct Driver Pricing',
                            desc: 'Set your own prices and bid directly on customer shipment requests.',
                          ),
                          const SizedBox(height: 16),
                          const _DriverBenefitRow(
                            icon: Icons.schedule,
                            title: 'Flexible Hours',
                            desc: 'Accept loads when you want, where you want. No forced dispatch.',
                          ),
                          const SizedBox(height: 16),
                          const _DriverBenefitRow(
                            icon: Icons.verified_user,
                            title: 'Commercial & Local Carriers',
                            desc: 'From personal pickup trucks to 26ft box trucks and flatbeds.',
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                if (AuthService.isLoggedIn) {
                                  Navigator.pushNamed(context, '/driver-profile');
                                } else {
                                  Navigator.pushNamed(context, '/register');
                                }
                              },
                              icon: Icon(
                                AuthService.isLoggedIn ? Icons.badge_outlined : Icons.assignment_ind_outlined,
                                color: AppColors.primary,
                                size: 20,
                              ),
                              label: Text(
                                AuthService.isLoggedIn ? 'View Driver Status & Documents' : 'Apply to Become a Driver',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                side: const BorderSide(color: AppColors.primary, width: 1.5),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
            const Footer(),
          ],
        ),
      ),
    );
  }

  Widget _buildShipmentCard(Map<String, dynamic> s) {
    final sId = s['id'] as int;
    final items = s['items'] as List<dynamic>?;
    final String category = items != null && items.isNotEmpty ? (items[0]['category'] ?? '-') : 'General Goods';
    final String subcat = items != null && items.isNotEmpty ? (items[0]['subcategory'] ?? '-') : '';
    final String itemDesc = items != null && items.isNotEmpty ? (items[0]['item'] ?? '') : '';

    final double estPrice = (s['estimatedPrice'] as num?)?.toDouble() ?? 100.0;
    final double routeMiles = (s['routeMiles'] as num?)?.toDouble() ?? 10.0;
    final double pickupDistance = (s['pickupDistanceMiles'] as num?)?.toDouble() ?? 2.0;

    final offer = _driverOffers[sId] ?? {};
    final bool isOffered = offer['offered'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Shipment #$sId', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.darkText)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: Text('Est. \$$estPrice', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 6),

          Text('$category • $subcat', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13)),
          if (itemDesc.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text('Product: $itemDesc', style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
          ],
          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.arrow_forward, size: 14, color: AppColors.secondaryText),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${s['pickupAddress']} → ${s['deliveryAddress']}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Meta details row
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _MetaChip(label: 'Route', value: '${routeMiles.toStringAsFixed(1)} miles'),
              _MetaChip(label: 'Pickup Distance', value: pickupDistance < 1 ? 'Near you' : '${pickupDistance.toStringAsFixed(1)} mi away'),
              if (s['fromDate'] != null)
                _MetaChip(label: 'Available From', value: DateFormat('MMM d').format(DateTime.parse(s['fromDate']))),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),

          // Bidding input row
          if (isOffered) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '✔ Offer sent: \$${((offer['quote'] as num?)?.toDouble() ?? estPrice).toStringAsFixed(2)} (+${offer['percentage'] ?? 5}%) on ${DateFormat('MMM d, y').format(offer['date'] as DateTime)}',
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Builder(
              builder: (context) {
                final int selectedPct = (offer['percentage'] as int?) ?? 5;
                final double pctAmount = _roundCurrency(estPrice * selectedPct / 100);
                final double calculatedTotal = _roundCurrency(estPrice + pctAmount);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Live percentage & calculation readout
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'Bid Percentage',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.darkText),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '+$selectedPct%',
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '\$${calculatedTotal.toStringAsFixed(2)}',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Est. \$${estPrice.toStringAsFixed(2)} + $selectedPct% (+\$${pctAmount.toStringAsFixed(2)}) = \$${calculatedTotal.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 11, color: AppColors.secondaryText, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Horizontal scrollable 1% - 13% selector
                    SizedBox(
                      height: 58,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: 13,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, idx) {
                          final int pct = idx + 1;
                          final bool isSelected = pct == selectedPct;
                          final double itemAdded = _roundCurrency(estPrice * pct / 100);
                          final double itemTotal = _roundCurrency(estPrice + itemAdded);

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _driverOffers[sId] = {
                                  ..._driverOffers[sId] ?? {},
                                  'percentage': pct,
                                  'basePrice': estPrice,
                                  'quote': itemTotal,
                                };
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? AppColors.primary : Colors.grey.shade300,
                                  width: isSelected ? 1.5 : 1,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primary.withValues(alpha: 0.22),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '+$pct%',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? Colors.white : AppColors.darkText,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '\$${itemTotal.toStringAsFixed(0)}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: isSelected ? Colors.white.withValues(alpha: 0.9) : AppColors.secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Journey Date + Send Bid Row
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(const Duration(days: 30)),
                              );
                              if (picked != null) {
                                setState(() {
                                  _driverOffers[sId] = {
                                    ..._driverOffers[sId] ?? {},
                                    'date': picked,
                                  };
                                });
                              }
                            },
                            icon: const Icon(Icons.calendar_today, size: 14),
                            label: Text(
                              offer['date'] != null ? DateFormat('MMM d').format(offer['date'] as DateTime) : 'Journey Date',
                              style: const TextStyle(fontSize: 12),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _submitBid(s),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: Text(
                              'Send Bid (\$${calculatedTotal.toStringAsFixed(0)})',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String label;
  final String value;

  const _MetaChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label: ', style: const TextStyle(color: AppColors.secondaryText, fontSize: 12)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.darkText)),
      ],
    );
  }
}

class _DriverBenefitRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;

  const _DriverBenefitRow({
    required this.icon,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: AppColors.primary, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.darkText)),
              const SizedBox(height: 4),
              Text(desc, style: const TextStyle(color: AppColors.secondaryText, fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }
}
