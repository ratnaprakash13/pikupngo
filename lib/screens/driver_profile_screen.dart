import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';
import '../services/api_config.dart';
import '../services/auth_service.dart';

class DriverProfileScreen extends StatefulWidget {
  const DriverProfileScreen({super.key});

  @override
  State<DriverProfileScreen> createState() => _DriverProfileScreenState();
}

class _DriverProfileScreenState extends State<DriverProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;
  String _submissionStatus = 'draft'; // 'draft', 'under_review', 'verified'
  String _driverTier = 'individual'; // 'individual' | 'commercial'

  // Personal Info Controllers
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController(text: 'AZ');
  final _zipCtrl = TextEditingController();
  final _emergencyNameCtrl = TextEditingController();
  final _emergencyPhoneCtrl = TextEditingController();

  // License Details
  final _licenseNumCtrl = TextEditingController();
  final _licenseStateCtrl = TextEditingController(text: 'AZ');
  final _licenseExpiryCtrl = TextEditingController();
  String _licenseClass = 'Class D (Standard)';
  int _yearsExp = 3;
  bool _cleanRecord = true;

  // Vehicle Details
  String _vehicleCategory = 'Box Truck (16ft)';
  final _vehicleMakeCtrl = TextEditingController(text: 'Ford');
  final _vehicleModelCtrl = TextEditingController(text: 'F-650 / Super Duty');
  final _vehicleYearCtrl = TextEditingController(text: '2022');
  final _vehiclePlateCtrl = TextEditingController();
  final _vehiclePlateStateCtrl = TextEditingController(text: 'AZ');
  final _vinCtrl = TextEditingController();
  final _maxPayloadCtrl = TextEditingController(text: '5000');

  // Equipment Map
  final Map<String, bool> _equipment = {
    'Liftgate': true,
    'Loading Ramp': true,
    'Ratchet Straps': true,
    'Moving Blankets': true,
    'Hand Truck / Dolly': true,
    'Pallet Jack': false,
  };

  // Insurance & Authority
  final _insuranceCompanyCtrl = TextEditingController();
  final _policyNumberCtrl = TextEditingController();
  final _insuranceExpiryCtrl = TextEditingController();
  String _coverageAmount = '\$100,000 Liability';
  final _usdotCtrl = TextEditingController();
  final _mcCtrl = TextEditingController();

  // Agreements
  bool _consentBackground = true;
  bool _agreedTerms = true;

  // Documents list
  List<Map<String, dynamic>> _documents = [
    {
      'id': 'doc-1',
      'name': 'Arizona_Drivers_License_FrontBack.pdf',
      'category': 'license',
      'label': "Driver's License (Front & Back)",
      'fileSize': '2.4 MB',
      'status': 'verified',
      'uploadDate': 'Oct 1, 2026',
    },
    {
      'id': 'doc-2',
      'name': 'Commercial_Auto_COI_Progressive.pdf',
      'category': 'insurance',
      'label': 'Commercial Auto Insurance / COI',
      'fileSize': '1.8 MB',
      'status': 'verified',
      'uploadDate': 'Oct 1, 2026',
    },
    {
      'id': 'doc-3',
      'name': 'AZ_Vehicle_Registration_Card.pdf',
      'category': 'registration',
      'label': 'Vehicle Registration Card',
      'fileSize': '1.1 MB',
      'status': 'under_review',
      'uploadDate': 'Oct 2, 2026',
    },
  ];

  final List<String> _vehicleOptions = [
    'Pickup Truck (Standard Bed)',
    'Pickup Truck (8ft Long Bed)',
    'Cargo / Sprinter Van',
    'Box Truck (16ft)',
    'Box Truck (24-26ft)',
    'Flatbed Truck',
    'Tow Truck / Wrecker',
    'Enclosed Utility Trailer',
  ];

  final List<String> _coverageOptions = [
    '\$50,000 Basic Cargo',
    '\$100,000 Liability',
    '\$250,000 Premium Commercial',
    '\$1,000,000 Freight All Kinds',
  ];

  int _currentTab = 0;

  void _switchTab(int index) {
    if (_currentTab == index) return;
    setState(() {
      _currentTab = index;
    });
    if (_tabController.index != index) {
      _tabController.animateTo(index);
    }
    // Scroll cleanly back to top of new tab content
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging && _currentTab != _tabController.index) {
        _switchTab(_tabController.index);
      }
    });
    _loadProfileData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _zipCtrl.dispose();
    _emergencyNameCtrl.dispose();
    _emergencyPhoneCtrl.dispose();
    _licenseNumCtrl.dispose();
    _licenseStateCtrl.dispose();
    _licenseExpiryCtrl.dispose();
    _vehicleMakeCtrl.dispose();
    _vehicleModelCtrl.dispose();
    _vehicleYearCtrl.dispose();
    _vehiclePlateCtrl.dispose();
    _vehiclePlateStateCtrl.dispose();
    _vinCtrl.dispose();
    _maxPayloadCtrl.dispose();
    _insuranceCompanyCtrl.dispose();
    _policyNumberCtrl.dispose();
    _insuranceExpiryCtrl.dispose();
    _usdotCtrl.dispose();
    _mcCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    final user = AuthService.currentUser;
    if (user != null) {
      _firstNameCtrl.text = user['firstName'] ?? '';
      _lastNameCtrl.text = user['lastName'] ?? '';
      _emailCtrl.text = user['email'] ?? '';
      _phoneCtrl.text = user['phoneNumber'] ?? user['phone'] ?? '';
    }

    try {
      final rawId = user?['id'];
      final int? userId = rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '');
      if (userId != null) {
        final headers = {'Content-Type': 'application/json'};
        if (AuthService.token != null) {
          headers['Authorization'] = 'Bearer ${AuthService.token}';
        }
        final resp = await http.get(Uri.parse('${ApiConfig.baseUrl}/api/Profile/$userId'), headers: headers);
        if (resp.statusCode == 200) {
          final apiData = json.decode(resp.body) as Map<String, dynamic>;
          if (mounted) {
            setState(() {
              if (apiData['phone'] != null) _phoneCtrl.text = apiData['phone'].toString();
              if (apiData['addressLine1'] != null) _addressCtrl.text = apiData['addressLine1'].toString();
              if (apiData['city'] != null) _cityCtrl.text = apiData['city'].toString();
              if (apiData['state'] != null) _stateCtrl.text = apiData['state'].toString();
              if (apiData['postalCode'] != null) _zipCtrl.text = apiData['postalCode'].toString();
              if (apiData['licenseNumber'] != null) _licenseNumCtrl.text = apiData['licenseNumber'].toString();
              if (apiData['licenseState'] != null) _licenseStateCtrl.text = apiData['licenseState'].toString();
              if (apiData['licenseExpiry'] != null) _licenseExpiryCtrl.text = apiData['licenseExpiry'].toString();
            });
          }
        }
      }
    } catch (_) {}

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedData = prefs.getString('driver_profile_data');
      if (savedData != null) {
        final data = json.decode(savedData) as Map<String, dynamic>;
        setState(() {
          _submissionStatus = data['submissionStatus'] ?? 'draft';
          if (data['driverTier'] != null) _driverTier = data['driverTier'];
          if (data['firstName'] != null) _firstNameCtrl.text = data['firstName'];
          if (data['lastName'] != null) _lastNameCtrl.text = data['lastName'];
          if (data['email'] != null) _emailCtrl.text = data['email'];
          if (data['phone'] != null) _phoneCtrl.text = data['phone'];
          if (data['address'] != null) _addressCtrl.text = data['address'];
          if (data['city'] != null) _cityCtrl.text = data['city'];
          if (data['state'] != null) _stateCtrl.text = data['state'];
          if (data['zip'] != null) _zipCtrl.text = data['zip'];
          if (data['licenseNumber'] != null) _licenseNumCtrl.text = data['licenseNumber'];
          if (data['licenseState'] != null) _licenseStateCtrl.text = data['licenseState'];
          if (data['licenseExpiry'] != null) _licenseExpiryCtrl.text = data['licenseExpiry'];
          if (data['vehicleCategory'] != null) _vehicleCategory = data['vehicleCategory'];
          if (data['vehicleMake'] != null) _vehicleMakeCtrl.text = data['vehicleMake'];
          if (data['vehicleModel'] != null) _vehicleModelCtrl.text = data['vehicleModel'];
          if (data['vehiclePlate'] != null) _vehiclePlateCtrl.text = data['vehiclePlate'];
          if (data['insuranceCompany'] != null) _insuranceCompanyCtrl.text = data['insuranceCompany'];
          if (data['policyNumber'] != null) _policyNumberCtrl.text = data['policyNumber'];
          if (data['usdot'] != null) _usdotCtrl.text = data['usdot'];
          if (data['mc'] != null) _mcCtrl.text = data['mc'];
        });
      }
    } catch (_) {}
  }

  Future<void> _saveProfile({bool isSubmitting = false}) async {
    setState(() => _isLoading = true);

    final newStatus = isSubmitting ? 'under_review' : _submissionStatus;

    final profileMap = {
      'userId': AuthService.currentUser?['id'] ?? 1,
      'submissionStatus': newStatus,
      'driverTier': _driverTier,
      'firstName': _firstNameCtrl.text,
      'lastName': _lastNameCtrl.text,
      'email': _emailCtrl.text,
      'phone': _phoneCtrl.text,
      'address': _addressCtrl.text,
      'city': _cityCtrl.text,
      'state': _stateCtrl.text,
      'zip': _zipCtrl.text,
      'licenseNumber': _licenseNumCtrl.text,
      'licenseState': _licenseStateCtrl.text,
      'licenseExpiry': _licenseExpiryCtrl.text,
      'licenseClass': _licenseClass,
      'yearsExperience': _yearsExp,
      'cleanRecord': _cleanRecord,
      'vehicleCategory': _vehicleCategory,
      'vehicleMake': _vehicleMakeCtrl.text,
      'vehicleModel': _vehicleModelCtrl.text,
      'vehicleYear': _vehicleYearCtrl.text,
      'vehiclePlate': _vehiclePlateCtrl.text,
      'vin': _vinCtrl.text,
      'maxPayload': _maxPayloadCtrl.text,
      'equipment': _equipment,
      'insuranceCompany': _insuranceCompanyCtrl.text,
      'policyNumber': _policyNumberCtrl.text,
      'insuranceExpiry': _insuranceExpiryCtrl.text,
      'coverageAmount': _coverageAmount,
      'usdot': _usdotCtrl.text,
      'mc': _mcCtrl.text,
      'consentBackground': _consentBackground,
      'agreedTerms': _agreedTerms,
    };

    // Save locally
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('driver_profile_data', json.encode(profileMap));

    // Post to API if token exists (matches Angular DriverProfileService)
    try {
      final headers = {'Content-Type': 'application/json'};
      if (AuthService.token != null) {
        headers['Authorization'] = 'Bearer ${AuthService.token}';
      }
      final apiPayload = {
        'userId': AuthService.currentUser?['id'] ?? 1,
        'phone': _phoneCtrl.text,
        'addressLine1': _addressCtrl.text,
        'addressLine2': '',
        'city': _cityCtrl.text,
        'state': _stateCtrl.text,
        'postalCode': _zipCtrl.text,
        'country': 'US',
        'licenseNumber': _licenseNumCtrl.text,
        'licenseState': _licenseStateCtrl.text,
        'licenseExpiry': _licenseExpiryCtrl.text,
      };
      final updateUrl = Uri.parse('${ApiConfig.baseUrl}/api/Profile/update');
      final updateResp = await http.post(updateUrl, headers: headers, body: json.encode(apiPayload));
      if (updateResp.statusCode != 200 && updateResp.statusCode != 204) {
        final addUrl = Uri.parse('${ApiConfig.baseUrl}/api/Profile/add');
        await http.post(addUrl, headers: headers, body: json.encode(apiPayload));
      }
    } catch (_) {}

    setState(() {
      _isLoading = false;
      _submissionStatus = newStatus;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isSubmitting
              ? 'Driver profile submitted for verification! Our team will review within 24 hours.'
              : 'Driver profile saved as draft.'),
          backgroundColor: isSubmitting ? Colors.green : AppColors.primary,
        ),
      );
    }
  }

  int get _completionPercentage {
    int score = 20; // Base
    if (_firstNameCtrl.text.isNotEmpty && _lastNameCtrl.text.isNotEmpty) score += 15;
    if (_licenseNumCtrl.text.isNotEmpty) score += 20;
    if (_vehiclePlateCtrl.text.isNotEmpty || _vehicleMakeCtrl.text.isNotEmpty) score += 20;
    if (_driverTier == 'individual' || _insuranceCompanyCtrl.text.isNotEmpty || _policyNumberCtrl.text.isNotEmpty) score += 15;
    if (_documents.isNotEmpty) score += 10;
    return score.clamp(0, 100);
  }

  void _addMockDocument(String category, String label) {
    setState(() {
      _documents.add({
        'id': 'doc-${DateTime.now().millisecondsSinceEpoch}',
        'name': '${category}_doc_${DateTime.now().millisecond}.pdf',
        'category': category,
        'label': label,
        'fileSize': '1.5 MB',
        'status': 'under_review',
        'uploadDate': 'Oct 3, 2026',
      });
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Uploaded $label successfully!'), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Scaffold(
      appBar: const Navbar(currentRoute: '/driver-profile'),
      endDrawer: const MobileDrawer(currentRoute: '/driver-profile'),
      body: SafeArea(
        bottom: true,
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  vertical: isMobile ? 16 : 28,
                  horizontal: isMobile ? 12 : 20,
                ),
                child: ResponsiveContainer(
                  maxWidth: 960,
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // TOP HEADER & STATUS
                      _buildTopHeader(),
                      const SizedBox(height: 20),

                      // TAB BAR
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkNavy.withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TabBar(
                          controller: _tabController,
                          onTap: _switchTab,
                          labelColor: AppColors.primary,
                          unselectedLabelColor: AppColors.secondaryText,
                          indicatorColor: AppColors.primary,
                          indicatorWeight: 3,
                          isScrollable: true,
                          tabAlignment: TabAlignment.start,
                          tabs: const [
                            Tab(icon: Icon(Icons.edit_note, size: 20), text: '1. Self-Submission Form'),
                            Tab(icon: Icon(Icons.file_present, size: 20), text: '2. Upload PDF / Docs'),
                            Tab(icon: Icon(Icons.verified_user, size: 20), text: '3. Review & Submit'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // TAB CONTENT (UNCONSTRAINED SMOOTH NATURAL SCROLL)
                      _currentTab == 0
                          ? _buildFormTab()
                          : _currentTab == 1
                              ? _buildUploadTab()
                              : _buildReviewTab(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 60),
              const Footer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    final isMobile = Responsive.isMobile(context);
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Responsive(
        mobile: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusBadge(),
            const SizedBox(height: 10),
            Text(
              'Driver Profile & Credential Submission',
              style: TextStyle(fontSize: isMobile ? 18 : 22, fontWeight: FontWeight.bold, color: AppColors.darkText),
            ),
            const SizedBox(height: 4),
            Text(
              'Submit your driver credentials, vehicle details, and PDF documents for verification across the United States.',
              style: TextStyle(color: AppColors.secondaryText, fontSize: isMobile ? 12 : 13),
            ),
            const SizedBox(height: 16),
            _buildProgressBar(),
          ],
        ),
        desktop: Row(
          children: [
            Expanded(
              flex: 7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusBadge(),
                  const SizedBox(height: 8),
                  const Text(
                    'Driver Profile & Credential Submission',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.darkText),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Submit your driver credentials, vehicle details, and PDF documents for verification across the United States.',
                    style: TextStyle(color: AppColors.secondaryText, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              flex: 4,
              child: _buildProgressBar(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    String label = 'Draft Application';
    Color color = Colors.orange;
    IconData icon = Icons.edit;

    if (_submissionStatus == 'under_review') {
      label = 'Under Review';
      color = AppColors.primary;
      icon = Icons.hourglass_top;
    } else if (_submissionStatus == 'verified') {
      label = 'Verified Carrier';
      color = Colors.green;
      icon = Icons.verified;
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.local_shipping, size: 14, color: AppColors.primary),
              SizedBox(width: 4),
              Text('DRIVER PORTAL', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 11)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              SizedBox(width: 4),
              Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Profile Completion', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.darkText)),
              Text('$_completionPercentage%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: _completionPercentage / 100,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StatusDot(label: 'License', done: _licenseNumCtrl.text.isNotEmpty),
              _StatusDot(label: 'Insurance', done: _insuranceCompanyCtrl.text.isNotEmpty),
              _StatusDot(label: 'Vehicle', done: _vehiclePlateCtrl.text.isNotEmpty),
            ],
          ),
        ],
      ),
    );
  }

  // ================= TAB 1: FORM =================
  Widget _buildFormTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildCard(
          title: 'Driver Tier & Earning Mode',
          icon: Icons.directions_car,
          children: [
            const Text(
              'Choose how you want to earn on Pikup N Go:',
              style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _driverTier = 'individual'),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _driverTier == 'individual' ? AppColors.primaryLight : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _driverTier == 'individual' ? AppColors.primary : Colors.grey.shade300,
                          width: _driverTier == 'individual' ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Individual / Ride-Along', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.darkText)),
                          SizedBox(height: 4),
                          Text('Personal car, SUV, or pickup. Earn while already driving somewhere.', style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _driverTier = 'commercial'),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _driverTier == 'commercial' ? AppColors.primaryLight : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _driverTier == 'commercial' ? AppColors.primary : Colors.grey.shade300,
                          width: _driverTier == 'commercial' ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Commercial / Hotshot', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.darkText)),
                          SizedBox(height: 4),
                          Text('Box trucks, trailers, CDL, USDOT/MC & commercial COI.', style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        _buildCard(
          title: 'Personal & Contact Information',
          icon: Icons.person,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 500;
                if (isNarrow) {
                  return Column(
                    children: [
                      _buildInput('First Name *', _firstNameCtrl),
                      const SizedBox(height: 12),
                      _buildInput('Last Name *', _lastNameCtrl),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: _buildInput('First Name *', _firstNameCtrl)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildInput('Last Name *', _lastNameCtrl)),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 500;
                if (isNarrow) {
                  return Column(
                    children: [
                      _buildInput('Email Address *', _emailCtrl, keyboard: TextInputType.emailAddress),
                      const SizedBox(height: 12),
                      _buildInput('Phone Number *', _phoneCtrl, keyboard: TextInputType.phone),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: _buildInput('Email Address *', _emailCtrl, keyboard: TextInputType.emailAddress)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildInput('Phone Number *', _phoneCtrl, keyboard: TextInputType.phone)),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            _buildInput('Street Address', _addressCtrl),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(flex: 3, child: _buildInput('City', _cityCtrl)),
                const SizedBox(width: 8),
                Expanded(flex: 2, child: _buildInput('State', _stateCtrl)),
                const SizedBox(width: 8),
                Expanded(flex: 2, child: _buildInput('Zip Code', _zipCtrl, keyboard: TextInputType.number)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        _buildCard(
          title: "Driver's License Details",
          icon: Icons.badge,
          children: [
            Row(
              children: [
                Expanded(child: _buildInput("Driver's License # *", _licenseNumCtrl)),
                const SizedBox(width: 12),
                Expanded(child: _buildInput('Issuing State *', _licenseStateCtrl)),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 620;
                final dropdown = _buildDropdown('License Class', _licenseClass, [
                  'Class A (CDL Commercial)',
                  'Class B (CDL Commercial)',
                  'Class C (Commercial)',
                  'Class D (Standard)',
                ], (v) => setState(() => _licenseClass = v!));
                final expiry = _buildInput('Expiration Date (MM/YY)', _licenseExpiryCtrl);

                if (isNarrow) {
                  return Column(
                    children: [
                      dropdown,
                      const SizedBox(height: 12),
                      expiry,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(flex: 3, child: dropdown),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: expiry),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Clean Driving Record (No violations in 3 yrs)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              value: _cleanRecord,
              activeThumbColor: AppColors.primary,
              onChanged: (val) => setState(() => _cleanRecord = val),
            ),
          ],
        ),
        const SizedBox(height: 16),

        _buildCard(
          title: 'Vehicle & Transport Equipment',
          icon: Icons.local_shipping,
          children: [
            _buildDropdown('Vehicle Category *', _vehicleCategory, _vehicleOptions, (v) => setState(() => _vehicleCategory = v!)),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 620;
                final make = _buildInput('Make (e.g. Ford, Chevy)', _vehicleMakeCtrl);
                final model = _buildInput('Model (e.g. F-250, Transit)', _vehicleModelCtrl);
                final year = _buildInput('Year', _vehicleYearCtrl, keyboard: TextInputType.number);
                final plate = _buildInput('License Plate #', _vehiclePlateCtrl);
                final payload = _buildInput('Max Payload (lbs)', _maxPayloadCtrl, keyboard: TextInputType.number);

                if (isNarrow) {
                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: make),
                          const SizedBox(width: 12),
                          Expanded(child: model),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(flex: 2, child: year),
                          const SizedBox(width: 12),
                          Expanded(flex: 3, child: plate),
                        ],
                      ),
                      const SizedBox(height: 12),
                      payload,
                    ],
                  );
                }
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: make),
                        const SizedBox(width: 12),
                        Expanded(child: model),
                        const SizedBox(width: 12),
                        Expanded(child: year),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: plate),
                        const SizedBox(width: 12),
                        Expanded(child: payload),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            const Text('Cargo Equipment Available:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.darkText)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: _equipment.keys.map((key) {
                final active = _equipment[key] == true;
                return FilterChip(
                  label: Text(key),
                  selected: active,
                  selectedColor: AppColors.primaryLight,
                  checkmarkColor: AppColors.primary,
                  labelStyle: TextStyle(color: active ? AppColors.primary : AppColors.darkText, fontWeight: FontWeight.w600, fontSize: 12),
                  onSelected: (val) => setState(() => _equipment[key] = val),
                );
              }).toList(),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (_driverTier == 'commercial') ...[
          _buildCard(
            title: 'Commercial Insurance & Authority',
            icon: Icons.shield,
            children: [
              Row(
                children: [
                  Expanded(child: _buildInput('Insurance Carrier (e.g. Progressive)', _insuranceCompanyCtrl)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildInput('Policy Number', _policyNumberCtrl)),
                ],
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 600;
                final coverage = _buildDropdown('Cargo Coverage Amount', _coverageAmount, _coverageOptions, (v) => setState(() => _coverageAmount = v!));
                final usdot = _buildInput('USDOT Number (Optional)', _usdotCtrl);
                final mc = _buildInput('MC Number (Optional)', _mcCtrl);

                if (isNarrow) {
                  return Column(
                    children: [
                      coverage,
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: usdot),
                          const SizedBox(width: 12),
                          Expanded(child: mc),
                        ],
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(flex: 3, child: coverage),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: usdot),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: mc),
                  ],
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        ],
        const SizedBox(height: 8),

        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 600;
            final saveBtn = OutlinedButton.icon(
              onPressed: _isLoading ? null : () => _saveProfile(isSubmitting: false),
              icon: const Icon(Icons.save, size: 18),
              label: Text(_isLoading ? 'Saving...' : 'Save Profile Draft'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            );

            final nextBtn = ElevatedButton.icon(
              onPressed: () => _switchTab(1),
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('Next: Upload PDF / Docs'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            );

            if (isNarrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  nextBtn,
                  const SizedBox(height: 12),
                  saveBtn,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: saveBtn),
                const SizedBox(width: 16),
                Expanded(child: nextBtn),
              ],
            );
          },
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  // ================= TAB 2: UPLOADS =================
  Widget _buildUploadTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.22)),
          ),
          child: Row(
            children: const [
              Icon(Icons.cloud_upload, color: AppColors.primary, size: 32),
              SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Upload your credential documents in PDF or high-resolution PNG/JPG format. Our verification team reviews all files for safety standards.',
                  style: TextStyle(fontSize: 13, color: AppColors.darkText),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Upload action buttons
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            _uploadButton("Driver's License", Icons.person_pin, () => _addMockDocument('license', "Driver's License (Front & Back)")),
            _uploadButton('Insurance COI', Icons.shield, () => _addMockDocument('insurance', 'Commercial Auto Insurance / COI')),
            _uploadButton('Vehicle Registration', Icons.directions_car, () => _addMockDocument('registration', 'Vehicle Registration Card')),
            _uploadButton('DOT Medical / W-9', Icons.health_and_safety, () => _addMockDocument('medical', 'DOT Medical Card / W-9')),
          ],
        ),
        const SizedBox(height: 24),

        const Text('Uploaded Documents:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.darkText)),
        const SizedBox(height: 12),

        if (_documents.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            alignment: Alignment.center,
            child: const Text('No documents uploaded yet. Tap one of the categories above.', style: TextStyle(color: AppColors.secondaryText)),
          )
        else
          ..._documents.map((doc) => _buildDocTile(doc)),
        const SizedBox(height: 24),

        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 600;
            final backBtn = OutlinedButton.icon(
              onPressed: () => _switchTab(0),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Back to Form'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.secondaryText,
                side: BorderSide(color: Colors.grey.shade400),
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            );

            final nextBtn = ElevatedButton.icon(
              onPressed: () => _switchTab(2),
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('Next: Review & Submit'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            );

            if (isNarrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  nextBtn,
                  const SizedBox(height: 12),
                  backBtn,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: backBtn),
                const SizedBox(width: 16),
                Expanded(child: nextBtn),
              ],
            );
          },
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _uploadButton(String label, IconData icon, VoidCallback onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16, color: AppColors.primary),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildDocTile(Map<String, dynamic> doc) {
    final isVerified = doc['status'] == 'verified';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.picture_as_pdf, color: Colors.red, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doc['label'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.darkText)),
                const SizedBox(height: 2),
                Text(
                  '${doc['name']} • ${doc['fileSize']} • ${doc['uploadDate']}',
                  style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: (isVerified ? Colors.green : AppColors.primary).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              isVerified ? 'Verified' : 'Under Review',
              style: TextStyle(
                color: isVerified ? Colors.green : AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= TAB 3: REVIEW & SUBMIT =================
  Widget _buildReviewTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Application Review Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkText)),
              const SizedBox(height: 16),
              _reviewItem('Carrier Name', '${_firstNameCtrl.text} ${_lastNameCtrl.text}'),
              _reviewItem('Contact Email', _emailCtrl.text),
              _reviewItem('Phone Number', _phoneCtrl.text),
              _reviewItem('Driver License #', _licenseNumCtrl.text.isNotEmpty ? '${_licenseNumCtrl.text} (${_licenseStateCtrl.text})' : 'Not Provided'),
              _reviewItem('Vehicle Category', _vehicleCategory),
              _reviewItem('Vehicle Plate', _vehiclePlateCtrl.text.isNotEmpty ? _vehiclePlateCtrl.text : 'Pending'),
              _reviewItem('Insurance Carrier', _insuranceCompanyCtrl.text.isNotEmpty ? _insuranceCompanyCtrl.text : 'Pending'),
              _reviewItem('Uploaded Documents', '${_documents.length} Files Attached'),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Checkboxes
        CheckboxListTile(
          value: _consentBackground,
          onChanged: (v) => setState(() => _consentBackground = v ?? false),
          title: const Text('I authorize Pikup N Go to verify my motor vehicle record and commercial credentials.', style: TextStyle(fontSize: 13)),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        CheckboxListTile(
          value: _agreedTerms,
          onChanged: (v) => setState(() => _agreedTerms = v ?? false),
          title: const Text('I agree to the Pikup N Go Carrier Independent Contractor Terms of Service.', style: TextStyle(fontSize: 13)),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 24),

        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 600;
            final backBtn = OutlinedButton.icon(
              onPressed: () => _switchTab(1),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Back to Uploads'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.secondaryText,
                side: BorderSide(color: Colors.grey.shade400),
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            );

            final submitBtn = ElevatedButton.icon(
              onPressed: (_isLoading || !_consentBackground || !_agreedTerms)
                  ? null
                  : () => _saveProfile(isSubmitting: true),
              icon: const Icon(Icons.send, size: 18),
              label: Text(_isLoading ? 'Submitting Application...' : 'Submit Application for Full Verification'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            );

            if (isNarrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  submitBtn,
                  const SizedBox(height: 12),
                  backBtn,
                ],
              );
            }
            return Row(
              children: [
                Expanded(flex: 2, child: backBtn),
                const SizedBox(width: 16),
                Expanded(flex: 3, child: submitBtn),
              ],
            );
          },
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _reviewItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.darkText)),
        ],
      ),
    );
  }

  Widget _buildCard({required String title, required IconData icon, required List<Widget> children}) {
    final isMobile = Responsive.isMobile(context);
    return Container(
      padding: EdgeInsets.all(isMobile ? 14 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: isMobile ? 15 : 16, fontWeight: FontWeight.bold, color: AppColors.darkText),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInput(String label, TextEditingController ctrl, {TextInputType keyboard = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.darkText)),
        const SizedBox(height: 4),
        TextField(
          controller: ctrl,
          keyboardType: keyboard,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(String label, String currentVal, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.darkText)),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          initialValue: items.contains(currentVal) ? currentVal : items.first,
          isDense: true,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          items: items.map((i) => DropdownMenuItem(value: i, child: Text(i, style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis))).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _StatusDot extends StatelessWidget {
  final String label;
  final bool done;

  const _StatusDot({required this.label, required this.done});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(done ? Icons.check_circle : Icons.radio_button_unchecked, size: 14, color: done ? Colors.green : Colors.grey),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: done ? Colors.green : Colors.grey, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
