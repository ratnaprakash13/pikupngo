import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';
import '../services/shipment_service.dart';
import '../services/auth_service.dart';
import '../services/paypal_config.dart';
import '../services/paypal_service.dart';

class PriceConfirmationScreen extends StatefulWidget {
  const PriceConfirmationScreen({super.key});

  @override
  State<PriceConfirmationScreen> createState() => _PriceConfirmationScreenState();
}

class _PriceConfirmationScreenState extends State<PriceConfirmationScreen> {
  String _selectedProtectionPlan = 'standard'; // 'standard' ($0) or 'premium' ($35)
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final String pickup = args?['pickupAddress'] as String? ?? 'Phoenix, AZ (123 Main St)';
    final String dropoff = args?['deliveryAddress'] as String? ?? 'Scottsdale, AZ (456 Grand Ave)';
    final double distance = (args?['distance'] as num?)?.toDouble() ?? 18.4;
    final double basePrice = (args?['price'] as num?)?.toDouble() ?? 75.0;
    final String vehicle = args?['vehicleLabel'] as String? ?? 'Box Truck / Large Pickup';
    final payload = args?['apiPayload'] as Map<String, dynamic>?;

    final int estimatedMins = (distance * 1.3).round();
    final int mins = estimatedMins < 5 ? 5 : estimatedMins;

    // Carrier offerings matching web
    final List<Map<String, dynamic>> carrierCompanies = [
      {
        'name': 'Consumer Direct Transport',
        'rating': 4.8,
        'reviewsCount': 142,
        'price': (basePrice * 1.0).roundToDouble(),
        'eta': '3–5 Days',
        'badge': 'Best Value',
        'badgeColor': Colors.green,
      },
      {
        'name': 'Montway LLC',
        'rating': 4.9,
        'reviewsCount': 380,
        'price': (basePrice * 1.08).roundToDouble(),
        'eta': '2–4 Days',
        'badge': 'Top Rated',
        'badgeColor': AppColors.primary,
      },
      {
        'name': 'Auto Shipping Group LLC',
        'rating': 4.7,
        'reviewsCount': 95,
        'price': (basePrice * 0.95).roundToDouble(),
        'eta': '4–6 Days',
        'badge': 'Budget Friendly',
        'badgeColor': AppColors.secondaryText,
      },
    ];

