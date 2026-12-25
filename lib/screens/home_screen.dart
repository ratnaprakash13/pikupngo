import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(currentRoute: '/'),
      endDrawer: const MobileDrawer(currentRoute: '/'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            _HeroSection(),
            _CategoriesSection(),
            _WorkflowSection(),
            _BenefitsAndCarrierSection(),
            Footer(),
          ],
        ),
      ),
    );
  }
}

// HERO SECTION
class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: ResponsiveContainer(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.fromRGBO(216, 243, 229, 0.6),
                Color.fromRGBO(245, 247, 250, 0.9),
                Color.fromRGBO(179, 197, 227, 0.4),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkNavy.withOpacity(0.08),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: EdgeInsets.all(isDesktop ? 40 : 20),
          child: Responsive(
            mobile: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _HeroCopy(),
                SizedBox(height: 32),
                _HeroVisual(),
              ],
            ),
            desktop: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: const [
                Expanded(flex: 6, child: _HeroCopy()),
                SizedBox(width: 40),
                Expanded(flex: 5, child: _HeroVisual()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'NATIONWIDE US DELIVERY MARKETPLACE',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Better shipment pricing, clearer coordination, and a faster way to connect',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: AppColors.darkText,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Pikup N Go helps customers connect with carriers and drivers for vehicles, household items, moves, freight, and more. Post a shipment, review pricing options, and move forward with an online experience built to stay simple and organized.',
          style: TextStyle(
            fontSize: 16,
            color: AppColors.secondaryText,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/newshipment'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
              ),
              child: const Text('Get Instant Quote'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, '/drive'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
              ),
              child: const Text('I Want to Drive'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: const [
            _TrustChip(label: 'Direct Carrier Pricing'),
            _TrustChip(label: 'Local & Nationwide US'),
            _TrustChip(label: 'Transparent Coordination'),
          ],
        ),
      ],
    );
  }
}

class _TrustChip extends StatelessWidget {
  final String label;

