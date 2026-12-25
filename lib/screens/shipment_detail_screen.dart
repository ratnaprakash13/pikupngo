import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';
import '../services/shipment_service.dart';
import '../widgets/bid_payment_sheet.dart';

class ShipmentDetailScreen extends StatefulWidget {
  const ShipmentDetailScreen({super.key});

  @override
  State<ShipmentDetailScreen> createState() => _ShipmentDetailScreenState();
}

class _ShipmentDetailScreenState extends State<ShipmentDetailScreen> {
  bool _loadingBids = false;
  List<dynamic> _bids = [];
  
  // Counter offer state
  int? _counterBidId;
  final TextEditingController _counterController = TextEditingController();
  bool _submittingCounter = false;

  bool _initialized = false;
  bool _pinRevealed = false;
  late Map<String, dynamic> _shipment;
  late String _role;

  @override
  void dispose() {
    _counterController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      _shipment = Map<String, dynamic>.from(args['shipment'] as Map);
      _role = args['role'] as String;
      _initialized = true;

      // Normalise items structure
      _shipment['items'] = _shipment['items'] ?? _shipment['Items'] ?? [];

      final status = (_shipment['status'] ?? _shipment['Status'] ?? 'Pending').toString().toLowerCase();
      if (status == 'pending' && _role == 'shipper') {
        _loadBids();
      }
    }
  }

  Future<void> _loadBids() async {
    final shipmentId = _shipment['id'] ?? _shipment['shipmentId'];
    if (shipmentId == null) return;

    setState(() {
      _loadingBids = true;
    });

    final bidsList = await ShipmentService.getBidsForShipment(shipmentId);

    if (mounted) {
      setState(() {
        _bids = bidsList;
        _loadingBids = false;
      });
    }
  }

  Future<void> _acceptBid(int bidId, {double? offerPrice}) async {
    Future<void> finalize() async {
      final success = await ShipmentService.acceptBid(bidId);
      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment confirmed & bid accepted!'), backgroundColor: Colors.green),
        );
        setState(() {
          _shipment['status'] = 'Accepted';
        });
        _loadBids();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to accept bid.'), backgroundColor: Colors.red),
        );
      }
    }

    if (_role == 'shipper' && offerPrice != null && offerPrice > 0) {
      final dynamic rawId = _shipment['id'] ?? _shipment['shipmentId'] ?? 0;
      await showBidAcceptPaymentSheet(
        context: context,
        offerPrice: offerPrice,
        shipmentId: rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0,
        onPaymentSuccess: finalize,
      );
      return;
    }

    await finalize();
  }

  Future<void> _rejectBid(int bidId) async {
    final success = await ShipmentService.rejectBid(bidId);
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bid rejected successfully.'), backgroundColor: Colors.orange),
      );
      _loadBids();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to reject bid.'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _submitCounterOffer(int bidId) async {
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
    if (!mounted) return;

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
      _loadBids();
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
      case 'PickedUp': return 'Picked Up';
      case 'Completed': return 'Delivered';
      case 'Delivered': return 'Delivered';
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
      case 'PickedUp': return AppColors.primary;
      case 'Completed': return Colors.green;
      case 'Delivered': return Colors.green;
      case 'Cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final shipmentId = _shipment['id'] ?? _shipment['shipmentId'];
    final items = _shipment['items'] as List<dynamic>? ?? [];
    String category = '-';
    String subcategory = '-';
    String goodsTitle = 'Goods';
    if (items.isNotEmpty) {
      final firstItem = items[0] as Map<String, dynamic>;
      category = firstItem['category'] ?? firstItem['Category'] ?? '-';
      subcategory = firstItem['subcategory'] ?? firstItem['Subcategory'] ?? '-';
      goodsTitle = firstItem['itemType'] ?? firstItem['type'] ?? 'Goods';
    }

    final status = (_shipment['status'] ?? _shipment['Status'] ?? 'Pending').toString();
    final double estimate = _shipment['estimatedPrice'] != null
        ? double.tryParse(_shipment['estimatedPrice'].toString()) ?? 0.0
        : 0.0;
    final double totalCost = estimate > 0 ? (estimate + 100.00 + (estimate * 0.117)) : 150.00;

    return Scaffold(
      appBar: const Navbar(currentRoute: '/history'),
      endDrawer: const MobileDrawer(currentRoute: '/history'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: ResponsiveContainer(
                maxWidth: 800,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back button & Title
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Text(
                          'Shipment Detail #$shipmentId',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 1. Premium Stepper Tracker
                    _buildStepperTracker(status),
                    const SizedBox(height: 20),

                    // 2. Delivery OTP Handover & Escrow Cooling Section
                    _buildDeliveryVerificationSection(status, shipmentId, totalCost),
                    const SizedBox(height: 20),

                    // 3. Cost / Quote Breakdown Card
                    _buildCostBreakdownCard(status),
                    const SizedBox(height: 20),

                    // 3. Route & Maps Card
                    _buildRouteInformationCard(),
                    const SizedBox(height: 20),

                    // 4. Measurements & Details Card
                    _buildMeasurementsCard(goodsTitle, category, subcategory, items),
                    const SizedBox(height: 20),

                    // 5. Active Bids list (if pending and customer)
                    if (status.toLowerCase() == 'pending' && _role == 'shipper') ...[
                      const Text(
                        'Active Driver Quotes',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.darkText),
                      ),
                      const SizedBox(height: 12),
                      _buildBidsListSection(shipmentId),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Cancel Shipment?'),
                                content: const Text('Are you sure you want to cancel this pending shipment?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                    child: const Text('Cancel Shipment'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true) {
                              await ShipmentService.cancelShipment(shipmentId);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Shipment cancelled.'), backgroundColor: Colors.orange),
                                );
                                Navigator.pop(context);
                              }
                            }
                          },
                          icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                          label: const Text('Cancel Shipment', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),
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

  // Delivery OTP Verification & Payout Escrow Section
  Widget _buildDeliveryVerificationSection(String statusStr, int shipmentId, double totalCost) {
    final status = statusStr.toLowerCase();
    final isDeliveredOrCompleted = status == 'completed' || status == 'delivered';
    final isShipper = _role == 'shipper';
    final isDriver = _role == 'driver';

    // If cancelled or pending (no driver booked yet), don't show delivery PIN section
    if (status == 'cancelled' || status == 'pending') {
      return const SizedBox.shrink();
    }

    if (isDeliveredOrCompleted) {
      final remainingMins = ShipmentService.getPayoutCoolingRemainingMinutes(shipmentId);

      return Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.green.shade300, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Delivery Confirmed & Handover Verified',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Validated via 6-digit confirmation security PIN',
                        style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.access_time_filled, color: AppColors.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isDriver
                              ? 'Driver Payout Escrow Hold (3-Hour Cooling Period)'
                              : 'Shipper Buyer Protection Active',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.darkText),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isDriver
                              ? 'Your delivery payout of \$${totalCost.toStringAsFixed(2)} is secured in escrow. In accordance with safety policies, funds are released following a 3-hour inspection cooling period (${remainingMins > 0 ? '$remainingMins minutes remaining' : 'Ready for release'}).'
                              : 'Your items have been marked delivered. The 3-hour customer satisfaction inspection window is active. Contact carrier support if any issues arise.',
                          style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // ACTIVE SHIPMENT: Booked, Dispatched, Picked Up
    if (isShipper) {
      final storedOtp = (_shipment['deliveryOtp'] ?? _shipment['deliveryPin'])?.toString();
      final pin = (storedOtp != null && storedOtp.isNotEmpty)
          ? storedOtp
          : ShipmentService.getDeliveryOtp(shipmentId);
      return Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.primaryLight.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.lock_clock, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Delivery Handover 6-Digit PIN',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Share this 6-digit PIN with your driver ONLY after your items have been safely arrived and unloaded.',
              style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 16),
            Center(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: pin.split('').map((digit) {
                  return Container(
                    width: 44,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.primary, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      _pinRevealed ? digit : '•',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _pinRevealed = !_pinRevealed),
                    icon: Icon(_pinRevealed ? Icons.visibility_off : Icons.visibility, size: 16),
                    label: Text(_pinRevealed ? 'Hide PIN' : 'Reveal PIN'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.darkText,
                      side: BorderSide(color: Colors.grey.shade400),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  if (_pinRevealed)
                    OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: pin));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Delivery PIN copied to clipboard!'),
                            backgroundColor: AppColors.primary,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy, size: 16),
                      label: const Text('Copy 6-Digit PIN'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (isDriver) {
      return Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.amber.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.amber.shade600, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.task_alt, color: Colors.amber.shade800, size: 22),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Complete Delivery Handover',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Once you arrive at the destination and finish unloading, obtain the 6-digit confirmation PIN from the shipper to complete delivery and start your 3-hour payment release.',
              style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openDeliveryVerificationDialog(shipmentId, totalCost),
                icon: const Icon(Icons.pin, size: 18),
                label: const Text('Enter 6-Digit Delivery PIN'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  void _openDeliveryVerificationDialog(int shipmentId, double totalCost) {
    final pinController = TextEditingController();
    String? errorMessage;
    bool isVerifying = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Confirm Delivery Handover',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.darkText),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Shipment #$shipmentId • Payout: \$${totalCost.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 13, color: AppColors.secondaryText),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Ask the customer for the 6-digit security PIN displayed on their app screen:',
                    style: TextStyle(fontSize: 13, color: AppColors.darkText),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: pinController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 8),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      hintText: '000000',
                      hintStyle: TextStyle(letterSpacing: 8, color: Colors.grey.shade300),
                      counterText: '',
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      focusedBorder: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                        borderSide: BorderSide(color: AppColors.primary, width: 2),
                      ),
                    ),
                  ),
                  if (errorMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorMessage!,
                      style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: isVerifying
                        ? null
                        : () async {
                            final code = pinController.text.trim();
                            if (code.length != 6) {
                              setModalState(() {
                                errorMessage = 'Please enter all 6 digits of the delivery PIN.';
                              });
                              return;
                            }

                            setModalState(() {
                              isVerifying = true;
                              errorMessage = null;
                            });

                            final result = await ShipmentService.completeDeliveryWithOtp(
                              shipmentId: shipmentId,
                              enteredOtp: code,
                              payoutAmount: totalCost,
                            );

                            if (!context.mounted) return;

                            if (result['success'] == true) {
                              Navigator.pop(ctx);
                              setState(() {
                                _shipment['status'] = 'Completed';
                              });
                              _showDeliverySuccessDialog(shipmentId, totalCost);
                            } else {
                              setModalState(() {
                                isVerifying = false;
                                errorMessage = result['message'] ?? 'Invalid PIN. Please check the code with the customer.';
                              });
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      isVerifying ? 'Verifying PIN...' : 'Verify PIN & Complete Delivery',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showDeliverySuccessDialog(int shipmentId, double totalCost) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle, color: Colors.green, size: 48),
              ),
              const SizedBox(height: 16),
              const Text(
                'Delivery Confirmed!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.darkText),
              ),
              const SizedBox(height: 8),
              Text(
                'Shipment #$shipmentId has been marked as Delivered.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppColors.secondaryText),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.22)),
                ),
                child: Column(
                  children: [
                    const Text(
                      '3-Hour Escrow Cooling Period Active',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your payout of \$${totalCost.toStringAsFixed(2)} is secured and will be deposited after the inspection cooling period.',
                      style: const TextStyle(fontSize: 12, color: AppColors.darkText),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Got it'),
            ),
          ],
        );
      },
    );
  }

  // Visual Stepper Tracker Card
  Widget _buildStepperTracker(String statusStr) {
    final status = statusStr.toLowerCase();
    
    // Status nodes mapping: Active -> Booked -> Dispatched -> Picked Up -> Delivered -> Archived
    final steps = ['Active', 'Booked', 'Dispatched', 'Picked Up', 'Delivered', 'Archived'];
    
    int activeIdx = 0;
    if (status == 'pending') {
      activeIdx = 0;
    } else if (status == 'accepted' || status == 'paymentpending') {
      activeIdx = 1;
    } else if (status == 'confirmed') {
      activeIdx = 2; // Dispatched
    } else if (status == 'pickedup' || status == 'picked_up') {
      activeIdx = 3;
    } else if (status == 'delivered' || status == 'completed') {
      activeIdx = 4; // Delivered, Archived
    } else if (status == 'cancelled') {
      activeIdx = -1;
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(steps.length, (idx) {
                final isPassed = idx <= activeIdx && activeIdx != -1;
                final isCurrent = idx == activeIdx;
                
                return Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: idx == 0
                                  ? Colors.transparent
                                  : (isPassed ? AppColors.primary : Colors.grey.shade300),
                              thickness: 2,
                            ),
                          ),
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isCurrent
                                  ? AppColors.primary
                                  : (isPassed ? AppColors.primary.withValues(alpha: 0.15) : Colors.white),
                              border: Border.all(
                                color: isPassed ? AppColors.primary : Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              isCurrent ? Icons.check : (isPassed ? Icons.done : null),
                              size: 14,
                              color: isCurrent ? Colors.white : AppColors.primary,
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: idx == steps.length - 1
                                  ? Colors.transparent
                                  : ((idx < activeIdx) ? AppColors.primary : Colors.grey.shade300),
                              thickness: 2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        steps[idx],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                          color: isCurrent
                              ? AppColors.primary
                              : (isPassed ? AppColors.darkText : AppColors.secondaryText),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
            if (status == 'cancelled') ...[
              const SizedBox(height: 12),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cancel, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Text('This shipment has been cancelled.', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              )
            ]
          ],
        ),
      ),
    );
  }

  // Cost Cost Breakdown Card
  Widget _buildCostBreakdownCard(String statusStr) {
    final double estimate = _shipment['estimatedPrice'] ?? 0.0;
    final isPending = statusStr.toLowerCase() == 'pending';
    
    // Cost breakdown calculation matching uShip accepted quote structure
    final double serviceCharge = 100.00;
    final double protectionPlan = estimate * 0.117; // estimate 11.7% standard Protection Plan
    final double totalCost = estimate + serviceCharge + protectionPlan;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.white, Colors.grey.shade50],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Cost Breakdown',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.darkText),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(statusStr).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getStatusLabel(statusStr),
                    style: TextStyle(color: _getStatusColor(statusStr), fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildCostRow('Base Carriage Quote', '\$${estimate.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            _buildCostRow('Carrier Service Charge', '+\$${serviceCharge.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            _buildCostRow('PickUP Cargo Protection Plan', '+\$${protectionPlan.toStringAsFixed(2)}'),
            const Divider(height: 24, thickness: 1),
            _buildCostRow(
              'Total Price',
              '\$${totalCost.toStringAsFixed(2)}',
              isBold: true,
              valueColor: AppColors.primary,
              fontSize: 18,
            ),
            const SizedBox(height: 16),
            // Payment method notice
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.security, color: AppColors.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isPending
                          ? 'Quotes will show total charges upon driver bid submission.'
                          : 'Payment Mode: PickUP Secure Payments Protected.',
                      style: const TextStyle(fontSize: 12, color: AppColors.darkText, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCostRow(String title, String val, {bool isBold = false, Color? valueColor, double fontSize = 14}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? AppColors.darkText : AppColors.secondaryText,
          ),
        ),
        Text(
          val,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: valueColor ?? AppColors.darkText,
          ),
        ),
      ],
    );
  }

  // Route & Maps Card
  Widget _buildRouteInformationCard() {
    final pickupAddress = _shipment['pickupAddress'] ?? _shipment['PickupAddress'] ?? '-';
    final deliveryAddress = _shipment['deliveryAddress'] ?? _shipment['DeliveryAddress'] ?? '-';
    final distance = _shipment['distanceMiles'] ?? 0.0;
    
    final fromDate = _formatDate(_shipment['fromDate'] ?? _shipment['FromDate']);
    final toDate = _formatDate(_shipment['toDate'] ?? _shipment['ToDate']);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Origin, Destination & Route Information',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.darkText),
            ),
            const SizedBox(height: 16),
            
            // Visual route line graphic
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    const Icon(Icons.location_on, color: Colors.green, size: 24),
                    Container(
                      width: 2,
                      height: 50,
                      color: Colors.grey.shade300,
                    ),
                    const Icon(Icons.flag, color: Colors.red, size: 24),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Pickup
                      const Text('Origin / Pickup Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.secondaryText)),
                      const SizedBox(height: 2),
                      Text(pickupAddress, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.darkText)),
                      Text('Proposed pickup date: $fromDate', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      
                      const SizedBox(height: 24),
                      
                      // Delivery
                      const Text('Destination / Delivery Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.secondaryText)),
                      const SizedBox(height: 2),
                      Text(deliveryAddress, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.darkText)),
                      Text('Proposed delivery date: $toDate', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Estimated Carriage Distance:', style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                Text(
                  '${distance.toStringAsFixed(1)} Miles',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.primary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Measurements & Goods Card
  Widget _buildMeasurementsCard(String goodsTitle, String category, String subcategory, List<dynamic> items) {
    final double estimateWeight = double.tryParse(items.isNotEmpty ? (items[0]['weight'] ?? '0').toString() : '0') ?? 0.0;
    
    // Details
    final length = items.isNotEmpty ? (items[0]['length'] ?? '-').toString() : '-';
    final width = items.isNotEmpty ? (items[0]['width'] ?? '-').toString() : '-';
    final height = items.isNotEmpty ? (items[0]['height'] ?? '-').toString() : '-';
    final sizeUnit = items.isNotEmpty ? (items[0]['sizeUnit'] ?? 'in').toString() : 'in';
    final weightUnit = items.isNotEmpty ? (items[0]['weightUnit'] ?? 'lbs').toString() : 'lbs';
    final bool isStackable = items.isNotEmpty && (items[0]['stackable'] == true);
    final bool isHazardous = items.isNotEmpty && (items[0]['hazardous'] == true);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              goodsTitle,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.darkText),
            ),
            Text(
              '$category > $subcategory',
              style: const TextStyle(fontSize: 13, color: AppColors.secondaryText),
            ),
            const Divider(height: 24),
            const Text('Item Listing Specifications', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.darkText)),
            const SizedBox(height: 12),
            _buildSpecificationRow('Total Units / Items:', '${items.length} units'),
            _buildSpecificationRow('Carriage Net Weight:', '${estimateWeight.toStringAsFixed(0)} $weightUnit'),
            _buildSpecificationRow('Dimensions (L x W x H):', '$length x $width x $height $sizeUnit'),
            _buildSpecificationRow('Stackable Carriage Cargo:', isStackable ? 'Yes' : 'No'),
            _buildSpecificationRow('Hazardous Classification:', isHazardous ? 'Yes' : 'No'),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecificationRow(String title, String val) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
          Text(val, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.darkText)),
        ],
      ),
    );
  }

  // Active Bids list (Shipper View)
  Widget _buildBidsListSection(int shipmentId) {
    if (_loadingBids) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_bids.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        alignment: Alignment.center,
        child: const Text(
          'No bids received yet. Please wait for carrier responses.',
          style: TextStyle(color: AppColors.secondaryText, fontStyle: FontStyle.italic),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _bids.length,
      itemBuilder: (context, index) {
        final b = _bids[index];
        final bidId = b['id'] ?? b['bidId'];
        final price = b['offerPrice'] ?? 0.0;
        final bidStatus = b['status'] ?? '';
        final isCountering = _counterBidId == bidId;

        if (bidStatus == 'Countered') return const SizedBox.shrink();

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact = constraints.maxWidth < 460;
                    if (isCompact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bidStatus == 'Counter' ? 'Your Counter-Offer' : 'Driver Bid Quote',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: bidStatus == 'Counter' ? AppColors.primary : AppColors.darkText,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '\$${price.toStringAsFixed(2)}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 16),
                                  ),
                                  if (ShipmentService.formatBidBreakdown(b, (_shipment['estimatedPrice'] as num?)?.toDouble() ?? 0.0) case final breakdown?) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      breakdown,
                                      style: const TextStyle(fontSize: 11, color: AppColors.secondaryText, fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ],
                              ),
                              if (bidStatus == 'Counter')
                                const Text('Awaiting response...', style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12, color: Colors.grey))
                              else if (bidStatus != 'Bid')
                                Text(
                                  bidStatus,
                                  style: TextStyle(color: _getStatusColor(bidStatus), fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                            ],
                          ),
                          if (bidStatus == 'Bid') ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () => _acceptBid(bidId, offerPrice: (price as num).toDouble()),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  ),
                                  icon: const Icon(Icons.check, size: 16),
                                  label: const Text('Accept & Pay', style: TextStyle(fontSize: 12)),
                                ),
                                OutlinedButton(
                                  onPressed: () => _rejectBid(bidId),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red,
                                    side: const BorderSide(color: Colors.red),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                  child: const Text('Reject', style: TextStyle(fontSize: 12)),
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
                            ),
                          ],
                        ],
                      );
                    }

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bidStatus == 'Counter' ? 'Your Counter-Offer' : 'Driver Bid Quote',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: bidStatus == 'Counter' ? AppColors.primary : AppColors.darkText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '\$${price.toStringAsFixed(2)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 16),
                            ),
                            if (ShipmentService.formatBidBreakdown(b, (_shipment['estimatedPrice'] as num?)?.toDouble() ?? 0.0) case final breakdown?) ...[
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
                              ElevatedButton.icon(
                                onPressed: () => _acceptBid(bidId),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                ),
                                icon: const Icon(Icons.check, size: 16),
                                label: const Text('Accept', style: TextStyle(fontSize: 12)),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                onPressed: () => _rejectBid(bidId),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  side: const BorderSide(color: Colors.red),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                child: const Text('Reject', style: TextStyle(fontSize: 12)),
                              ),
                              const SizedBox(width: 8),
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
                          const Text('Awaiting response...', style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12, color: Colors.grey))
                        ] else ...[
                          Text(
                            bidStatus,
                            style: TextStyle(color: _getStatusColor(bidStatus), fontWeight: FontWeight.bold, fontSize: 13),
                          )
                        ]
                      ],
                    );
                  },
                ),
                if (isCountering) ...[
                  const SizedBox(height: 12),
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
                              onPressed: () => _submitCounterOffer(bidId),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              ),
                              child: const Text('Send', style: TextStyle(fontSize: 12)),
                            ),
                      const SizedBox(width: 4),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _counterBidId = null;
                          });
                        },
                        child: const Text('Cancel', style: TextStyle(fontSize: 12)),
                      )
                    ],
                  )
                ]
              ],
            ),
          ),
        );
      },
    );
  }
}