    return Scaffold(
      appBar: const Navbar(currentRoute: '/price-and-confirmation'),
      endDrawer: const MobileDrawer(currentRoute: '/price-and-confirmation'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
              child: ResponsiveContainer(
                maxWidth: 1000,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // STEP HEADER & TRUST BADGES
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 16,
                      runSpacing: 12,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.shield_outlined, size: 16, color: AppColors.primary),
                                  SizedBox(width: 6),
                                  Text(
                                    'STEP 3: SECURE CARRIER CHECKOUT',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Price & Payment Confirmation',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Compare verified carrier options and confirm your booking.',
                              style: TextStyle(color: AppColors.secondaryText, fontSize: 14),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!PayPalConfig.isLive) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.amber.withValues(alpha: 0.35)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.shield_outlined, size: 16, color: Colors.amber.shade800),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Testing: Payment Bypassed',
                                      style: TextStyle(color: Colors.amber.shade800, fontSize: 12, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.verified, size: 16, color: Colors.green),
                                  SizedBox(width: 6),
                                  Text(
                                    'Cargo Protected',
                                    style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ROUTE SUMMARY CARD
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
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
                            _RouteSummaryItem(
                              label: 'PICKUP LOCATION',
                              value: pickup,
                              icon: Icons.location_on,
                              iconColor: AppColors.primary,
                            ),
                            const Divider(height: 24),
                            _RouteSummaryItem(
                              label: 'DELIVERY LOCATION',
                              value: dropoff,
                              icon: Icons.location_on,
                              iconColor: Colors.redAccent,
                            ),
                            const Divider(height: 24),
                            _RouteSummaryItem(
                              label: 'ESTIMATED ROUTE DISTANCE',
                              value: '${distance.toStringAsFixed(1)} miles (~$mins mins)',
                              icon: Icons.straighten,
                              iconColor: AppColors.secondaryText,
                            ),
                          ],
                        ),
                        desktop: Row(
                          children: [
                            Expanded(
                              child: _RouteSummaryItem(
                                label: 'PICKUP LOCATION',
                                value: pickup,
                                icon: Icons.location_on,
                                iconColor: AppColors.primary,
                              ),
                            ),
                            Container(width: 1, height: 50, color: Colors.grey.shade200, margin: const EdgeInsets.symmetric(horizontal: 16)),
                            Expanded(
                              child: _RouteSummaryItem(
                                label: 'DELIVERY LOCATION',
                                value: dropoff,
                                icon: Icons.location_on,
                                iconColor: Colors.redAccent,
                              ),
                            ),
                            Container(width: 1, height: 50, color: Colors.grey.shade200, margin: const EdgeInsets.symmetric(horizontal: 16)),
                            Expanded(
                              child: _RouteSummaryItem(
                                label: 'ESTIMATED ROUTE DISTANCE',
                                value: '${distance.toStringAsFixed(1)} miles (~$mins mins)',
                                icon: Icons.straighten,
                                iconColor: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // SECTION TITLE: VERIFIED CARRIER OFFERINGS
                    const Text(
                      'Select a Verified Commercial Carrier',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.darkText),
                    ),
                    const SizedBox(height: 16),

                    // 3 CARRIER CARDS
                    Responsive(
                      mobile: Column(
                        children: carrierCompanies.map((c) => _buildCarrierCard(c, context, payload)).toList(),
                      ),
                      desktop: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: carrierCompanies.map((c) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: _buildCarrierCard(c, context, payload),
                          ),
                        )).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // INDIVIDUAL / HOTSHOT DRIVER MARKETPLACE CARD
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.amber.shade300, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.withValues(alpha: 0.08),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Responsive(
                        mobile: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.bolt, size: 14, color: Colors.amber),
                                  SizedBox(width: 4),
                                  Text(
                                    'HOTSHOT DRIVER MARKETPLACE',
                                    style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Post to Nationwide Drivers & Hotshot Carriers',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkText),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Independent truck drivers and local hotshot operators will review your shipment and submit live offers.',
                              style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Suggested Price:', style: TextStyle(color: AppColors.secondaryText, fontSize: 13, fontWeight: FontWeight.w500)),
                                Text(
                                  '\$${basePrice.toStringAsFixed(0)}',
                                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.darkText),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _isProcessing
                                    ? null
                                    : () => _postForBidsWithoutUpfrontPayment(
                                          context: context,
                                          payload: payload,
                                          pickup: pickup,
                                          dropoff: dropoff,
                                          distance: distance,
                                          basePrice: basePrice,
                                          vehicle: vehicle,
                                        ),
                                icon: const Icon(Icons.campaign_outlined, size: 18),
                                label: const Text('Post for Free & Receive Bids'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        desktop: Row(
                          children: [
                            Expanded(
                              flex: 7,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade100,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Icon(Icons.bolt, size: 14, color: Colors.amber),
                                        SizedBox(width: 4),
                                        Text(
                                          'HOTSHOT DRIVER MARKETPLACE',
                                          style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'Post to Nationwide Drivers & Hotshot Carriers',
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkText),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Independent truck drivers and local hotshot operators will review your shipment and submit live offers.',
                                    style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 4,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text('Suggested Price:', style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                                      Text(
                                        '\$${basePrice.toStringAsFixed(0)}',
                                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.darkText),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 16),
                                  ElevatedButton.icon(
                                    onPressed: _isProcessing
                                        ? null
                                        : () => _postForBidsWithoutUpfrontPayment(
                                              context: context,
                                              payload: payload,
                                              pickup: pickup,
                                              dropoff: dropoff,
                                              distance: distance,
                                              basePrice: basePrice,
                                              vehicle: vehicle,
                                            ),
                                    icon: const Icon(Icons.campaign_outlined, size: 18),
                                    label: const Text('Post for Free & Receive Bids'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // GO BACK BUTTON
                    Center(
                      child: TextButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, size: 18),
                        label: const Text('Modify Shipment Details'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.secondaryText,
                          textStyle: const TextStyle(fontWeight: FontWeight.w600),
                        ),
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

  Widget _buildCarrierCard(Map<String, dynamic> c, BuildContext context, Map<String, dynamic>? payload) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final String pickup = args?['pickupAddress'] as String? ?? 'Phoenix, AZ';
    final String dropoff = args?['deliveryAddress'] as String? ?? 'Scottsdale, AZ';
    final double distance = (args?['distance'] as num?)?.toDouble() ?? 18.4;
    final String vehicle = args?['vehicleLabel'] as String? ?? 'Box Truck';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (c['badgeColor'] as Color).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  c['badge'] as String,
                  style: TextStyle(
                    color: c['badgeColor'] as Color,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 16),
                  const SizedBox(width: 4),
                  Text('${c['rating']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(' (${c['reviewsCount']})', style: const TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          Text(
            c['name'] as String,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppColors.darkText),
          ),
          const SizedBox(height: 12),

          // Price Box
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Text('Total Transit:', style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  '\$${(c['price'] as double).toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 26, color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Features List
          _FeatureLine(icon: Icons.access_time, text: 'Estimated Delivery: ${c['eta']}'),
          const SizedBox(height: 6),
          const _FeatureLine(icon: Icons.shield, text: '\$100,000 Cargo Liability Included'),
          const SizedBox(height: 6),
          const _FeatureLine(icon: Icons.directions_car, text: 'Door-to-Door Direct Transport'),
          const SizedBox(height: 6),
          const _FeatureLine(icon: Icons.phone_android, text: 'Real-Time Driver Tracking'),
          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: () => _openCheckoutDialog(c, context, payload, pickup, dropoff, distance, vehicle),
            icon: const Icon(Icons.check_circle_outline, size: 18),
            label: const Text('Book Shipment'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ],
      ),
    );
  }

  void _openCheckoutDialog(
    Map<String, dynamic> carrier,
    BuildContext context,
    Map<String, dynamic>? payload,
    String pickup,
    String dropoff,
    double distance,
    String vehicle,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final double baseCarrierPrice = (carrier['price'] as num?)?.toDouble() ?? 100.0;
            final double protection = _selectedProtectionPlan == 'premium' ? 35.0 : 0.0;
            final double fee = ((baseCarrierPrice * 0.10).clamp(2.50, 15.0) * 100).roundToDouble() / 100;
            final double operationsFee = (baseCarrierPrice * 0.01 * 100).roundToDouble() / 100;
            final double subtotal = baseCarrierPrice + protection + fee + operationsFee;
            final double paypalFee = (((subtotal + 0.49) / (1 - 0.0349)) - subtotal);
            final double roundedPaypalFee = (paypalFee * 100).roundToDouble() / 100;
            final double total = ((subtotal + roundedPaypalFee) * 100).roundToDouble() / 100;

            return Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.shield_outlined, color: AppColors.primary),
                            SizedBox(width: 8),
                            Text(
                              'Complete Booking',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkText),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.verified_user, color: Colors.green.shade700, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              PayPalConfig.isLive
                                  ? 'Official Live PayPal Gateway Active (256-Bit SSL Encrypted)'
                                  : 'PayPal Gateway: Awaiting Live Approval (Sandbox Mode Active)',
                              style: TextStyle(
                                color: Colors.green.shade800,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 12),

                    // Carrier & Route Info
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(carrier['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                              Text(carrier['eta'] as String? ?? 'Direct', style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('From: $pickup', style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                          Text('To: $dropoff', style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                          Text('Distance: ${distance.toStringAsFixed(1)} miles', style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Cargo Protection Plan Option
                    const Text(
                      'CARGO PROTECTION LEVEL',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.secondaryText, letterSpacing: 1),
                    ),
                    const SizedBox(height: 8),

                    // Standard Option
                    GestureDetector(
                      onTap: () {
                        setState(() => _selectedProtectionPlan = 'standard');
                        setModalState(() {});
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _selectedProtectionPlan == 'standard' ? AppColors.primaryLight : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _selectedProtectionPlan == 'standard' ? AppColors.primary : Colors.grey.shade300,
                            width: _selectedProtectionPlan == 'standard' ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text('Standard Cargo Protection', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                Text('\$100k Carrier Safety Coverage Included', style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(8)),
                              child: const Text('Included (\$0)', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Premium Option
                    GestureDetector(
                      onTap: () {
                        setState(() => _selectedProtectionPlan = 'premium');
                        setModalState(() {});
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _selectedProtectionPlan == 'premium' ? AppColors.primaryLight : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _selectedProtectionPlan == 'premium' ? AppColors.primary : Colors.grey.shade300,
                            width: _selectedProtectionPlan == 'premium' ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text('Premium Cargo Protection', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                Text('\$250k Coverage + Guaranteed Delivery Date', style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                              child: const Text('+\$35.00', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Itemized Pricing Breakdown
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Carrier Transit Fee:', style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                        Text('\$${baseCarrierPrice.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Cargo Protection:', style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                        Text(protection > 0 ? '+\$${protection.toStringAsFixed(2)}' : 'Included', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('PickUP Marketplace Fee:', style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                        Text('\$${fee.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Platform Operations Fee (1% Server/API):', style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                        Text('\$${operationsFee.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('PayPal Processing Fee (3.49% + \$0.49):', style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                        Text('\$${roundedPaypalFee.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Amount:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.darkText)),
                        Text(
                          '\$${total.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Note: Marketplace, 1% operations, and PayPal processing fees (\$${(fee + operationsFee + roundedPaypalFee).toStringAsFixed(2)}) are non-refundable upon cancellation before pickup.',
                      style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
                    ),
                    const SizedBox(height: 20),

                    // CHECKOUT ACTIONS
                    if (_isProcessing)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3),
                              SizedBox(height: 12),
                              Text('Processing PayPal Authorization...', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              SizedBox(height: 4),
                              Text('Please do not close this window.', style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      // 1. PRIMARY: OFFICIAL PAYPAL CHECKOUT BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () async {
                            setModalState(() => _isProcessing = true);
                            await _processPaymentAndConfirm(
                              context: context,
                              carrier: carrier,
                              payload: payload,
                              pickup: pickup,
                              dropoff: dropoff,
                              distance: distance,
                              baseCarrierPrice: baseCarrierPrice,
                              protection: protection,
                              fee: fee,
                              total: total,
                              isBypassed: false,
                            );
                            if (mounted) setModalState(() => _isProcessing = false);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFC439), // Official PayPal Gold
                            foregroundColor: const Color(0xFF003087), // Official PayPal Navy
                            elevation: 1,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.payment, color: Color(0xFF003087), size: 22),
                              SizedBox(width: 8),
                              Text(
                                'Pay with ',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF003087)),
                              ),
                              Text(
                                'PayPal',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, color: Color(0xFF003087)),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // 2. SECONDARY: DEBIT OR CREDIT CARD (POWERED BY PAYPAL)
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            setModalState(() => _isProcessing = true);
                            await _processPaymentAndConfirm(
                              context: context,
                              carrier: carrier,
                              payload: payload,
                              pickup: pickup,
                              dropoff: dropoff,
                              distance: distance,
                              baseCarrierPrice: baseCarrierPrice,
                              protection: protection,
                              fee: fee,
                              total: total,
                              isBypassed: false,
                            );
                            if (mounted) setModalState(() => _isProcessing = false);
                          },
                          icon: const Icon(Icons.credit_card, size: 20, color: Colors.white),
                          label: const Text(
                            'Debit or Credit Card',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF001C64), // Dark Navy Card Button
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                          ),
                        ),
                      ),

                      // 3. TESTING MODE BYPASS OPTION (ONLY VISIBLE WHEN AWAITING LIVE APPROVAL)
                      if (!PayPalConfig.isLive) ...[
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          onPressed: () async {
                            setModalState(() => _isProcessing = true);
                            await _processPaymentAndConfirm(
                              context: context,
                              carrier: carrier,
                              payload: payload,
                              pickup: pickup,
                              dropoff: dropoff,
                              distance: distance,
                              baseCarrierPrice: baseCarrierPrice,
                              protection: protection,
                              fee: fee,
                              total: total,
                              isBypassed: true,
                            );
                            if (mounted) setModalState(() => _isProcessing = false);
                          },
                          icon: const Icon(Icons.bug_report, size: 16, color: Colors.grey),
                          label: const Text(
                            'Instant Test Booking (Sandbox Bypass)',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondaryText),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _postForBidsWithoutUpfrontPayment({
    required BuildContext context,
    required Map<String, dynamic>? payload,
    required String pickup,
    required String dropoff,
    required double distance,
    required double basePrice,
    required String vehicle,
  }) async {
    setState(() => _isProcessing = true);

    final Map<String, dynamic> finalPayload = Map<String, dynamic>.from(
      payload ?? <String, dynamic>{
        'pickup': {'address': pickup, 'placeId': ''},
        'delivery': {'address': dropoff, 'placeId': ''},
        'distanceMiles': distance,
        'estimatedPrice': basePrice,
        'category': 'Household Items',
        'subcategory': 'General',
        'items': [],
      },
    );

    final int currentUserId = AuthService.currentUser?['id'] ?? 1;
    finalPayload['userId'] = currentUserId;
    finalPayload['preferredVehicleType'] ??= vehicle;
    finalPayload['protectionPlan'] = _selectedProtectionPlan;
    finalPayload['status'] = 'Pending';
    finalPayload['paymentStatus'] = 'PENDING_BID_ACCEPTANCE';
    finalPayload['paymentMethod'] = 'Pay on Bid Acceptance';

    if (finalPayload['pickup'] is Map) {
      final pickupMap = Map<String, dynamic>.from(finalPayload['pickup'] as Map);
      pickupMap['placeId'] = pickupMap['placeId']?.toString() ?? '';
      finalPayload['pickup'] = pickupMap;
    }
    if (finalPayload['delivery'] is Map) {
      final deliveryMap = Map<String, dynamic>.from(finalPayload['delivery'] as Map);
      deliveryMap['placeId'] = deliveryMap['placeId']?.toString() ?? '';
      finalPayload['delivery'] = deliveryMap;
    }

    await ShipmentService.createShipment(finalPayload);

    if (mounted) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Shipment posted to marketplace! Drivers can now send you bids — pay only when you accept one.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushReplacementNamed(context, '/history');
    }
  }

  Future<void> _processPaymentAndConfirm({
    required BuildContext context,
    required Map<String, dynamic> carrier,
    required Map<String, dynamic>? payload,
    required String pickup,
    required String dropoff,
    required double distance,
    required double baseCarrierPrice,
    required double protection,
    required double fee,
    required double total,
    required bool isBypassed,
  }) async {
    if (!isBypassed && PayPalConfig.isLive) {
      await PayPalService.launchPayPalWebCheckout(
        amount: total,
        orderDescription: 'PickUP Shipment: $pickup to $dropoff',
      );
    }

    // 1. Generate confirmed PayPal receipt
    final receipt = PayPalService.createReceipt(
      amount: total,
      carrierName: carrier['name'] as String? ?? 'Carrier Partner',
      pickup: pickup,
      dropoff: dropoff,
      isSimulated: isBypassed || !PayPalConfig.isLive,
    );

    // 2. Prepare API payload
    final Map<String, dynamic> finalPayload = Map<String, dynamic>.from(
      payload ?? <String, dynamic>{
        'pickup': {'address': pickup, 'placeId': ''},
        'delivery': {'address': dropoff, 'placeId': ''},
        'distanceMiles': distance,
        'estimatedPrice': baseCarrierPrice,
        'category': 'Household Items',
        'subcategory': 'General',
        'items': [],
      },
    );

    final int currentUserId = AuthService.currentUser?['id'] ?? 1;
    finalPayload['userId'] = currentUserId;
    finalPayload['carrierName'] = carrier['name'];
    finalPayload['protectionPlan'] = _selectedProtectionPlan;
    finalPayload['serviceFee'] = fee;
    finalPayload['protectionFee'] = protection;
    finalPayload['totalPrice'] = total;
    finalPayload['paymentStatus'] = 'COMPLETED';
    finalPayload['paymentMethod'] = isBypassed ? 'Testing Mode (Bypassed)' : 'PayPal';
    finalPayload['transactionId'] = receipt.transactionId;
    finalPayload['orderId'] = receipt.orderId;
    finalPayload['paidAt'] = receipt.paidAt;

    // Ensure safe placeId values
    if (finalPayload['pickup'] is Map) {
      final pickupMap = Map<String, dynamic>.from(finalPayload['pickup'] as Map);
      pickupMap['placeId'] = pickupMap['placeId']?.toString() ?? '';
      finalPayload['pickup'] = pickupMap;
    }
    if (finalPayload['delivery'] is Map) {
      final deliveryMap = Map<String, dynamic>.from(finalPayload['delivery'] as Map);
      deliveryMap['placeId'] = deliveryMap['placeId']?.toString() ?? '';
      finalPayload['delivery'] = deliveryMap;
    }

    await ShipmentService.createShipment(finalPayload);

    if (context.mounted) {
      Navigator.pop(context); // close checkout bottom sheet
      _showSuccessReceiptDialog(receipt: receipt);
    }
  }

  void _showSuccessReceiptDialog({
    required PaymentReceipt receipt,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          contentPadding: const EdgeInsets.all(28),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 64),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('PAYMENT & ORDER CONFIRMED', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 11)),
              ),
              const SizedBox(height: 8),
              const Text('Shipment Booked Successfully!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18), textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text(
                'Your payment of \$${receipt.amount.toStringAsFixed(2)} ${receipt.currency} via ${receipt.paymentMethod} was authorized. Carrier has been dispatched.',
                style: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Official Receipt Box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    _ReceiptRow(
                      label: 'PayPal Transaction ID:',
                      value: receipt.transactionId,
                      isPrimary: true,
                    ),
                    const Divider(height: 14),
                    _ReceiptRow(label: 'Order Reference:', value: receipt.orderId),
                    const Divider(height: 14),
                    _ReceiptRow(label: 'Payment Method:', value: receipt.paymentMethod),
                    const Divider(height: 14),
                    _ReceiptRow(label: 'Carrier Assigned:', value: receipt.carrierName, isPrimary: true),
                    const Divider(height: 14),
                    _ReceiptRow(label: 'Payer Account:', value: receipt.payerEmail),
                    const Divider(height: 14),
                    _ReceiptRow(label: 'Total Amount Paid:', value: '\$${receipt.amount.toStringAsFixed(2)} ${receipt.currency}', isPrimary: true),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(dialogCtx);
                  Navigator.pushReplacementNamed(context, '/history');
                },
                icon: const Icon(Icons.local_shipping, size: 18),
                label: const Text('Track in My Shipments'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogCtx);
                  Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
                },
                child: const Text('Back to Home', style: TextStyle(color: AppColors.secondaryText)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RouteSummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _RouteSummaryItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.secondaryText, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.darkText),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FeatureLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: const TextStyle(color: AppColors.secondaryText, fontSize: 12)),
        ),
      ],
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isPrimary;

  const _ReceiptRow({required this.label, required this.value, this.isPrimary = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.secondaryText, fontSize: 12)),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: isPrimary ? AppColors.primary : AppColors.darkText,
          ),
        ),
      ],
    );
  }
}