  const _TrustChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.darkNavy.withOpacity(0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: AppColors.primary, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroVisual extends StatelessWidget {
  const _HeroVisual();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkNavy.withOpacity(0.12),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/images/girlorderingspickup.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 250,
                    color: AppColors.primaryLight,
                    child: const Center(
                      child: Icon(Icons.local_shipping, size: 64, color: AppColors.primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: const [
                  Expanded(child: _MiniStat(title: 'Customers', sub: 'Request online')),
                  SizedBox(width: 8),
                  Expanded(child: _MiniStat(title: 'Drivers', sub: 'Offer direct pricing')),
                  SizedBox(width: 8),
                  Expanded(child: _MiniStat(title: 'Businesses', sub: 'Grow deliveries')),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String title;
  final String sub;

  const _MiniStat({required this.title, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.backgroundLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.secondaryText)),
        ],
      ),
    );
  }
}

// CATEGORIES SECTION
class _CategoriesSection extends StatelessWidget {
  const _CategoriesSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: ResponsiveContainer(
        child: Column(
          children: [
            const Text(
              'SHIPMENT CATEGORIES',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Built for the kinds of deliveries people actually need',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.darkText),
            ),
            const SizedBox(height: 12),
            const Text(
              'From household deliveries to commercial transport, Pikup N Go supports a wide range of shipment types.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.secondaryText, fontSize: 15),
            ),
            const SizedBox(height: 40),
            Responsive(
              mobile: Column(
                children: const [
                  _CategoryCard(
                    icon: Icons.home_work,
                    title: 'Household & Furniture',
                    text: 'Move sofas, appliances, mattresses, and home items quickly without renting a big truck.',
                  ),
                  SizedBox(height: 16),
                  _CategoryCard(
                    icon: Icons.directions_car,
                    title: 'Vehicles & Towing',
                    text: 'Transport cars, SUVs, motorcycles, or equipment with trusted local vehicle haulers.',
                  ),
                  SizedBox(height: 16),
                  _CategoryCard(
                    icon: Icons.inventory_2,
                    title: 'Freight & Heavy Cargo',
                    text: 'Box trucks, flatbeds, and containers for commercial shipments and heavy palletized goods.',
                  ),
                  SizedBox(height: 16),
                  _CategoryCard(
                    icon: Icons.business_center,
                    title: 'Business & Retail Logistics',
                    text: 'Dedicated store-to-customer deliveries, store inventory pickups, and scheduled routes.',
                  ),
                ],
              ),
              desktop: Row(
                children: const [
                  Expanded(
                    child: _CategoryCard(
                      icon: Icons.home_work,
                      title: 'Household & Furniture',
                      text: 'Move sofas, appliances, mattresses, and home items quickly without renting a big truck.',
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _CategoryCard(
                      icon: Icons.directions_car,
                      title: 'Vehicles & Towing',
                      text: 'Transport cars, SUVs, motorcycles, or equipment with trusted local vehicle haulers.',
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _CategoryCard(
                      icon: Icons.inventory_2,
                      title: 'Freight & Heavy Cargo',
                      text: 'Box trucks, flatbeds, and containers for commercial shipments and heavy palletized goods.',
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _CategoryCard(
                      icon: Icons.business_center,
                      title: 'Business Logistics',
                      text: 'Dedicated store-to-customer deliveries, store inventory pickups, and scheduled routes.',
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
}

class _CategoryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const _CategoryCard({
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppColors.primary, size: 28),
          ),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppColors.darkText)),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(color: AppColors.secondaryText, fontSize: 14, height: 1.5)),
        ],
      ),
    );
  }
}

// WORKFLOW SECTION
class _WorkflowSection extends StatelessWidget {
  const _WorkflowSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF0F5F2),
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: ResponsiveContainer(
        child: Column(
          children: [
            const Text(
              'HOW IT WORKS',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'A simple process from request to delivery coordination',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.darkText),
            ),
            const SizedBox(height: 40),
            Responsive(
              mobile: Column(
                children: const [
                  _WorkflowCard(
                    step: 'STEP 01',
                    title: 'Post Shipment Needs',
                    text: 'Enter pickup and dropoff locations, item details, photos, and preferred timeline.',
                  ),
                  SizedBox(height: 16),
                  _WorkflowCard(
                    step: 'STEP 02',
                    title: 'Compare Driver Pricing',
                    text: 'Receive competitive bids and offers directly from verified local drivers and carriers.',
                  ),
                  SizedBox(height: 16),
                  _WorkflowCard(
                    step: 'STEP 03',
                    title: 'Confirm & Track Delivery',
                    text: 'Select your preferred carrier, track delivery status online, and enjoy seamless dropoff.',
                  ),
                ],
              ),
              desktop: Row(
                children: const [
                  Expanded(
                    child: _WorkflowCard(
                      step: 'STEP 01',
                      title: 'Post Shipment Needs',
                      text: 'Enter pickup and dropoff locations, item details, photos, and preferred timeline.',
                    ),
                  ),
                  SizedBox(width: 20),
                  Expanded(
                    child: _WorkflowCard(
                      step: 'STEP 02',
                      title: 'Compare Driver Pricing',
                      text: 'Receive competitive bids and offers directly from verified local drivers and carriers.',
                    ),
                  ),
                  SizedBox(width: 20),
                  Expanded(
                    child: _WorkflowCard(
                      step: 'STEP 03',
                      title: 'Confirm & Track Delivery',
                      text: 'Select your preferred carrier, track delivery status online, and enjoy seamless dropoff.',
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
}

class _WorkflowCard extends StatelessWidget {
  final String step;
  final String title;
  final String text;

  const _WorkflowCard({
    required this.step,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            step,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: 12,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.darkText)),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(color: AppColors.secondaryText, fontSize: 14, height: 1.6)),
        ],
      ),
    );
  }
}

// BENEFITS & CARRIER SECTION
class _BenefitsAndCarrierSection extends StatelessWidget {
  const _BenefitsAndCarrierSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: ResponsiveContainer(
        child: Responsive(
          mobile: Column(
            children: const [
              _BenefitsPanel(),
              SizedBox(height: 24),
              _CarrierPanel(),
            ],
          ),
          desktop: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Expanded(flex: 6, child: _BenefitsPanel()),
              SizedBox(width: 24),
              Expanded(flex: 5, child: _CarrierPanel()),
            ],
          ),
        ),
      ),
    );
  }
}

class _BenefitsPanel extends StatelessWidget {
  const _BenefitsPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'WHY PIKUP N GO',
            style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
          const SizedBox(height: 8),
          const Text(
            'Built for direct pricing and practical communication',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.darkText),
          ),
          const SizedBox(height: 12),
          const Text(
            'Pikup N Go is designed to help customers find better pricing while giving carriers, drivers, and registered businesses a place to grow.',
            style: TextStyle(color: AppColors.secondaryText, fontSize: 14, height: 1.6),
          ),
          const SizedBox(height: 24),
          Row(
            children: const [
              Expanded(
                child: _BenefitCard(
                  icon: Icons.monetization_on,
                  title: 'Direct Bidding',
                  text: 'Cut middleman fees with direct driver pricing.',
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _BenefitCard(
                  icon: Icons.chat_bubble_outline,
                  title: 'Easy Chat',
                  text: 'Coordinate pickup times seamlessly with drivers.',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BenefitCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const _BenefitCard({
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.darkText)),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(fontSize: 12, color: AppColors.secondaryText, height: 1.4)),
        ],
      ),
    );
  }
}

class _CarrierPanel extends StatelessWidget {
  const _CarrierPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: AppColors.carrierGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withOpacity(0.16),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'FOR CARRIERS AND DRIVERS',
            style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
          const SizedBox(height: 8),
          const Text(
            'Offer your services and compete on value',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            'Self-owned vehicles registered as businesses, independent carriers, and transport companies can join the platform and connect with customers.',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14, height: 1.6),
          ),
          const SizedBox(height: 20),
          const _CarrierPoint(text: 'Sign up and showcase your delivery capability'),
          const _CarrierPoint(text: 'Respond to shipment needs with custom pricing'),
          const _CarrierPoint(text: 'Build ongoing delivery earnings nationwide'),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/drive'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.darkNavy,
            ),
            child: const Text('Explore Driver Access'),
          ),
        ],
      ),
    );
  }
}

class _CarrierPoint extends StatelessWidget {
  final String text;

  const _CarrierPoint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline, color: AppColors.primaryLight, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
