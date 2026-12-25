import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';
import '../services/auth_service.dart';
import '../services/shipment_service.dart';
import '../widgets/bid_payment_sheet.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // Role view toggle: 'shipper' | 'driver'
  String _activeRole = 'shipper';
  bool _hasDriverRole = false;
  bool _hasShipperRole = false;

  // Active sub-filters
  String _activeDriverFilter = 'accepted'; // 'accepted' | 'active' | 'rejected'

  // Expanded items
  int? _expandedShipmentId;

  // Loaded bids per shipment (for shipper view)
  final Map<int, List<dynamic>> _shipmentBids = {};
  final Map<int, bool> _loadingBids = {};

  // Counter offer state
  int? _counterBidId;
  final TextEditingController _counterController = TextEditingController();
  bool _submittingCounter = false;

  // Cache/Reload
  bool _loading = false;
  List<dynamic> _shipments = [];
  List<dynamic> _driverBids = [];

  @override
  void initState() {
    super.initState();
    _resolveRoles();
    _loadData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Support route arguments for auto-expansion from notification redirect
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args['shipmentId'] != null) {
      final shipmentId = int.tryParse(args['shipmentId'].toString());
      if (shipmentId != null) {
        setState(() {
          _expandedShipmentId = shipmentId;
          // If we have driver role, check if we should auto-toggle views
          // For now, let's keep role as shipper or driver depending on user default,
          // and load details.
        });
      }
    }
  }

  @override
  void dispose() {
    _counterController.dispose();
    super.dispose();
  }

  void _resolveRoles() {
    if (AuthService.isLoggedIn && AuthService.currentUser != null) {
      final user = AuthService.currentUser!;
      _hasDriverRole = user['isDriver'] == true;
      _hasShipperRole = user['isShipper'] == true;

      if (_hasDriverRole && !_hasShipperRole) {
        _activeRole = 'driver';
      } else {
        _activeRole = 'shipper';
      }
    }
  }

  Future<void> _loadData() async {
    if (!AuthService.isLoggedIn) return;
    setState(() {
      _loading = true;
    });

    try {
      final rawId = AuthService.currentUser?['id'] ?? AuthService.currentUser?['userId'];
      final int userId = rawId != null ? (int.tryParse(rawId.toString()) ?? 1) : 1;

      if (_activeRole == 'shipper') {
        final res = await ShipmentService.getShipmentHistory(userId, role: 'shipper');
        if (mounted) {
          setState(() {
            _shipments = res;
            _loading = false;
          });
        }
        // If we had an auto-expanded shipment from notification, load its bids
        if (_expandedShipmentId != null) {
          _loadBidsForShipment(_expandedShipmentId!);
        }
      } else {
        final res = await ShipmentService.getDriverBids(userId);
        if (mounted) {
          setState(() {
            _driverBids = res;
            _loading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<void> _loadBidsForShipment(int shipmentId) async {
    setState(() {
      _loadingBids[shipmentId] = true;
    });

    final bids = await ShipmentService.getBidsForShipment(shipmentId);

    if (mounted) {
      setState(() {
        _shipmentBids[shipmentId] = bids;
        _loadingBids[shipmentId] = false;
      });
    }
  }

  // Shipper Action: Accept Bid (Pay-on-Acceptance) or Driver Counter Accept
  Future<void> _acceptBid(int bidId, int shipmentId, {double? offerPrice}) async {
    Future<void> finalize() async {
      final success = await ShipmentService.acceptBid(bidId);
      if (!mounted) return;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_activeRole == 'driver' ? 'Counter-offer accepted!' : 'Payment confirmed & driver bid accepted!'),
            backgroundColor: Colors.green,
          ),
        );
        _loadData();
        _loadBidsForShipment(shipmentId);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to accept bid.'), backgroundColor: Colors.red),
        );
      }
    }

    if (_activeRole == 'shipper' && offerPrice != null && offerPrice > 0) {
      await showBidAcceptPaymentSheet(
        context: context,
        offerPrice: offerPrice,
        shipmentId: shipmentId,
        onPaymentSuccess: finalize,
      );
      return;
    }

    await finalize();
  }

  // Shipper Action: Reject Bid
  Future<void> _rejectBid(int bidId, int shipmentId) async {
    final success = await ShipmentService.rejectBid(bidId);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bid rejected successfully.'), backgroundColor: Colors.orange),
      );
      _loadBidsForShipment(shipmentId);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to reject bid.'), backgroundColor: Colors.red),
      );
    }
  }

  // Shipper Action: Submit Counter Offer
  Future<void> _submitCounterOffer(int bidId, int shipmentId) async {
    final price = double.tryParse(_counterController.text.trim());
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid price.')),
      );
      return;
    }

    setState(() {
      _submittingCounter = true;
    });

    final success = await ShipmentService.counterBid(bidId, price);

    setState(() {
      _submittingCounter = false;
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Counter offer sent!'), backgroundColor: Colors.green),
      );
      _counterController.clear();
      setState(() {
        _counterBidId = null;
      });
      _loadBidsForShipment(shipmentId);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to send counter offer.'), backgroundColor: Colors.red),
      );
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final DateTime dt = DateTime.parse(dateStr).toLocal();
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return dateStr;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'Pending': return 'Waiting for Bids';
      case 'Accepted': return 'Accepted';
      case 'PaymentPending': return 'Payment Pending';
      case 'Confirmed': return 'Confirmed';
      case 'Completed': return 'Delivered';
      case 'Cancelled': return 'Cancelled';
      default: return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending': return const Color(0xFFFFC107);
      case 'Accepted': return AppColors.primary;
      case 'PaymentPending': return AppColors.primary;
      case 'Confirmed': return Colors.green;
      case 'Completed': return Colors.grey;
      case 'Cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(currentRoute: '/history'),
      endDrawer: const MobileDrawer(currentRoute: '/history'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: ResponsiveContainer(
                maxWidth: 750,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row with Title and Role Toggle Segment
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'My Shipments',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkText,
                          ),
                        ),
                        if (_hasDriverRole && _hasShipperRole)
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.all(2),
                            child: Row(
                              children: [
                                _buildRoleToggleButton('shipper', 'Customer'),
                                _buildRoleToggleButton('driver', 'Driver'),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    if (!AuthService.isLoggedIn)
                      _buildLoggedOutCard()
                    else ...[
                      if (_activeRole == 'driver') ...[
                        // Driver segment tabs
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              _buildDriverSegment('accepted', 'Accepted'),
                              _buildDriverSegment('active', 'Active Bids'),
                              _buildDriverSegment('rejected', 'Rejected'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      _loading
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 40),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : _activeRole == 'shipper'
                              ? _buildShipperView()
                              : _buildDriverView(),
                    ]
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

  Widget _buildRoleToggleButton(String role, String label) {
    final isActive = _activeRole == role;
    return GestureDetector(
      onTap: () {
        if (!isActive) {
          setState(() {
            _activeRole = role;
            _expandedShipmentId = null;
          });
          _loadData();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            color: isActive ? AppColors.primary : AppColors.secondaryText,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildDriverSegment(String filter, String label) {
    final isActive = _activeDriverFilter == filter;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _activeDriverFilter = filter;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: isActive ? AppColors.primary : AppColors.secondaryText,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  // ==================== SHIPPER VIEW LAYOUT ====================
  Widget _buildShipperView() {
    final List<dynamic> normalized = _shipments.map((s) {
      final Map<String, dynamic> mapped = Map<String, dynamic>.from(s as Map);
      mapped['items'] = mapped['items'] ?? mapped['Items'] ?? [];
      return mapped;
    }).toList();

    final pending = normalized.where((s) =>
      (s['status'] ?? '').toString().toLowerCase() == 'pending'
    ).toList();

    final history = normalized.where((s) =>
      (s['status'] ?? '').toString().toLowerCase() != 'pending'
    ).toList();

    if (normalized.isEmpty) {
      return _buildEmptyStateCard('No shipments placed yet. Create one today!');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (pending.isNotEmpty) ...[
          const Text(
            'Pending Shipments',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFFC107)),
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: pending.length,
            itemBuilder: (context, index) {
              return _buildShipperShipmentCard(pending[index]);
            },
          ),
          const SizedBox(height: 28),
        ],
        const Text(
          'Past Shipments',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.secondaryText),
        ),
        const SizedBox(height: 12),
        if (history.isEmpty)
          const Text('No shipment history.', style: TextStyle(color: AppColors.secondaryText, fontStyle: FontStyle.italic))
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: history.length,
            itemBuilder: (context, index) {
              return _buildShipperShipmentCard(history[index]);
            },
          ),
      ],
    );
  }

  Widget _buildShipperShipmentCard(Map<String, dynamic> s) {
    final items = s['items'] as List<dynamic>? ?? [];
    String category = '-';
    if (items.isNotEmpty) {
      category = items[0]['category'] ?? items[0]['Category'] ?? '-';
    }

    final pickup = s['pickupAddress'] ?? s['PickupAddress'] ?? '-';
    final delivery = s['deliveryAddress'] ?? s['DeliveryAddress'] ?? '-';
    final fromDate = _formatDate(s['fromDate'] ?? s['FromDate']);
    final toDate = _formatDate(s['toDate'] ?? s['ToDate']);
    final status = s['status'] ?? s['Status'] ?? 'Pending';
    final shipmentId = s['id'] ?? s['shipmentId'];

    final isExpanded = _expandedShipmentId == shipmentId;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            title: Text(
              '$category (Shipment #$shipmentId)',
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.darkText),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('$pickup → $delivery', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                const SizedBox(height: 4),
                Text('Proposed: $fromDate to $toDate', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getStatusLabel(status),
                    style: TextStyle(color: _getStatusColor(status), fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
                const SizedBox(height: 4),
                const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
              ],
            ),
            onTap: () {
              Navigator.pushNamed(
                context,
                '/shipment-detail',
                arguments: {
                  'shipment': s,
                  'role': _activeRole,
                },
              ).then((_) => _loadData());
            },
          ),
          if (status.toLowerCase() == 'pending')
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _expandedShipmentId = isExpanded ? null : shipmentId;
                    });
                    if (!isExpanded) {
                      _loadBidsForShipment(shipmentId);
                    }
                  },
                  icon: Icon(isExpanded ? Icons.expand_less : Icons.gavel, size: 18, color: AppColors.primary),
                  label: Text(
                    isExpanded ? 'Hide Driver Bids' : 'View Driver Bids',
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ),
            ),
          if (isExpanded) _buildBidsSection(shipmentId, estimatedPrice: (s['estimatedPrice'] as num?)?.toDouble() ?? 0.0),
        ],
      ),
    );
  }

  Widget _buildBidsSection(int shipmentId, {double estimatedPrice = 0.0}) {
    if (_loadingBids[shipmentId] == true) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
      );
    }

    final bids = _shipmentBids[shipmentId] ?? [];
    if (bids.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Text('No bids received yet.', style: TextStyle(color: AppColors.secondaryText, fontSize: 13, fontStyle: FontStyle.italic)),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: bids.length,
      itemBuilder: (context, index) {
        final b = bids[index];
        final bidId = b['id'] ?? b['bidId'];
        final price = b['offerPrice'] ?? 0.0;
        final bidStatus = b['status'] ?? '';
        final isCountering = _counterBidId == bidId;

        // Skip bids that are countered (as the new counter offer bid replaces it)
        if (bidStatus == 'Countered') return const SizedBox.shrink();

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
            color: bidStatus == 'Counter' ? AppColors.primaryLight.withValues(alpha: 0.35) : Colors.transparent,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bidStatus == 'Counter' ? 'Your Counter-Offer' : 'Driver Bid',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: bidStatus == 'Counter' ? AppColors.primary : AppColors.darkText),
                      ),
                      const SizedBox(height: 2),
                      Text('\$${price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 15)),
                      if (ShipmentService.formatBidBreakdown(b, estimatedPrice) case final breakdown?) ...[
                        const SizedBox(height: 2),
                        Text(
                          breakdown,
                          style: const TextStyle(fontSize: 11, color: AppColors.secondaryText, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ],
                  ),
                  if (bidStatus == 'Bid') ...[
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => _acceptBid(bidId, shipmentId, offerPrice: (price as num).toDouble()),
                          icon: const Icon(Icons.check_circle, color: Colors.green),
                          tooltip: 'Accept & Pay',
                        ),
                        IconButton(
                          onPressed: () => _rejectBid(bidId, shipmentId),
                          icon: const Icon(Icons.cancel, color: Colors.red),
                          tooltip: 'Reject',
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _counterBidId = bidId;
                              _counterController.text = '';
                            });
                          },
                          child: const Text('Counter'),
                        ),
                      ],
                    )
                  ] else if (bidStatus == 'Counter') ...[
                    const Text('Awaiting Driver response...', style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12, color: Colors.grey))
                  ] else ...[
                    Text(bidStatus, style: TextStyle(color: _getStatusColor(bidStatus), fontWeight: FontWeight.bold, fontSize: 12))
                  ]
                ],
              ),
              if (isCountering) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: TextField(
                          controller: _counterController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            hintText: 'Enter counter amount \$',
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _submittingCounter
                        ? const CircularProgressIndicator()
                        : ElevatedButton(
                            onPressed: () => _submitCounterOffer(bidId, shipmentId),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            ),
                            child: const Text('Send', style: TextStyle(fontSize: 13)),
                          ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _counterBidId = null;
                        });
                      },
                      child: const Text('Cancel', style: TextStyle(fontSize: 13)),
                    )
                  ],
                )
              ]
            ],
          ),
        );
      },
    );
  }

  // ==================== DRIVER VIEW LAYOUT ====================
  Widget _buildDriverView() {
    double acceptedTotal = 0.0;
    double activeTotal = 0.0;
    int acceptedCount = 0;
    for (final b in _driverBids) {
      final st = (b['status'] ?? '').toString().toLowerCase();
      final price = (b['offerPrice'] as num?)?.toDouble() ?? 0.0;
      if (st == 'accepted') {
        acceptedTotal += price;
        acceptedCount++;
      } else if (st == 'bid' || st == 'counter' || st == 'countered') {
        activeTotal += price;
      }
    }

    // Group bids based on segment tab
    final List<dynamic> filteredBids = _driverBids.where((b) {
      final status = (b['status'] ?? '').toString().toLowerCase();
      if (_activeDriverFilter == 'accepted') {
        return status == 'accepted';
      } else if (_activeDriverFilter == 'active') {
        return status == 'bid' || status == 'counter' || status == 'countered';
      } else {
        return status == 'rejected';
      }
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.darkNavy, AppColors.primary]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ACCEPTED & ESCROW', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('\$${acceptedTotal.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    Text('$acceptedCount accepted loads', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              Container(width: 1, height: 42, color: Colors.white24),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('PENDING BIDS', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('\$${activeTotal.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    const Text('Awaiting shipper reply', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (filteredBids.isEmpty)
          _buildEmptyStateCard(
            _activeDriverFilter == 'accepted'
                ? 'No accepted loads yet. Keep bidding on available trips!'
                : _activeDriverFilter == 'active'
                    ? 'No active bids. Visit "For Drivers" to bid on loads.'
                    : 'No rejected bids.',
          )
        else
          ...filteredBids.map((b) => _buildDriverBidCard(b)),
      ],
    );
  }

  Widget _buildDriverBidCard(Map<String, dynamic> b) {
    final shipment = b['shipment'] ?? b['Shipment'] ?? {};
    final items = shipment['items'] ?? shipment['Items'] ?? [];
    String category = '-';
    if (items.isNotEmpty) {
      category = items[0]['category'] ?? items[0]['Category'] ?? '-';
    }

    final pickup = shipment['pickupAddress'] ?? shipment['PickupAddress'] ?? '-';
    final delivery = shipment['deliveryAddress'] ?? shipment['DeliveryAddress'] ?? '-';
    final price = b['offerPrice'] ?? 0.0;
    final shipmentId = b['shipmentId'] ?? b['ShipmentId'];
    final bidStatus = b['status'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            title: Text(
              '$category (Shipment #$shipmentId)',
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.darkText),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('$pickup → $delivery', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                const SizedBox(height: 4),
                Text('My Bid: \$${price.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(bidStatus).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    bidStatus == 'Counter' ? 'Counter-Offer' : bidStatus,
                    style: TextStyle(color: _getStatusColor(bidStatus), fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
                const SizedBox(height: 4),
                const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
              ],
            ),
            onTap: () {
              Navigator.pushNamed(
                context,
                '/shipment-detail',
                arguments: {
                  'shipment': shipment,
                  'role': _activeRole,
                },
              ).then((_) => _loadData());
            },
          ),
          if (bidStatus == 'Counter')
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _rejectBid(b['id'] ?? b['Id'], shipmentId is int ? shipmentId : int.tryParse(shipmentId.toString()) ?? 0),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                      child: const Text('Reject Counter'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _acceptBid(b['id'] ?? b['Id'], shipmentId is int ? shipmentId : int.tryParse(shipmentId.toString()) ?? 0),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                      child: const Text('Accept Counter'),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ==================== COMMON CARDS ====================
  Widget _buildEmptyStateCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_shipping_outlined, color: AppColors.primary, size: 40),
          ),
          const SizedBox(height: 16),
          Text(
            _activeRole == 'driver' ? 'No Bids Placed Yet' : 'No Shipments Placed Yet',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.darkText),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _activeRole == 'driver'
                  ? 'Browse available loads on the Carrier Load Board and submit bids to transport shipments.'
                  : message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.secondaryText, fontSize: 13, height: 1.4),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_activeRole == 'shipper') ...[
                ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/newshipment'),
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Create New Shipment'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(width: 10),
              ] else ...[
                ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/drive'),
                  icon: const Icon(Icons.search, size: 18),
                  label: const Text('Find Loads'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              OutlinedButton.icon(
                onPressed: _loadData,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Refresh'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoggedOutCard() {
    return Container(
      padding: const EdgeInsets.all(40),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.lock_outline, size: 64, color: AppColors.secondaryText),
          const SizedBox(height: 16),
          const Text(
            'Sign in to view your shipments',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Manage your bids, trace deliveries and message drivers.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/login'),
            child: const Text('Sign In Now'),
          ),
        ],
      ),
    );
  }
}
